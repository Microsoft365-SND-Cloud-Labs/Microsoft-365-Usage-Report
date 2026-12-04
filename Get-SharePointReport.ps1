<#
.SYNOPSIS
  Gera relatório HTML de SharePoint, OneDrive e/ou Exchange Online usando Microsoft Graph
  (e, opcionalmente, o módulo Exchange Online para detalhes de caixas).

.DESCRIPTION
  Ao iniciar mostra um menu:
    1 - SharePoint
    2 - OneDrive
    3 - Exchange
    4 - SharePoint + OneDrive
    5 - SharePoint + OneDrive + Exchange

  - Verifica se Microsoft Graph (e EXO, se usado) estão instalados; se não, PERGUNTA antes de instalar.
  - Mostra as permissões necessárias e abre o pop-up de login da Microsoft.
  - Mostra barra de progresso durante a coleta.
  - O arquivo gerado leva a data/hora no final do nome.

.PARAMETER OutputFolder
  Pasta de saída. Padrão: pasta do script.
.PARAMETER Period
  Período dos relatórios de uso (D7, D30, D90, D180). Padrão D30.
.PARAMETER QuotaTB
  Cota total do SharePoint em TB (opcional).
.PARAMETER SkipSPOQuota
  Não tenta obter a cota via módulo SharePoint Online Management Shell.
.PARAMETER IncluirExchangeDetalhado
  Usa o módulo Exchange Online (EXO) para tipo de caixa, arquivo morto e litigation hold.
#>
[CmdletBinding()]
param(
    [string]$OutputFolder = $PSScriptRoot,
    [ValidateSet('D7', 'D30', 'D90', 'D180')][string]$Period = 'D30',
    [double]$QuotaTB = 0,
    [switch]$SkipSPOQuota,
    [switch]$IncluirExchangeDetalhado,
    [string]$LogoPath,                # logo da empresa (png/jpg/svg); se omitido tenta o branding do tenant
    [string]$TenantId,                # tenant específico (útil ao entrar com conta de outro tenant/cliente)
    [switch]$UseDeviceCode            # força o login por código de dispositivo
)

$ErrorActionPreference = 'Stop'

function Ask-YesNo([string]$q) { (Read-Host "$q [S/N]") -match '^(s|y)' }

function Confirm-Module([string]$Name, [string]$Label) {
    if (Get-Module -ListAvailable -Name $Name) { return $true }
    Write-Host "O módulo $Label ($Name) NÃO está instalado." -ForegroundColor Yellow
    if (Ask-YesNo "Deseja instalar agora (escopo do usuário atual)?") {
        Write-Host "Instalando $Name ..." -ForegroundColor Cyan
        Install-Module $Name -Repository PSGallery -Scope CurrentUser -Force -AllowClobber
        return $true
    }
    return $false
}


function Step([string]$msg, [int]$sub = 0) {
    $pct = [math]::Min(100, [int](((($script:Cur - 1) + ($sub / 100.0)) / $script:Steps) * 100))
    Write-Progress -Activity 'Coletando dados do Microsoft 365' -Status "[$($script:Cur)/$($script:Steps)] $msg" -PercentComplete ([math]::Max($pct, 0))
}
function Next-Step([string]$msg) { $script:Cur++; Step $msg }

function ToLong($v) { $l = 0L; if ([int64]::TryParse([string]$v, [ref]$l)) { $l } else { 0L } }

function Get-GraphPaged([string]$Uri) {
    $items = New-Object System.Collections.Generic.List[object]
    while ($Uri) {
        $r = Invoke-MgGraphRequest -Method GET -Uri $Uri
        if ($r.value) { $items.AddRange([object[]]$r.value) }
        $Uri = $r.'@odata.nextLink'
    }
    $items
}

function Get-GraphReportCsv([string]$Name) {
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ("{0}-{1}.csv" -f $Name, [guid]::NewGuid())
    try {
        Invoke-MgGraphRequest -Method GET -Uri "https://graph.microsoft.com/v1.0/reports/$Name(period='$Period')" -OutputFilePath $tmp | Out-Null
        Import-Csv -Path $tmp -Encoding UTF8
    }
    finally { Remove-Item $tmp -Force -ErrorAction SilentlyContinue }
}

