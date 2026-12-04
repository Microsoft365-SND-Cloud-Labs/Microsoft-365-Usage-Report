<p align="center">
  <img src="docs/images/header-banner-v2.svg" alt="SND · Microsoft · SharePoint · OneDrive · Exchange Online" width="700">
</p>

# Microsoft 365 Usage Report

🌐 **[English](#english) · [Português](#português) · [Español](#español)**

---

## English

### Microsoft 365 Usage Report

A PowerShell + Microsoft Graph script that builds a single, self-contained HTML report about **SharePoint**, **OneDrive** and **Exchange Online**: storage, files, sites, access, owners and more.

#### What it does

- Interactive **menu**: SharePoint, OneDrive, Exchange or a combination.
- Interactive **Microsoft sign-in** (pop-up) and a **progress bar** while data is collected.
- Shows the **roles and permissions** needed *before* asking you to sign in. All of them are **read-only**.
- Checks the Microsoft Graph (and Exchange Online) modules and **asks before installing** anything.
- Generates **one HTML file** with KPIs, Top 10 rankings, charts and searchable tables, a **language switch (EN / PT / ES)**, your company **logo** and a footer.
- Saves the file with the **date at the end of the name**.
- After each run the **menu comes back**; option **0 – Exit** disconnects from Graph and EXO and ends the script.

![Report preview (sample data)](docs/images/report-preview-en.svg)

#### Requirements

- Windows PowerShell 5.1 or PowerShell 7+, with internet access.
- An account with one of these roles: *SharePoint Administrator*, *Exchange Administrator*, *Global Reader*, *Reports Reader* or *Global Administrator*.
- All permissions are **read-only**: the script never changes anything in your tenant.
- Optional modules (the script offers to install them): `Microsoft.Graph.Authentication` (required), `ExchangeOnlineManagement` (Exchange details) and `Microsoft.Online.SharePoint.PowerShell` (tenant quota).

Delegated Microsoft Graph permissions requested at sign-in (the script lists them before the pop-up):

| Scope | Used for | When |
| --- | --- | --- |
| `Reports.Read.All` | Usage reports (SharePoint, OneDrive, Exchange) | Always |
| `Organization.Read.All` | Tenant name | Always |
| `ReportSettings.Read.All` | Detect whether names are concealed in reports | Always |
| `Sites.Read.All` · `Group.Read.All` | Link sites to Microsoft 365 groups (public/private) and read owners | SharePoint |
| `OrganizationalBranding.Read.All` | Company logo from Entra ID | Unless `-LogoPath` is used |

> 💡 The first time, an administrator may need to grant consent to these scopes.

#### Files

| File | Purpose |
| --- | --- |
| `Get-SharePointReport.ps1` | The script (menu, sign-in, collection, HTML generation). |
| `template.html` | Report layout. **Must stay in the same folder as the script.** |
| `docs/images/` | Images used by this documentation. |
| `Relatorio-<scope>_<yyyy-MM-dd_HH-mm>.html` | Generated report (output). |

#### Quick start

1. Put `Get-SharePointReport.ps1` and `template.html` in the same folder.
2. Open PowerShell in that folder and run the script.
3. Choose the report (1 to 5), answer the questions and press ENTER to open the Microsoft sign-in.
4. Wait for the progress bar; the HTML opens automatically in your browser.

```powershell
.\Get-SharePointReport.ps1

# examples
.\Get-SharePointReport.ps1 -Period D90 -QuotaTB 5.5
.\Get-SharePointReport.ps1 -LogoPath "C:\logos\company.png"
.\Get-SharePointReport.ps1 -UseDeviceCode -TenantId "contoso.onmicrosoft.com"
```

> 💡 If PowerShell blocks the script: `Unblock-File .\Get-SharePointReport.ps1` or `powershell -ExecutionPolicy Bypass -File .\Get-SharePointReport.ps1`.

![Menu, permissions screen and progress bar (console text is in Portuguese)](docs/images/terminal-menu.svg)

**Menu options**

| Option | Report |
| --- | --- |
| 1 | SharePoint |
| 2 | OneDrive |
| 3 | Exchange |
| 4 | SharePoint + OneDrive |
| 5 | SharePoint + OneDrive + Exchange |
| 0 | Exit (disconnects from Graph and EXO and ends the script) |

**Parameters** (all optional)

| Parameter | Description |
| --- | --- |
| `-OutputFolder` | Folder where the HTML is saved (default: script folder). |
| `-Period` | Usage report period: `D7`, `D30` (default), `D90`, `D180`. |
| `-QuotaTB` | Total SharePoint quota in TB (otherwise shown as n/a unless the SPO module is installed). |
| `-SkipSPOQuota` | Do not try to read the quota with the SharePoint Online module. |
| `-IncluirExchangeDetalhado` | Use the Exchange Online module (mailbox type, archive size, litigation hold) without asking. |
| `-TenantId` | Tenant to sign in to (useful with a customer account), e.g. `contoso.onmicrosoft.com`. |
| `-UseDeviceCode` | Force the device-code sign-in (open the URL, type the code). |
| `-LogoPath` | Local logo file (PNG/JPG/GIF/SVG up to 1 MB). If omitted, the logo comes from the Entra ID branding. |

#### How it works

![Execution flow](docs/images/flow-en.svg)

| Step | What happens |
| --- | --- |
| 1 · Menu | You pick the report. The script only collects what you chose, so permissions and progress adapt to the choice. |
| 2 · Modules | Checks `Microsoft.Graph.Authentication`; if missing, **asks** before installing (declining stops the script). If you choose Exchange, it asks whether to include Exchange Online (EXO) details and checks that module too. |
| 3 · Permissions | Lists the required roles and Graph scopes. Nothing opens until you press ENTER. |
| 4 · Sign-in | Opens the Microsoft pop-up (`Connect-MgGraph`). If it fails, it tries the browser and then a **device code** (the progress bar is hidden during sign-in so the code stays visible). `-UseDeviceCode` forces the device code and `-TenantId` selects the tenant. |
| 5 · Concealed names | Reads `/admin/reportSettings` (**read-only**). If names are concealed, the script only **informs** you and shows where an administrator can change it; it never changes tenant settings. |
| 6 · Collection | Downloads the Graph usage reports and, for SharePoint, lists Microsoft 365 groups and links each site to its group by **Site ID** in `$batch` calls (also reading group owners). With EXO, mailbox details are read in a **separate PowerShell process** (own sign-in) to avoid library conflicts with Graph. |
| 7 · HTML | Reads `template.html`, injects the data as JSON and embeds the logo (from `-LogoPath` or Entra ID branding). |
| 8 · Output | Saves `Relatorio-<scope>_<date>.html`, opens it and goes back to the menu. |
| 9 · Exit (option 0) | Disconnects Microsoft Graph, Exchange Online and SharePoint Online and ends the script. |

#### Session and exit

- After a report is generated the menu **returns**, so you can run another option without restarting the script.
- The Microsoft Graph sign-in is **reused**: a new sign-in only happens if the next option needs scopes that were not granted yet.
- Option **0 – Exit** **disconnects Microsoft Graph, Exchange Online and SharePoint Online** and ends the script. Ctrl+C triggers the same clean-up.

> 💡 Exchange Online runs in a separate process and disconnects itself at the end of each collection; on exit the script also closes any leftover EXO/SPO session.

#### Data sources

![Data sources and processing](docs/images/architecture-en.svg)

| Report | Microsoft Graph / EXO source |
| --- | --- |
| SharePoint | `reports/getSharePointSiteUsageDetail`, `groups` (Unified), `$batch` → `groups/{id}/sites/root` and `groups/{id}/owners` |
| OneDrive | `reports/getOneDriveUsageAccountDetail` |
| Exchange | `reports/getMailboxUsageDetail`; optional EXO: `Get-EXOMailbox`, `Get-EXOMailboxStatistics -Archive` |
| Common | `/organization`, `/organization/{id}/branding`, `/admin/reportSettings` |

#### What the report shows

**SharePoint** – tenant quota (if known), storage used, active sites, files, migratable sites, public / private / no-group counts, sites without owner, Top 10 by size and by files, access and type charts, and a table with name, URL, type, access, migration tag, owner, files, size and last activity.

**OneDrive** – total allocated, used, accounts, files, accounts above 75 % usage, Top 10 by size and by files, usage charts and a table per account.

**Exchange** – mailboxes, storage, items, mailboxes above 75 % of quota, with archive, inactive for more than 90 days, Top 10 by size and items, quota-band chart and a table per mailbox. With the EXO option the report also splits the tenant by **mailbox type**: cards with the number of mailboxes and the **total storage of UserMailbox and SharedMailbox** (plus other types such as RoomMailbox, when they exist), each with its share of the total storage and the average size per mailbox, a **"Storage by mailbox type"** chart and a **"Mailboxes by type"** chart. EXO also adds litigation hold and archive size. Sizes come from the Microsoft 365 mailbox usage report; the archive size read through EXO is shown separately.

Every table can be **searched, filtered and sorted**; large tables show 100 rows at a time.

#### Classification rules

| Label | Rule |
| --- | --- |
| Public / Private | Site connected to a Microsoft 365 group; uses the group visibility. The link is made by **Site ID**, so it works even when names are concealed. |
| No group | Site without a group (e.g. communication sites, system sites). |
| Unclassified | Group-template site whose group link was not found (e.g. deleted group). |
| No owner | No owner in the usage report, or a group with zero owners. |
| Migratable / System | Heuristic by template and URL: Application Catalog, Search Center, Content Type Hub, My Site Host, Redirect, Tenant Admin, Compliance Policy Center, eDiscovery, Records Center, Home Site, root site and standard system URLs are **System**; everything else is **Migratable**. |

> 💡 The usage report does not say who created a site, so "Migratable" is an approximation. Hover over the tag to see the reason.

#### Concealed names

By default Microsoft 365 may hide names and URLs in usage reports (you see hashes). The script is **read-only**: it detects this, tells you, and generates the report with identifiers instead of names. To see real names, an administrator can clear the concealment option in Admin Center → Settings → Org settings → Reports. Public/private/no-group classification works either way because it uses the **Site ID**.

#### Language, logo and footer

- **Language:** buttons EN / PT / ES in the top-right corner; English is the default and the last choice is remembered by the browser.
- **Logo:** top-right corner. Order of lookup: `-LogoPath` → Entra ID branding (banner, then square logo, then CDN). It is embedded in the HTML. The tenant needs a logo configured in *Entra ID → Company branding*.
- **Footer:** credits and LinkedIn link.

#### Limitations

- Usage reports from Microsoft 365 are **24–48 hours behind**; the date appears in the report header.
- The **tenant quota** is not exposed by Graph: use `-QuotaTB` or install the SPO module; otherwise it shows *n/a*.
- Exchange via Graph does not separate mailbox types or archive size; use the EXO option for that (second sign-in, slower in big tenants).
- With concealed names and EXO, mailbox type may show *n/a* because the report logins are hashed.

#### Verify the download (SHA256)

The repository publishes the SHA256 hash of the script and of the template in `SHA256SUMS.txt`. After downloading, compare it with the hash of your local copy to confirm it is exactly the published script.

| File | Expected SHA256 (letter case does not matter) |
| --- | --- |
| `Get-SharePointReport.ps1` | `1caf66bb8cfd3bd873bf0769a96a418179d1046ff59f731610aef2b46afa802a` |
| `template.html` | `1bd4af5c7f5196fd00ba4ef78db0af1cd7a8d18cd8d464c586dcb5270f4892ab` |

```powershell
# 1) hash of the file you downloaded (compare it with SHA256SUMS.txt)
Get-FileHash .\Get-SharePointReport.ps1 -Algorithm SHA256

# 2) or compare automatically (prints True when identical)
$expected = ((Get-Content .\SHA256SUMS.txt | Where-Object { $_ -match 'Get-SharePointReport.ps1' }) -split '\s+')[0]
(Get-FileHash .\Get-SharePointReport.ps1 -Algorithm SHA256).Hash -eq $expected
```

> 💡 If the values differ, **do not run the script**: download it again from the official repository. For extra assurance, compare also with the hash the author sent you through another channel (e.g. e-mail). `SHA256SUMS.txt` is updated whenever the script changes.

#### Security

- **Read-only by design:** every Graph scope is `*.Read` / `*.Read.All`. The script refuses to sign in with any other scope, and drops an existing session that carries write permissions.
- Delegated permissions: the script can never do more than the signed-in user **and** the granted read scopes allow.
- The only `POST` is the Graph `$batch` endpoint, used to group read (`GET`) queries. The Exchange Online module runs only `Get-*` cmdlets.
- Nothing is uploaded: the report is a local, self-contained HTML (no external scripts, fonts or CDNs). Names coming from your tenant are HTML-escaped before display.
- The logo is downloaded only over HTTPS from Microsoft CDN hosts, or read from the file you pass in `-LogoPath`.
- Modules are installed only after you confirm, from the PowerShell Gallery, for the current user.
- The report contains tenant data: store and share it as **confidential** (note: if the folder is synced to OneDrive/SharePoint, the file is synced too).
- Least privilege: prefer *Global Reader* + *Reports Reader* over administrator roles; the script does not need write rights.

#### Troubleshooting

| Problem | Cause / solution |
| --- | --- |
| Names appear as hashes | The tenant conceals names in reports. An administrator can change it in Admin Center → Settings → Org settings → Reports (the script never changes it). |
| Stuck at "waiting for sign-in" or the pop-up closes | Use `-UseDeviceCode` (open the URL and type the code) and, for another tenant, `-TenantId`. If you were signed in with another account, choose option 0 first. |
| Quota shows n/a | Use `-QuotaTB` or install `Microsoft.Online.SharePoint.PowerShell`. |
| `NullReferenceException … RuntimeBroker` at sign-in | Library conflict between Graph and Exchange modules. The script isolates EXO in a separate process and falls back to device-code sign-in. |
| 403 / Forbidden | The account lacks a required role or the scopes were not consented. |
| "Logo not found" | No logo in Entra ID branding or missing consent; use `-LogoPath`. |
| Security key (FIDO2)/MFA prompt | Comes from your tenant's Conditional Access / authentication policy, not from the script. Answer **N** to the EXO question to avoid the second sign-in. |
| Script blocked | `Unblock-File` or run with `-ExecutionPolicy Bypass`. |

#### Author

Developed by **Marcelo Gonçalves** — [LinkedIn](https://br.linkedin.com/in/marcelocloud)

---

## Português

### Relatório de Uso do Microsoft 365

Script PowerShell + Microsoft Graph que gera um único relatório HTML, autocontido, sobre **SharePoint**, **OneDrive** e **Exchange Online**: armazenamento, arquivos, sites, acesso, owners e mais.

#### O que faz

- **Menu** interativo: SharePoint, OneDrive, Exchange ou combinações.
- **Login Microsoft** interativo (pop-up) e **barra de progresso** durante a coleta.
- Mostra as **funções e permissões** necessárias *antes* de pedir o login. Todas são **somente leitura**.
- Verifica os módulos Microsoft Graph (e Exchange Online) e **pergunta antes de instalar**.
- Gera **um arquivo HTML** com KPIs, rankings Top 10, gráficos e tabelas com busca, **chave de idioma (EN / PT / ES)**, **logo** da empresa e rodapé.
- Salva o arquivo com a **data no final do nome**.
- Após cada execução o **menu volta**; a opção **0 – Sair** desconecta do Graph e do EXO e encerra o script.

![Prévia do relatório (dados de exemplo)](docs/images/report-preview-pt.svg)

#### Requisitos

- Windows PowerShell 5.1 ou PowerShell 7+, com acesso à internet.
- Conta com uma destas funções: *SharePoint Administrator*, *Exchange Administrator*, *Global Reader*, *Reports Reader* ou *Global Administrator*.
- Todas as permissões são **somente leitura**: o script nunca altera nada no tenant.
- Módulos (o script oferece instalar): `Microsoft.Graph.Authentication` (obrigatório), `ExchangeOnlineManagement` (detalhes do Exchange) e `Microsoft.Online.SharePoint.PowerShell` (cota do tenant).

Permissões delegadas do Microsoft Graph solicitadas no login (o script as lista antes do pop-up):

| Escopo | Para quê | Quando |
| --- | --- | --- |
| `Reports.Read.All` | Relatórios de uso (SharePoint, OneDrive, Exchange) | Sempre |
| `Organization.Read.All` | Nome do tenant | Sempre |
| `ReportSettings.Read.All` | Detectar se os nomes estão ocultos nos relatórios | Sempre |
| `Sites.Read.All` · `Group.Read.All` | Ligar sites aos grupos do Microsoft 365 (público/privado) e ler owners | SharePoint |
| `OrganizationalBranding.Read.All` | Logo da empresa no Entra ID | Exceto com `-LogoPath` |

> 💡 Na primeira vez, um administrador pode precisar dar o consentimento desses escopos.

#### Arquivos

| Arquivo | Função |
| --- | --- |
| `Get-SharePointReport.ps1` | O script (menu, login, coleta, geração do HTML). |
| `template.html` | Layout do relatório. **Precisa ficar na mesma pasta do script.** |
| `docs/images/` | Imagens usadas nesta documentação. |
| `Relatorio-<escopo>_<yyyy-MM-dd_HH-mm>.html` | Relatório gerado (saída). |

#### Como usar

1. Coloque `Get-SharePointReport.ps1` e `template.html` na mesma pasta.
2. Abra o PowerShell nessa pasta e execute o script.
3. Escolha o relatório (1 a 5), responda às perguntas e pressione ENTER para abrir o login da Microsoft.
4. Acompanhe a barra de progresso; o HTML abre sozinho no navegador.

```powershell
.\Get-SharePointReport.ps1

# exemplos
.\Get-SharePointReport.ps1 -Period D90 -QuotaTB 5.5
.\Get-SharePointReport.ps1 -LogoPath "C:\logos\empresa.png"
.\Get-SharePointReport.ps1 -UseDeviceCode -TenantId "contoso.onmicrosoft.com"
```

> 💡 Se o PowerShell bloquear o script: `Unblock-File .\Get-SharePointReport.ps1` ou `powershell -ExecutionPolicy Bypass -File .\Get-SharePointReport.ps1`.

![Menu, tela de permissões e barra de progresso](docs/images/terminal-menu.svg)

**Opções do menu**

| Opção | Relatório |
| --- | --- |
| 1 | SharePoint |
| 2 | OneDrive |
| 3 | Exchange |
| 4 | SharePoint + OneDrive |
| 5 | SharePoint + OneDrive + Exchange |
| 0 | Sair (desconecta do Graph e do EXO e encerra o script) |

**Parâmetros** (todos opcionais)

| Parâmetro | Descrição |
| --- | --- |
| `-OutputFolder` | Pasta onde o HTML é salvo (padrão: pasta do script). |
| `-Period` | Período dos relatórios de uso: `D7`, `D30` (padrão), `D90`, `D180`. |
| `-QuotaTB` | Cota total do SharePoint em TB (sem isso aparece n/d, salvo se o módulo SPO estiver instalado). |
| `-SkipSPOQuota` | Não tenta ler a cota com o módulo SharePoint Online. |
| `-IncluirExchangeDetalhado` | Usa o módulo Exchange Online (tipo da caixa, arquivo morto, litigation hold) sem perguntar. |
| `-TenantId` | Tenant no qual entrar (útil com conta de cliente), ex.: `contoso.onmicrosoft.com`. |
| `-UseDeviceCode` | Força o login por código de dispositivo (abrir a URL e digitar o código). |
| `-LogoPath` | Arquivo de logo local (PNG/JPG/GIF/SVG até 1 MB). Se omitido, o logo vem do branding do Entra ID. |

#### Como funciona

![Fluxo de execução](docs/images/flow-pt.svg)

| Etapa | O que acontece |
| --- | --- |
| 1 · Menu | Você escolhe o relatório. O script coleta só o que foi escolhido, então permissões e progresso se adaptam. |
| 2 · Módulos | Verifica `Microsoft.Graph.Authentication`; se faltar, **pergunta** antes de instalar (recusar encerra o script). Se escolher Exchange, pergunta se quer incluir detalhes via Exchange Online (EXO) e verifica esse módulo também. |
| 3 · Permissões | Lista funções e escopos do Graph necessários. Nada abre até você pressionar ENTER. |
| 4 · Login | Abre o pop-up da Microsoft (`Connect-MgGraph`). Se falhar, tenta pelo navegador e depois por **código de dispositivo** (a barra de progresso fica oculta durante o login para o código aparecer). `-UseDeviceCode` força o código de dispositivo e `-TenantId` escolhe o tenant. |
| 5 · Nomes ocultos | Lê `/admin/reportSettings` (**somente leitura**). Se os nomes estiverem ocultos, o script apenas **informa** e indica onde um administrador pode alterar; ele nunca altera configurações do tenant. |
| 6 · Coleta | Baixa os relatórios de uso do Graph e, no SharePoint, lista os grupos do Microsoft 365 e liga cada site ao seu grupo pelo **Site ID** em chamadas `$batch` (lendo também os owners). Com EXO, os detalhes das caixas são lidos em um **processo PowerShell separado** (login próprio) para evitar conflito de bibliotecas com o Graph. |
| 7 · HTML | Lê o `template.html`, injeta os dados em JSON e embute o logo (de `-LogoPath` ou do branding do Entra ID). |
| 8 · Saída | Salva `Relatorio-<escopo>_<data>.html`, abre o arquivo e volta ao menu. |
| 9 · Sair (opção 0) | Desconecta do Microsoft Graph, do Exchange Online e do SharePoint Online e encerra o script. |

#### Sessão e saída

- Depois de gerar um relatório o menu **volta**, então você pode executar outra opção sem reiniciar o script.
- O login do Microsoft Graph é **reaproveitado**: só há novo login se a próxima opção precisar de escopos ainda não concedidos.
- A opção **0 – Sair** **desconecta do Microsoft Graph, do Exchange Online e do SharePoint Online** e encerra o script. Ctrl+C dispara a mesma limpeza.

> 💡 O Exchange Online roda em processo separado e se desconecta sozinho ao fim de cada coleta; na saída o script também encerra qualquer sessão residual de EXO/SPO.

#### Fontes de dados

![Fontes de dados e processamento](docs/images/architecture-pt.svg)

| Relatório | Fonte (Microsoft Graph / EXO) |
| --- | --- |
| SharePoint | `reports/getSharePointSiteUsageDetail`, `groups` (Unified), `$batch` → `groups/{id}/sites/root` e `groups/{id}/owners` |
| OneDrive | `reports/getOneDriveUsageAccountDetail` |
| Exchange | `reports/getMailboxUsageDetail`; EXO opcional: `Get-EXOMailbox`, `Get-EXOMailboxStatistics -Archive` |
| Comum | `/organization`, `/organization/{id}/branding`, `/admin/reportSettings` |

#### O que o relatório mostra

**SharePoint** – cota do tenant (se conhecida), espaço usado, sites ativos, arquivos, sites migráveis, quantidades de públicos / privados / sem grupo, sites sem owner, Top 10 por tamanho e por arquivos, gráficos de acesso e tipo, e uma tabela com nome, URL, tipo, acesso, etiqueta de migração, owner, arquivos, tamanho e última atividade.

**OneDrive** – total alocado, usado, contas, arquivos, contas acima de 75 % de uso, Top 10 por tamanho e por arquivos, gráficos de uso e tabela por conta.

**Exchange** – caixas, espaço, itens, caixas acima de 75 % da cota, com arquivo morto, inativas há mais de 90 dias, Top 10 por tamanho e itens, gráfico por faixa de cota e tabela por caixa. Com a opção EXO o relatório também separa o tenant por **tipo de caixa**: cartões com a quantidade de caixas e o **espaço total de UserMailbox e SharedMailbox** (e de outros tipos, como RoomMailbox, quando existirem), cada um com a sua participação no espaço total e o tamanho médio por caixa, um gráfico **"Espaço por tipo de caixa"** e um gráfico **"Caixas por tipo"**. O EXO também traz litigation hold e o tamanho do arquivo morto. Os tamanhos vêm do relatório de uso de caixas do Microsoft 365; o tamanho do arquivo morto lido pelo EXO é mostrado à parte.

Toda tabela permite **buscar, filtrar e ordenar**; tabelas grandes mostram 100 linhas por vez.

#### Regras de classificação

| Etiqueta | Regra |
| --- | --- |
| Público / Privado | Site ligado a um grupo do Microsoft 365; usa a visibilidade do grupo. O vínculo é feito pelo **Site ID**, então funciona mesmo com nomes ocultos. |
| Sem grupo | Site sem grupo (ex.: sites de comunicação, sites de sistema). |
| Não classificado | Site de template de grupo cujo vínculo não foi encontrado (ex.: grupo excluído). |
| Sem owner | Sem owner no relatório de uso, ou grupo com zero owners. |
| Migrável / Sistema | Heurística por template e URL: Application Catalog, Search Center, Content Type Hub, My Site Host, Redirect, Tenant Admin, Compliance Policy Center, eDiscovery, Records Center, Home Site, site raiz e URLs padrão de sistema são **Sistema**; o restante é **Migrável**. |

> 💡 O relatório de uso não informa quem criou o site, então "Migrável" é uma aproximação. Passe o mouse na etiqueta para ver o motivo.

#### Nomes ocultos

Por padrão o Microsoft 365 pode ocultar nomes e URLs nos relatórios de uso (aparecem hashes). O script é **somente leitura**: ele detecta isso, informa e gera o relatório com identificadores no lugar dos nomes. Para ver os nomes reais, um administrador pode desmarcar a ocultação em Admin Center → Configurações → Configurações da organização → Relatórios. A classificação público/privado/sem grupo funciona nos dois casos porque usa o **Site ID**.

#### Idioma, logo e rodapé

- **Idioma:** botões EN / PT / ES no canto superior direito; inglês é o padrão e a última escolha fica guardada no navegador.
- **Logo:** canto superior direito. Ordem de busca: `-LogoPath` → branding do Entra ID (banner, depois logo quadrado, depois CDN). É embutido no HTML. O tenant precisa ter logo em *Entra ID → Identidade visual da empresa*.
- **Rodapé:** créditos e link do LinkedIn.

#### Limitações

- Os relatórios de uso do Microsoft 365 têm **24–48 horas de atraso**; a data aparece no cabeçalho.
- A **cota do tenant** não é exposta pelo Graph: use `-QuotaTB` ou instale o módulo SPO; senão aparece *n/d*.
- O Exchange via Graph não separa tipos de caixa nem tamanho do arquivo morto; use a opção EXO para isso (segundo login, mais lento em tenants grandes).
- Com nomes ocultos e EXO, o tipo da caixa pode aparecer *n/d* porque os logins do relatório vêm em hash.

#### Verificar o download (SHA256)

O repositório publica o hash SHA256 do script e do template no arquivo `SHA256SUMS.txt`. Depois de baixar, compare com o hash da sua cópia local para confirmar que é exatamente o script publicado.

| Arquivo | SHA256 esperado (maiúsculas/minúsculas não importam) |
| --- | --- |
| `Get-SharePointReport.ps1` | `1caf66bb8cfd3bd873bf0769a96a418179d1046ff59f731610aef2b46afa802a` |
| `template.html` | `1bd4af5c7f5196fd00ba4ef78db0af1cd7a8d18cd8d464c586dcb5270f4892ab` |

```powershell
# 1) hash do arquivo baixado (compare com o SHA256SUMS.txt)
Get-FileHash .\Get-SharePointReport.ps1 -Algorithm SHA256

# 2) ou compare automaticamente (mostra True quando for idêntico)
$expected = ((Get-Content .\SHA256SUMS.txt | Where-Object { $_ -match 'Get-SharePointReport.ps1' }) -split '\s+')[0]
(Get-FileHash .\Get-SharePointReport.ps1 -Algorithm SHA256).Hash -eq $expected
```

> 💡 Se os valores forem diferentes, **não execute o script**: baixe novamente do repositório oficial. Para mais segurança, compare também com o hash que o autor enviou por outro canal (por exemplo, e-mail). O `SHA256SUMS.txt` é atualizado sempre que o script muda.

#### Segurança

- **Somente leitura por desenho:** todo escopo do Graph é `*.Read` / `*.Read.All`. O script se recusa a entrar com qualquer outro escopo e descarta uma sessão existente que tenha permissões de escrita.
- Permissões delegadas: o script nunca faz mais do que o usuário logado **e** os escopos de leitura concedidos permitem.
- O único `POST` é o endpoint `$batch` do Graph, usado para agrupar consultas de leitura (`GET`). O módulo Exchange Online executa apenas cmdlets `Get-*`.
- Nada é enviado para fora: o relatório é um HTML local e autocontido (sem scripts, fontes ou CDNs externos). Nomes vindos do tenant são escapados antes de serem exibidos.
- O logo só é baixado por HTTPS de hosts de CDN da Microsoft, ou lido do arquivo informado em `-LogoPath`.
- Módulos só são instalados após sua confirmação, a partir da PowerShell Gallery, para o usuário atual.
- O relatório contém dados do tenant: guarde e compartilhe como **confidencial** (atenção: se a pasta estiver sincronizada com OneDrive/SharePoint, o arquivo também é sincronizado).
- Menor privilégio: prefira *Global Reader* + *Reports Reader* a funções de administrador; o script não precisa de direitos de escrita.

#### Solução de problemas

| Problema | Causa / solução |
| --- | --- |
| Nomes aparecem como hash | O tenant oculta nomes nos relatórios. Um administrador pode alterar em Admin Center → Configurações → Configurações da organização → Relatórios (o script nunca altera). |
| Fica parado em "aguardando login" ou o pop-up fecha | Use `-UseDeviceCode` (abrir a URL e digitar o código) e, para outro tenant, `-TenantId`. Se estava logado com outra conta, escolha a opção 0 antes. |
| Cota aparece n/d | Use `-QuotaTB` ou instale `Microsoft.Online.SharePoint.PowerShell`. |
| `NullReferenceException … RuntimeBroker` no login | Conflito de bibliotecas entre Graph e Exchange. O script isola o EXO em processo separado e usa código de dispositivo como plano B. |
| 403 / Forbidden | A conta não tem a função necessária ou os escopos não foram consentidos. |
| "Logo não encontrado" | Sem logo no branding do Entra ID ou sem consentimento; use `-LogoPath`. |
| Pedido de chave de segurança (FIDO2)/MFA | Vem da política de Acesso Condicional/autenticação do tenant, não do script. Responda **N** à pergunta do EXO para evitar o segundo login. |
| Script bloqueado | `Unblock-File` ou execute com `-ExecutionPolicy Bypass`. |

#### Autor

Desenvolvido por **Marcelo Gonçalves** — [LinkedIn](https://br.linkedin.com/in/marcelocloud)

---

## Español

### Informe de Uso de Microsoft 365

Script de PowerShell + Microsoft Graph que genera un único informe HTML, autocontenido, sobre **SharePoint**, **OneDrive** y **Exchange Online**: almacenamiento, archivos, sitios, acceso, propietarios y más.

#### Qué hace

- **Menú** interactivo: SharePoint, OneDrive, Exchange o combinaciones.
- **Inicio de sesión de Microsoft** interactivo (ventana emergente) y **barra de progreso** durante la recopilación.
- Muestra los **roles y permisos** necesarios *antes* de pedir el inicio de sesión. Todos son de **solo lectura**.
- Verifica los módulos de Microsoft Graph (y Exchange Online) y **pregunta antes de instalar**.
- Genera **un archivo HTML** con KPI, rankings Top 10, gráficos y tablas con búsqueda, **selector de idioma (EN / PT / ES)**, **logo** de la empresa y pie de página.
- Guarda el archivo con la **fecha al final del nombre**.
- Tras cada ejecución el **menú vuelve**; la opción **0 – Salir** cierra la sesión de Graph y EXO y termina el script.

![Vista previa del informe (datos de ejemplo)](docs/images/report-preview-es.svg)

#### Requisitos

- Windows PowerShell 5.1 o PowerShell 7+, con acceso a internet.
- Cuenta con uno de estos roles: *SharePoint Administrator*, *Exchange Administrator*, *Global Reader*, *Reports Reader* o *Global Administrator*.
- Todos los permisos son de **solo lectura**: el script nunca cambia nada en el tenant.
- Módulos (el script ofrece instalarlos): `Microsoft.Graph.Authentication` (obligatorio), `ExchangeOnlineManagement` (detalles de Exchange) y `Microsoft.Online.SharePoint.PowerShell` (cuota del tenant).

Permisos delegados de Microsoft Graph solicitados al iniciar sesión (el script los lista antes de la ventana):

| Ámbito | Para qué | Cuándo |
| --- | --- | --- |
| `Reports.Read.All` | Informes de uso (SharePoint, OneDrive, Exchange) | Siempre |
| `Organization.Read.All` | Nombre del tenant | Siempre |
| `ReportSettings.Read.All` | Detectar si los nombres están ocultos en los informes | Siempre |
| `Sites.Read.All` · `Group.Read.All` | Vincular sitios a grupos de Microsoft 365 (público/privado) y leer propietarios | SharePoint |
| `OrganizationalBranding.Read.All` | Logo de la empresa en Entra ID | Salvo con `-LogoPath` |

> 💡 La primera vez, un administrador puede necesitar conceder el consentimiento a estos ámbitos.

#### Archivos

| Archivo | Función |
| --- | --- |
| `Get-SharePointReport.ps1` | El script (menú, inicio de sesión, recopilación, generación del HTML). |
| `template.html` | Diseño del informe. **Debe estar en la misma carpeta que el script.** |
| `docs/images/` | Imágenes usadas en esta documentación. |
| `Relatorio-<ámbito>_<yyyy-MM-dd_HH-mm>.html` | Informe generado (salida). |

#### Cómo usarlo

1. Coloque `Get-SharePointReport.ps1` y `template.html` en la misma carpeta.
2. Abra PowerShell en esa carpeta y ejecute el script.
3. Elija el informe (1 a 5), responda las preguntas y pulse ENTER para abrir el inicio de sesión de Microsoft.
4. Siga la barra de progreso; el HTML se abre solo en el navegador.

```powershell
.\Get-SharePointReport.ps1

# ejemplos
.\Get-SharePointReport.ps1 -Period D90 -QuotaTB 5.5
.\Get-SharePointReport.ps1 -LogoPath "C:\logos\empresa.png"
.\Get-SharePointReport.ps1 -UseDeviceCode -TenantId "contoso.onmicrosoft.com"
```

> 💡 Si PowerShell bloquea el script: `Unblock-File .\Get-SharePointReport.ps1` o `powershell -ExecutionPolicy Bypass -File .\Get-SharePointReport.ps1`.

![Menú, pantalla de permisos y barra de progreso (el texto de la consola está en portugués)](docs/images/terminal-menu.svg)

**Opciones del menú**

| Opción | Informe |
| --- | --- |
| 1 | SharePoint |
| 2 | OneDrive |
| 3 | Exchange |
| 4 | SharePoint + OneDrive |
| 5 | SharePoint + OneDrive + Exchange |
| 0 | Salir (desconecta de Graph y EXO y termina el script) |

**Parámetros** (todos opcionales)

| Parámetro | Descripción |
| --- | --- |
| `-OutputFolder` | Carpeta donde se guarda el HTML (predeterminado: carpeta del script). |
| `-Period` | Período de los informes de uso: `D7`, `D30` (predeterminado), `D90`, `D180`. |
| `-QuotaTB` | Cuota total de SharePoint en TB (si no, aparece n/d salvo que esté instalado el módulo SPO). |
| `-SkipSPOQuota` | No intenta leer la cuota con el módulo SharePoint Online. |
| `-IncluirExchangeDetalhado` | Usa el módulo Exchange Online (tipo de buzón, tamaño del archivo, litigation hold) sin preguntar. |
| `-TenantId` | Tenant al que iniciar sesión (útil con una cuenta de cliente), p. ej. `contoso.onmicrosoft.com`. |
| `-UseDeviceCode` | Fuerza el inicio de sesión por código de dispositivo (abrir la URL y escribir el código). |
| `-LogoPath` | Archivo de logo local (PNG/JPG/GIF/SVG hasta 1 MB). Si se omite, el logo viene del branding de Entra ID. |

#### Cómo funciona

![Flujo de ejecución](docs/images/flow-es.svg)

| Paso | Qué ocurre |
| --- | --- |
| 1 · Menú | Usted elige el informe. El script recopila solo lo elegido, así que permisos y progreso se adaptan. |
| 2 · Módulos | Verifica `Microsoft.Graph.Authentication`; si falta, **pregunta** antes de instalar (rechazar detiene el script). Si elige Exchange, pregunta si desea incluir detalles de Exchange Online (EXO) y verifica ese módulo también. |
| 3 · Permisos | Lista los roles y ámbitos de Graph necesarios. No se abre nada hasta pulsar ENTER. |
| 4 · Inicio de sesión | Abre la ventana de Microsoft (`Connect-MgGraph`). Si falla, prueba con el navegador y luego con **código de dispositivo** (la barra de progreso se oculta durante el inicio de sesión para que se vea el código). `-UseDeviceCode` fuerza el código y `-TenantId` elige el tenant. |
| 5 · Nombres ocultos | Lee `/admin/reportSettings` (**solo lectura**). Si los nombres están ocultos, el script solo **informa** e indica dónde un administrador puede cambiarlo; nunca cambia la configuración del tenant. |
| 6 · Recopilación | Descarga los informes de uso de Graph y, en SharePoint, lista los grupos de Microsoft 365 y vincula cada sitio a su grupo por **Site ID** mediante llamadas `$batch` (leyendo también los propietarios). Con EXO, los detalles de los buzones se leen en un **proceso de PowerShell aparte** (inicio de sesión propio) para evitar conflictos de bibliotecas con Graph. |
| 7 · HTML | Lee `template.html`, inyecta los datos en JSON e incrusta el logo (de `-LogoPath` o del branding de Entra ID). |
| 8 · Salida | Guarda `Relatorio-<ámbito>_<fecha>.html`, lo abre y vuelve al menú. |
| 9 · Salir (opción 0) | Cierra la sesión de Microsoft Graph, Exchange Online y SharePoint Online y termina el script. |

#### Sesión y salida

- Tras generar un informe el menú **vuelve**, así que puede ejecutar otra opción sin reiniciar el script.
- El inicio de sesión de Microsoft Graph se **reutiliza**: solo hay un nuevo inicio de sesión si la siguiente opción necesita ámbitos aún no concedidos.
- La opción **0 – Salir** **cierra la sesión de Microsoft Graph, Exchange Online y SharePoint Online** y termina el script. Ctrl+C dispara la misma limpieza.

> 💡 Exchange Online se ejecuta en un proceso aparte y se desconecta solo al final de cada recopilación; al salir el script también cierra cualquier sesión residual de EXO/SPO.

#### Fuentes de datos

![Fuentes de datos y procesamiento](docs/images/architecture-es.svg)

| Informe | Fuente (Microsoft Graph / EXO) |
| --- | --- |
| SharePoint | `reports/getSharePointSiteUsageDetail`, `groups` (Unified), `$batch` → `groups/{id}/sites/root` y `groups/{id}/owners` |
| OneDrive | `reports/getOneDriveUsageAccountDetail` |
| Exchange | `reports/getMailboxUsageDetail`; EXO opcional: `Get-EXOMailbox`, `Get-EXOMailboxStatistics -Archive` |
| Común | `/organization`, `/organization/{id}/branding`, `/admin/reportSettings` |

#### Qué muestra el informe

**SharePoint** – cuota del tenant (si se conoce), espacio usado, sitios activos, archivos, sitios migrables, cantidades de públicos / privados / sin grupo, sitios sin propietario, Top 10 por tamaño y por archivos, gráficos de acceso y tipo, y una tabla con nombre, URL, tipo, acceso, etiqueta de migración, propietario, archivos, tamaño y última actividad.

**OneDrive** – total asignado, usado, cuentas, archivos, cuentas por encima del 75 % de uso, Top 10 por tamaño y por archivos, gráficos de uso y tabla por cuenta.

**Exchange** – buzones, espacio, elementos, buzones por encima del 75 % de la cuota, con archivo, inactivos desde hace más de 90 días, Top 10 por tamaño y elementos, gráfico por franja de cuota y tabla por buzón. Con la opción EXO el informe también separa el tenant por **tipo de buzón**: tarjetas con la cantidad de buzones y el **espacio total de UserMailbox y SharedMailbox** (y de otros tipos, como RoomMailbox, si existen), cada una con su participación en el espacio total y el tamaño medio por buzón, un gráfico **"Espacio por tipo de buzón"** y un gráfico **"Buzones por tipo"**. EXO también aporta litigation hold y el tamaño del archivo. Los tamaños provienen del informe de uso de buzones de Microsoft 365; el tamaño del archivo leído por EXO se muestra aparte.

Cada tabla permite **buscar, filtrar y ordenar**; las tablas grandes muestran 100 filas cada vez.

#### Reglas de clasificación

| Etiqueta | Regla |
| --- | --- |
| Público / Privado | Sitio conectado a un grupo de Microsoft 365; usa la visibilidad del grupo. El vínculo se hace por **Site ID**, así que funciona incluso con nombres ocultos. |
| Sin grupo | Sitio sin grupo (p. ej., sitios de comunicación, sitios de sistema). |
| Sin clasificar | Sitio con plantilla de grupo cuyo vínculo no se encontró (p. ej., grupo eliminado). |
| Sin propietario | Sin propietario en el informe de uso, o grupo con cero propietarios. |
| Migrable / Sistema | Heurística por plantilla y URL: Application Catalog, Search Center, Content Type Hub, My Site Host, Redirect, Tenant Admin, Compliance Policy Center, eDiscovery, Records Center, Home Site, sitio raíz y URL estándar de sistema son **Sistema**; el resto es **Migrable**. |

> 💡 El informe de uso no indica quién creó el sitio, así que "Migrable" es una aproximación. Pase el ratón sobre la etiqueta para ver el motivo.

#### Nombres ocultos

De forma predeterminada Microsoft 365 puede ocultar nombres y URL en los informes de uso (aparecen hashes). El script es de **solo lectura**: lo detecta, lo informa y genera el informe con identificadores en lugar de nombres. Para ver los nombres reales, un administrador puede desmarcar la ocultación en Admin Center → Configuración → Configuración de la organización → Informes. La clasificación público/privado/sin grupo funciona en ambos casos porque usa el **Site ID**.

#### Idioma, logo y pie de página

- **Idioma:** botones EN / PT / ES en la esquina superior derecha; el inglés es el predeterminado y el navegador recuerda la última elección.
- **Logo:** esquina superior derecha. Orden de búsqueda: `-LogoPath` → branding de Entra ID (banner, luego logo cuadrado, luego CDN). Se incrusta en el HTML. El tenant necesita un logo en *Entra ID → Marca de la empresa*.
- **Pie de página:** créditos y enlace de LinkedIn.

#### Limitaciones

- Los informes de uso de Microsoft 365 llevan **24–48 horas de retraso**; la fecha aparece en la cabecera.
- La **cuota del tenant** no la expone Graph: use `-QuotaTB` o instale el módulo SPO; si no, aparece *n/d*.
- Exchange vía Graph no separa tipos de buzón ni tamaño del archivo; use la opción EXO para eso (segundo inicio de sesión, más lento en tenants grandes).
- Con nombres ocultos y EXO, el tipo de buzón puede aparecer *n/d* porque los inicios de sesión del informe vienen en hash.

#### Verificar la descarga (SHA256)

El repositorio publica el hash SHA256 del script y de la plantilla en `SHA256SUMS.txt`. Tras descargar, compárelo con el hash de su copia local para confirmar que es exactamente el script publicado.

| Archivo | SHA256 esperado (mayúsculas/minúsculas no importan) |
| --- | --- |
| `Get-SharePointReport.ps1` | `1caf66bb8cfd3bd873bf0769a96a418179d1046ff59f731610aef2b46afa802a` |
| `template.html` | `1bd4af5c7f5196fd00ba4ef78db0af1cd7a8d18cd8d464c586dcb5270f4892ab` |

```powershell
# 1) hash del archivo descargado (compárelo con SHA256SUMS.txt)
Get-FileHash .\Get-SharePointReport.ps1 -Algorithm SHA256

# 2) o compare automáticamente (muestra True si es idéntico)
$expected = ((Get-Content .\SHA256SUMS.txt | Where-Object { $_ -match 'Get-SharePointReport.ps1' }) -split '\s+')[0]
(Get-FileHash .\Get-SharePointReport.ps1 -Algorithm SHA256).Hash -eq $expected
```

> 💡 Si los valores son distintos, **no ejecute el script**: descárguelo de nuevo desde el repositorio oficial. Para mayor seguridad, compare también con el hash que el autor le envió por otro canal (p. ej., correo). `SHA256SUMS.txt` se actualiza cada vez que cambia el script.

#### Seguridad

- **Solo lectura por diseño:** todo ámbito de Graph es `*.Read` / `*.Read.All`. El script se niega a iniciar sesión con cualquier otro ámbito y descarta una sesión existente que tenga permisos de escritura.
- Permisos delegados: el script nunca puede hacer más de lo que permiten el usuario conectado **y** los ámbitos de lectura concedidos.
- El único `POST` es el endpoint `$batch` de Graph, usado para agrupar consultas de lectura (`GET`). El módulo Exchange Online ejecuta solo cmdlets `Get-*`.
- No se envía nada al exterior: el informe es un HTML local y autocontenido (sin scripts, fuentes ni CDN externos). Los nombres del tenant se escapan antes de mostrarse.
- El logo solo se descarga por HTTPS desde hosts de CDN de Microsoft, o se lee del archivo indicado en `-LogoPath`.
- Los módulos solo se instalan tras su confirmación, desde PowerShell Gallery, para el usuario actual.
- El informe contiene datos del tenant: guárdelo y compártalo como **confidencial** (atención: si la carpeta está sincronizada con OneDrive/SharePoint, el archivo también se sincroniza).
- Mínimo privilegio: prefiera *Global Reader* + *Reports Reader* a roles de administrador; el script no necesita derechos de escritura.

#### Solución de problemas

| Problema | Causa / solución |
| --- | --- |
| Los nombres aparecen como hash | El tenant oculta los nombres en los informes. Un administrador puede cambiarlo en Admin Center → Configuración → Configuración de la organización → Informes (el script nunca lo cambia). |
| Se queda en "esperando inicio de sesión" o la ventana se cierra | Use `-UseDeviceCode` (abrir la URL y escribir el código) y, para otro tenant, `-TenantId`. Si estaba conectado con otra cuenta, elija primero la opción 0. |
| La cuota aparece n/d | Use `-QuotaTB` o instale `Microsoft.Online.SharePoint.PowerShell`. |
| `NullReferenceException … RuntimeBroker` al iniciar sesión | Conflicto de bibliotecas entre Graph y Exchange. El script aísla EXO en un proceso aparte y usa código de dispositivo como respaldo. |
| 403 / Forbidden | La cuenta no tiene el rol necesario o no se consintieron los ámbitos. |
| "Logo no encontrado" | Sin logo en el branding de Entra ID o sin consentimiento; use `-LogoPath`. |
| Solicitud de llave de seguridad (FIDO2)/MFA | Viene de la política de Acceso Condicional/autenticación del tenant, no del script. Responda **N** a la pregunta de EXO para evitar el segundo inicio de sesión. |
| Script bloqueado | `Unblock-File` o ejecute con `-ExecutionPolicy Bypass`. |

#### Autor

Desarrollado por **Marcelo Gonçalves** — [LinkedIn](https://br.linkedin.com/in/marcelocloud)

---