function ParseBytes($v) {
    # "1.5 GB (1,610,612,736 bytes)" -> 1610612736
    $s = [string]$v
    if ($s -match '\(([\d,\.]+)\s*bytes\)') { return [int64]($Matches[1] -replace '[,\.]', '') }
    return 0L
}

function Get-LogoDataUri([string]$OrgId) {
    # Retorna o logo como data URI (embutido no HTML) ou $null.
    $bytes = $null
    try {
        if ($LogoPath) {
            if (Test-Path $LogoPath) { $bytes = [IO.File]::ReadAllBytes((Resolve-Path $LogoPath)) }
            else { Write-Warning "Logo não encontrado: $LogoPath" }
        }
        else {
            $base = "https://graph.microsoft.com/v1.0/organization/$OrgId/branding"
            $erros = @()

            # 1) Stream direto do branding padrão (banner e depois quadrado)
            foreach ($uri in "$base/bannerLogo", "$base/squareLogo", "$base/localizations/default/bannerLogo", "$base/localizations/default/squareLogo") {
                if ($bytes) { break }
                $tmp = Join-Path ([IO.Path]::GetTempPath()) ("logo-{0}" -f [guid]::NewGuid())
                try {
                    Invoke-MgGraphRequest -Method GET -Uri $uri -OutputFilePath $tmp | Out-Null
                    if ((Test-Path $tmp) -and (Get-Item $tmp).Length -gt 0) { $bytes = [IO.File]::ReadAllBytes($tmp) }
                }
                catch { $erros += ($uri -replace '^.*/branding', 'branding') + ': ' + $_.Exception.Message }
                finally { Remove-Item $tmp -Force -ErrorAction SilentlyContinue }
            }

            # 2) Metadados do branding + download pela CDN (URL relativa devolvida pelo Graph)
            if (-not $bytes) {
                try {
                    $meta = Invoke-MgGraphRequest -Method GET -Uri $base
                    $cdn = @($meta.cdnList) | Select-Object -First 1
                    foreach ($rel in $meta.bannerLogoRelativeUrl, $meta.squareLogoRelativeUrl) {
                        if ($bytes -or -not $rel -or -not $cdn) { continue }
                        # Segurança: só baixa de hosts de CDN da Microsoft, via HTTPS, e nunca de URL absoluta vinda nos dados.
                        if ($cdn -notmatch '^[a-z0-9.-]+\.(msauthimages\.net|msftauthimages\.net|msecnd\.net|azureedge\.net|microsoft\.com|microsoftonline\.com)$' -or $rel -match '^[a-z][a-z0-9+.-]*:|^//') {
                            $erros += "CDN ignorada por não ser confiável: $cdn"
                            continue
                        }
                        $tmp = Join-Path ([IO.Path]::GetTempPath()) ("logo-{0}" -f [guid]::NewGuid())
                        try {
                            Invoke-WebRequest -Uri ("https://$cdn/" + $rel.TrimStart('/')) -OutFile $tmp -UseBasicParsing
                            if ((Test-Path $tmp) -and (Get-Item $tmp).Length -gt 0) { $bytes = [IO.File]::ReadAllBytes($tmp) }
                        }
                        catch { $erros += "CDN: $($_.Exception.Message)" }
                        finally { Remove-Item $tmp -Force -ErrorAction SilentlyContinue }
                    }
                    if (-not $bytes -and -not $meta.bannerLogoRelativeUrl -and -not $meta.squareLogoRelativeUrl) { $erros += 'O tenant não tem logo configurado em Entra ID > Identidade visual da empresa.' }
                }
                catch { $erros += "branding: $($_.Exception.Message)" }
            }
            if (-not $bytes -and $erros) { Write-Host ("Logo via Graph indisponível:`n   " + (($erros | Select-Object -Unique) -join "`n   ")) -ForegroundColor DarkGray }
        }
    }
    catch { }
    if (-not $bytes -or $bytes.Length -gt 1MB) { return $null }
    $mime = if ($bytes[0] -eq 0x89 -and $bytes[1] -eq 0x50) { 'image/png' }
            elseif ($bytes[0] -eq 0xFF -and $bytes[1] -eq 0xD8) { 'image/jpeg' }
            elseif ($bytes[0] -eq 0x47 -and $bytes[1] -eq 0x49) { 'image/gif' }
            elseif ([Text.Encoding]::UTF8.GetString($bytes, 0, [math]::Min(300, $bytes.Length)) -match '<svg|<\?xml') { 'image/svg+xml' }
            else { return $null }
    "data:$mime;base64," + [Convert]::ToBase64String($bytes)
}

function Connect-Graph([string[]]$ScopeList) {
    # Cadeia de login: pop-up (WAM) -> navegador -> código de dispositivo.
    # A barra de progresso é encerrada antes para não esconder mensagens/códigos do login.
    # Trava de segurança: o script só aceita escopos de LEITURA (*.Read / *.Read.All).
    $naoLeitura = @($ScopeList | Where-Object { $_ -notmatch '\.Read(\.All)?$' })
    if ($naoLeitura.Count) { throw "Escopo(s) que não são somente leitura foram bloqueados: $($naoLeitura -join ', ')" }
    $cp = @{ Scopes = $ScopeList; NoWelcome = $true }
    if ($TenantId) { $cp.TenantId = $TenantId }
    Write-Progress -Activity 'Coletando dados do Microsoft 365' -Completed
    if (-not $UseDeviceCode) {
        try { Connect-MgGraph @cp | Out-Null; return }
        catch { Write-Warning "Login pelo pop-up falhou: $($_.Exception.Message)" }
        if (Get-Command Set-MgGraphOption -ErrorAction SilentlyContinue) {
            try {
                Write-Host 'Tentando login pelo navegador (sem WAM)...' -ForegroundColor Yellow
                Set-MgGraphOption -DisableLoginByWAM $true
                Connect-MgGraph @cp | Out-Null
                return
            }
            catch { Write-Warning "Login pelo navegador falhou: $($_.Exception.Message)" }
        }
    }
    Write-Host ''
    Write-Host 'LOGIN POR CÓDIGO DE DISPOSITIVO' -ForegroundColor Yellow
    Write-Host '  1) Abra https://microsoft.com/devicelogin em um navegador' -ForegroundColor Yellow
    Write-Host '  2) Digite o código exibido abaixo e entre com a conta desejada' -ForegroundColor Yellow
    Write-Host ''
    Connect-MgGraph @cp -UseDeviceAuthentication | Out-Null
}

# ---------- Estado da sessão (persiste entre as execuções do menu) ----------
$settingsUri = 'https://graph.microsoft.com/v1.0/admin/reportSettings'

# ---------- Menu principal (repete até escolher 0 - Sair) ----------
try {
while ($true) {
Clear-Host
Write-Host '=== Relatório Microsoft 365 (Microsoft Graph) ===' -ForegroundColor Cyan
Write-Host ''
Write-Host 'Qual relatório deseja gerar?' -ForegroundColor Yellow
Write-Host '   1 - SharePoint'
Write-Host '   2 - OneDrive'
Write-Host '   3 - Exchange'
Write-Host '   4 - SharePoint + OneDrive'
Write-Host '   5 - SharePoint + OneDrive + Exchange'
Write-Host '   0 - Sair (desconecta do Graph e do EXO e encerra o script)' -ForegroundColor DarkYellow
Write-Host ''
do { $op = (Read-Host 'Escolha uma opção [0-5]').Trim() } until ($op -match '^[0-5]$')
if ($op -eq '0') { break }

$inclSP = $op -in '1', '4', '5'
$inclOD = $op -in '2', '4', '5'
$inclEX = $op -in '3', '5'
$nomeEscopo = @{ '1' = 'SharePoint'; '2' = 'OneDrive'; '3' = 'Exchange'; '4' = 'SharePoint-OneDrive'; '5' = 'SharePoint-OneDrive-Exchange' }[$op]
Write-Host ''

# ---------- Módulos ----------
if (-not (Confirm-Module 'Microsoft.Graph.Authentication' 'Microsoft Graph')) {
    Write-Host 'Sem o módulo Microsoft Graph não é possível gerar o relatório.' -ForegroundColor Red
    [void](Read-Host 'Pressione ENTER para voltar ao menu')
    continue
}
Import-Module Microsoft.Graph.Authentication

$usarEXO = $false
if ($inclEX) {
    $usarEXO = $IncluirExchangeDetalhado.IsPresent
    if (-not $usarEXO) {
        Write-Host 'O Exchange pode ser lido só pelo Graph (uso, itens, cotas) ou também pelo módulo EXO' -ForegroundColor DarkGray
        Write-Host '(tipo da caixa, tamanho do arquivo morto, litigation hold; exige um segundo login).' -ForegroundColor DarkGray
        $usarEXO = Ask-YesNo 'Deseja incluir os detalhes via Exchange Online (EXO)?'
    }
    if ($usarEXO) {
        # O EXO NÃO é importado aqui: ele conflita com o Graph (MSAL) no mesmo processo. Roda em processo separado.
        if (Confirm-Module 'ExchangeOnlineManagement' 'Exchange Online') { }
        else { Write-Host 'EXO não será usado; o Exchange será lido apenas pelo Graph.' -ForegroundColor Yellow; $usarEXO = $false }
    }
}
Write-Host ''

# ---------- Permissões / sessão ----------
$Scopes = @('Reports.Read.All', 'Organization.Read.All', 'ReportSettings.Read.All')
if (-not $LogoPath) { $Scopes += 'OrganizationalBranding.Read.All' }   # logo da empresa (Entra ID > Identidade visual)
if ($inclSP) { $Scopes += 'Sites.Read.All', 'Group.Read.All' }

$ctx = Get-MgContext
$jaTem = @(); if ($ctx -and $ctx.Scopes) { $jaTem = @($ctx.Scopes) }
# Segurança: se a sessão existente (de outra ferramenta no mesmo PowerShell) tiver permissões de escrita, descarta e reconecta só com leitura.
if ($ctx -and @($jaTem | Where-Object { $_ -match 'ReadWrite|\.Write|FullControl|\.Manage|\.Send|\.Delete' }).Count) {
    Write-Host 'A sessão existente do Graph tem permissões de escrita; desconectando para usar somente leitura.' -ForegroundColor Yellow
    Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null
    $ctx = $null; $jaTem = @()
}
$precisaLogin = (-not $ctx) -or (@($Scopes | Where-Object { $_ -notin $jaTem }).Count -gt 0)
$ScopesConectar = @($Scopes)   # menor privilégio: pede somente o que a execução precisa (nunca herda escopos antigos)

Write-Host "Relatório selecionado: $nomeEscopo" -ForegroundColor Cyan
if ($precisaLogin) {
    Write-Host 'O usuário que vai logar precisa ter UMA destas funções no Entra ID (Azure AD):' -ForegroundColor Yellow
    Write-Host '   - SharePoint Administrator (SharePoint/OneDrive) / Exchange Administrator (Exchange)'
    Write-Host '   - Global Reader  /  Reports Reader  /  Global Administrator'
    if ($usarEXO) { Write-Host '   - Para o EXO: Exchange Administrator ou Global Reader' }
    Write-Host ''
    Write-Host 'Permissões (escopos delegados) que serão solicitadas no pop-up:' -ForegroundColor Yellow
    $Scopes | ForEach-Object { Write-Host "   - $_" }
    Write-Host ''
    Write-Host 'Se for a primeira vez, um administrador pode precisar dar o "consentimento" desses escopos.' -ForegroundColor DarkGray
    Write-Host 'Todas as permissões são SOMENTE LEITURA: o script não altera nada no tenant.' -ForegroundColor Green
    Write-Host ''
    [void](Read-Host 'Pressione ENTER para abrir o login da Microsoft (Ctrl+C cancela)')
}
else {
    Write-Host 'Sessão do Microsoft Graph já conectada com as permissões necessárias: login reaproveitado.' -ForegroundColor Green
}

# ---------- Progresso ----------
$script:Steps = 2 + $(if ($inclSP) { 4 } else { 0 }) + $(if ($inclOD) { 1 } else { 0 }) + $(if ($inclEX) { 1 + $(if ($usarEXO) { 1 } else { 0 }) } else { 0 }) + 1
$script:Cur = 0

try {
    # Login (pop-up Microsoft) - reaproveita a sessão se já estiver conectada com os escopos necessários
    if ($precisaLogin) {
        $script:Cur++
        Write-Host 'Aguardando o login da Microsoft...' -ForegroundColor Cyan
        Connect-Graph $ScopesConectar
        Write-Host 'Login concluído.' -ForegroundColor Green
    }
    else { Next-Step 'Reaproveitando a sessão do Microsoft Graph' }
    $ctx = Get-MgContext

    # Tenant
    Next-Step 'Identificando tenant'
    $org = (Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/organization').value[0]
    $rootHost = $null
    if ($inclSP) {
        $root = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/sites/root?$select=webUrl'
        $rootHost = ([uri]$root.webUrl).Host
    }

    # Nomes ocultos nos relatórios?
    try {
        # Somente leitura: o script apenas INFORMA; quem decide alterar é o administrador, manualmente.
        $ocultosNoTenant = [bool](Invoke-MgGraphRequest -Method GET -Uri $settingsUri).displayConcealedNames
        if ($ocultosNoTenant) {
            Write-Host 'Config atual: nomes OCULTOS nos relatórios do Microsoft 365.' -ForegroundColor Yellow
            Write-Host '  * O relatório sai com identificadores no lugar de nomes/URLs (a classificação público/privado continua válida).' -ForegroundColor DarkGray
            Write-Host '  * Para ver os nomes reais, um administrador pode desmarcar a ocultação em:' -ForegroundColor DarkGray
            Write-Host '    Admin Center > Configurações > Configurações da organização > Relatórios' -ForegroundColor DarkGray
        }
        else { Write-Host 'Config atual: nomes reais já são exibidos.' -ForegroundColor Green }
    }
    catch { Write-Warning "Não foi possível ler a config de relatórios (falta de permissão?): $($_.Exception.Message)" }

    $refresh = $null
    $spData = $null; $odData = $null; $exData = $null
    $ocultos = $false

    # ================= SharePoint =================
    if ($inclSP) {
        Next-Step 'Baixando uso dos sites SharePoint'
        $spRaw = Get-GraphReportCsv 'getSharePointSiteUsageDetail'
        $refresh = ($spRaw | Select-Object -First 1).'Report Refresh Date'
        if (@($spRaw | Where-Object { -not $_.'Site URL' }).Count) { $ocultos = $true }

        Next-Step 'Listando grupos do Microsoft 365'
        $groups = @(Get-GraphPaged 'https://graph.microsoft.com/v1.0/groups?$filter=groupTypes/any(c:c eq ''Unified'')&$select=id,displayName,visibility&$top=999')

        # Vínculo feito pelo ID do site (funciona mesmo com nomes/URLs ocultos)
        Next-Step 'Vinculando sites e owners aos grupos'
        $siteByUrl = @{}; $siteById = @{}
        $total = $groups.Count
        for ($i = 0; $i -lt $total; $i += 10) {
            Step "Vinculando sites e owners aos grupos ($([math]::Min($i + 10, $total))/$total)" ([int](($i / [math]::Max($total, 1)) * 100))
            $chunk = $groups[$i..([math]::Min($i + 9, $total - 1))]
            $reqs = @(); $n = 0
            foreach ($g in $chunk) {
                $n++
                $reqs += @{ id = "s$n"; method = 'GET'; url = "/groups/$($g.id)/sites/root?`$select=id,webUrl" }
                $reqs += @{ id = "o$n"; method = 'GET'; url = "/groups/$($g.id)/owners?`$select=id&`$top=1" }
            }
            $resp = $null
            for ($try = 0; $try -lt 4 -and -not $resp; $try++) {
                try { $resp = Invoke-MgGraphRequest -Method POST -Uri 'https://graph.microsoft.com/v1.0/$batch' -Body (@{ requests = $reqs } | ConvertTo-Json -Depth 5) -ContentType 'application/json' }
                catch { Start-Sleep -Seconds (3 * ($try + 1)) }
            }
            if ($resp) {
                foreach ($r in $resp.responses) {
                    $g = $chunk[[int]($r.id.Substring(1)) - 1]
                    if ($r.id.StartsWith('o')) {
                        if ($r.status -eq 200) { $g['semOwner'] = (@($r.body.value).Count -eq 0) }
                    }
                    elseif ($r.status -eq 200 -and $r.body.id) {
                        $parts = $r.body.id -split ','
                        if ($parts.Count -ge 2) { $siteById[$parts[1].ToLower()] = $g }
                        if ($r.body.webUrl) { $siteByUrl[$r.body.webUrl.TrimEnd('/').ToLower()] = $g }
                    }
                }
            }
        }

        Next-Step 'Obtendo cota total do tenant'
        $quotaBytes = [int64]($QuotaTB * 1TB)
        if ($quotaBytes -eq 0 -and -not $SkipSPOQuota -and (Get-Module -ListAvailable -Name Microsoft.Online.SharePoint.PowerShell)) {
            try {
                $adminUrl = 'https://' + ($rootHost -replace '\.sharepoint\.com$', '-admin.sharepoint.com')
                if ($PSVersionTable.PSEdition -eq 'Core') { Import-Module Microsoft.Online.SharePoint.PowerShell -UseWindowsPowerShell -DisableNameChecking }
                else { Import-Module Microsoft.Online.SharePoint.PowerShell -DisableNameChecking }
                Connect-SPOService -Url $adminUrl
                $quotaBytes = [int64](Get-SPOTenant).StorageQuota * 1MB
            }
            catch { Write-Warning "Não foi possível obter a cota via SPO: $($_.Exception.Message)" }
        }

        $sites = foreach ($r in ($spRaw | Where-Object { $_.'Is Deleted' -ne 'True' })) {
            $url = $r.'Site URL'
            $sid = [string]$r.'Site Id'
            $g = $null
            if ($sid) { $g = $siteById[$sid.Trim().ToLower()] }
            if (-not $g -and $url) { $g = $siteByUrl[$url.TrimEnd('/').ToLower()] }
            $tipo = $r.'Root Web Template'
            $nome = if ($g) { $g.displayName } elseif ($url) { ($url.TrimEnd('/') -split '/')[-1] } else { '(oculto)' }
            $acesso = if ($g) { if ($g.visibility -eq 'Public') { 'Público' } else { 'Privado' } }
                      elseif ($tipo -eq 'Group') { 'Indeterminado' }
                      else { 'Sem grupo' }
            $semDono = (-not $r.'Owner Display Name' -and -not $r.'Owner Principal Name') -or ($g -and $g['semOwner'] -eq $true)
            [pscustomobject]@{
                nome     = $nome
                url      = $url
                tipo     = $tipo
                acesso   = $acesso
                semDono  = [bool]$semDono
                dono     = $r.'Owner Display Name'
                arquivos = ToLong $r.'File Count'
                ativos   = ToLong $r.'Active File Count'
                usado    = ToLong $r.'Storage Used (Byte)'
                ultima   = $r.'Last Activity Date'
            }
        }
        $sites = @($sites | Sort-Object usado -Descending)
        $spData = [pscustomobject]@{
            quota = $quotaBytes
            usado = [int64](($sites | Measure-Object usado -Sum).Sum)
            sites = $sites.Count
            arqs  = [int64](($sites | Measure-Object arquivos -Sum).Sum)
            lista = $sites
        }
    }

    # ================= OneDrive =================
    if ($inclOD) {
        Next-Step 'Baixando uso do OneDrive'
        $odRaw = Get-GraphReportCsv 'getOneDriveUsageAccountDetail'
        if (-not $refresh) { $refresh = ($odRaw | Select-Object -First 1).'Report Refresh Date' }
        if (@($odRaw | Where-Object { -not $_.'Site URL' }).Count) { $ocultos = $true }
        $drives = foreach ($r in ($odRaw | Where-Object { $_.'Is Deleted' -ne 'True' })) {
            [pscustomobject]@{
                dono     = $r.'Owner Display Name'
                upn      = $r.'Owner Principal Name'
                url      = $r.'Site URL'
                arquivos = ToLong $r.'File Count'
                ativos   = ToLong $r.'Active File Count'
                usado    = ToLong $r.'Storage Used (Byte)'
                alocado  = ToLong $r.'Storage Allocated (Byte)'
                ultima   = $r.'Last Activity Date'
            }
        }
        $drives = @($drives | Sort-Object usado -Descending)
        $odData = [pscustomobject]@{
            alocado = [int64](($drives | Measure-Object alocado -Sum).Sum)
            usado   = [int64](($drives | Measure-Object usado -Sum).Sum)
            contas  = $drives.Count
            arqs    = [int64](($drives | Measure-Object arquivos -Sum).Sum)
            lista   = $drives
        }
    }

    # ================= Exchange =================
    if ($inclEX) {
        Next-Step 'Baixando uso das caixas de e-mail (Exchange)'
        $exRaw = Get-GraphReportCsv 'getMailboxUsageDetail'
        if (-not $refresh) { $refresh = ($exRaw | Select-Object -First 1).'Report Refresh Date' }
        if (@($exRaw | Where-Object { -not $_.'User Principal Name' }).Count) { $ocultos = $true }

        $exoMap = @{}
        if ($usarEXO) {
            Next-Step 'Exchange Online (EXO): segundo login em processo separado'
            Write-Progress -Activity 'Coletando dados do Microsoft 365' -Completed
            Write-Host 'Abrindo login do Exchange Online (processo separado)...' -ForegroundColor Yellow
            $exoScript = Join-Path ([IO.Path]::GetTempPath()) ("exo-{0}.ps1" -f [guid]::NewGuid())
            $exoOut = Join-Path ([IO.Path]::GetTempPath()) ("exo-{0}.json" -f [guid]::NewGuid())
            @'
param([string]$OutFile)
$ErrorActionPreference = 'Stop'
function ParseBytes($v) { $s = [string]$v; if ($s -match '\(([\d,\.]+)\s*bytes\)') { return [int64]($Matches[1] -replace '[,\.]', '') }; return 0L }
Import-Module ExchangeOnlineManagement
Connect-ExchangeOnline -ShowBanner:$false
$mbxs = @(Get-EXOMailbox -ResultSize Unlimited -Properties ArchiveStatus, LitigationHoldEnabled)
$res = @()
$k = 0
foreach ($m in $mbxs) {
    $k++
    if ($k % 20 -eq 0 -or $k -eq $mbxs.Count) { Write-Host "Lendo caixas no EXO ($k/$($mbxs.Count))" }
    $arq = 0L
    if ($m.ArchiveStatus -eq 'Active') {
        try { $arq = ParseBytes (Get-EXOMailboxStatistics -UserPrincipalName $m.UserPrincipalName -Archive).TotalItemSize } catch { }
    }
    $res += [pscustomobject]@{ upn = [string]$m.UserPrincipalName; tipo = [string]$m.RecipientTypeDetails; arquivoMorto = $arq; litigio = [bool]$m.LitigationHoldEnabled }
}
$json = ConvertTo-Json -InputObject $res -Depth 4
if ($res.Count -eq 1) { $json = "[$json]" }   # garante array quando há uma única caixa
Set-Content -Path $OutFile -Value $json -Encoding UTF8
Disconnect-ExchangeOnline -Confirm:$false -ErrorAction SilentlyContinue
'@ | Set-Content -Path $exoScript -Encoding UTF8
            try {
                $psExe = (Get-Process -Id $PID).Path
                & $psExe -NoProfile -ExecutionPolicy Bypass -File $exoScript -OutFile $exoOut
                if ((Test-Path $exoOut) -and (Get-Item $exoOut).Length -gt 0) {
                    foreach ($e in @(Get-Content $exoOut -Raw -Encoding UTF8 | ConvertFrom-Json)) {
                        if ($e.upn) { $exoMap[$e.upn.ToLower()] = @{ tipo = $e.tipo; arquivoMorto = [int64]$e.arquivoMorto; litigio = [bool]$e.litigio } }
                    }
                }
                else { Write-Warning 'O EXO não retornou dados; o Exchange será exibido apenas com os dados do Graph.'; $usarEXO = $false }
            }
            catch { Write-Warning "Falha no EXO: $($_.Exception.Message). Seguindo apenas com o Graph."; $usarEXO = $false }
            finally { Remove-Item $exoScript, $exoOut -Force -ErrorAction SilentlyContinue }
        }

        $boxes = foreach ($r in ($exRaw | Where-Object { $_.'Is Deleted' -ne 'True' })) {
            $upn = $r.'User Principal Name'
            $e = if ($upn) { $exoMap[$upn.ToLower()] } else { $null }
            [pscustomobject]@{
                nome       = $r.'Display Name'
                upn        = $upn
                itens      = ToLong $r.'Item Count'
                usado      = ToLong $r.'Storage Used (Byte)'
                aviso      = ToLong $r.'Issue Warning Quota (Byte)'
                cotaEnvio  = ToLong $r.'Prohibit Send Quota (Byte)'
                cota       = ToLong $r.'Prohibit Send/Receive Quota (Byte)'
                excItens   = ToLong $r.'Deleted Item Count'
                excTam     = ToLong $r.'Deleted Item Size (Byte)'
                temArquivo = ($r.'Has Archive' -eq 'True')
                criada     = $r.'Created Date'
                ultima     = $r.'Last Activity Date'
                tipo       = if ($e) { $e.tipo } else { $null }
                arquivoMorto = if ($e) { $e.arquivoMorto } else { 0 }
                litigio    = if ($e) { $e.litigio } else { $false }
            }
        }
        $boxes = @($boxes | Sort-Object usado -Descending)
        $exData = [pscustomobject]@{
            exo     = $usarEXO
            usado   = [int64](($boxes | Measure-Object usado -Sum).Sum)
            caixas  = $boxes.Count
            itens   = [int64](($boxes | Measure-Object itens -Sum).Sum)
            lista   = $boxes
        }
    }

    # ================= HTML =================
    Next-Step 'Gerando HTML'
    $logo = Get-LogoDataUri $org.id
    if (-not $logo) { Write-Host 'Logo não encontrado (use -LogoPath para informar um arquivo); o relatório sai sem logo.' -ForegroundColor DarkGray }
    $data = [pscustomobject]@{
        titulo   = $nomeEscopo
        tenant   = $org.displayName
        geradoEm = (Get-Date).ToString('dd/MM/yyyy HH:mm')
        usuario  = $ctx.Account
        periodo  = $Period
        refresh  = $refresh
        ocultos  = $ocultos
        sp       = $spData
        od       = $odData
        ex       = $exData
        logo     = $logo
    }

    $json = ($data | ConvertTo-Json -Depth 7 -Compress) -replace '</', '<\/' -replace '<!--', '<!--'
    $template = Get-Content -Path (Join-Path $PSScriptRoot 'template.html') -Raw -Encoding UTF8
    $html = $template.Replace('/*__DATA__*/null', $json)

    if (-not (Test-Path $OutputFolder)) { New-Item -ItemType Directory -Path $OutputFolder -Force | Out-Null }
    $arquivo = Join-Path $OutputFolder ("Relatorio-{0}_{1}.html" -f $nomeEscopo, (Get-Date -Format 'yyyy-MM-dd_HH-mm'))
    Set-Content -Path $arquivo -Value $html -Encoding UTF8

    Write-Progress -Activity 'Coletando dados do Microsoft 365' -Completed
    Write-Host "`nRelatório gerado: $arquivo" -ForegroundColor Green
    Start-Process $arquivo
}
catch {
    Write-Progress -Activity 'Coletando dados do Microsoft 365' -Completed
    Write-Host "`nErro: $($_.Exception.Message)" -ForegroundColor Red
    if ($_.Exception.Message -match 'Forbidden|Authorization|403') {
        Write-Host 'Verifique se o usuário tem a função necessária (SharePoint/Exchange Administrator ou Global Reader) e se os escopos foram consentidos.' -ForegroundColor Yellow
    }
}

Write-Host ''
[void](Read-Host 'Pressione ENTER para voltar ao menu')
}   # fim do while (menu)
}
finally {
    Write-Progress -Activity 'Coletando dados do Microsoft 365' -Completed
    Write-Host "`nEncerrando..." -ForegroundColor Cyan
    # O EXO roda em processo separado e já se desconecta ao terminar cada coleta; aqui garantimos qualquer sessão residual.
    if (Get-Command Disconnect-ExchangeOnline -ErrorAction SilentlyContinue) { Disconnect-ExchangeOnline -Confirm:$false -ErrorAction SilentlyContinue }
    if (Get-Command Disconnect-SPOService -ErrorAction SilentlyContinue) { Disconnect-SPOService -ErrorAction SilentlyContinue }
    Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null
    Write-Host 'Sessões do Microsoft Graph e do Exchange Online encerradas. Até logo!' -ForegroundColor Green
}
