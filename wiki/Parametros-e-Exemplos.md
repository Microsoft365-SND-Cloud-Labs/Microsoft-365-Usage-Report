# Parâmetros e exemplos

← [Início](Home) · [Passo a passo](Passo-a-Passo-de-Execucao) · Próximo: [Entendendo o relatório](Entendendo-o-Relatorio) →

Todos os parâmetros são **opcionais**. Sem eles, o script funciona no modo interativo padrão.

| Parâmetro | Descrição | Padrão |
| --- | --- | --- |
| `-OutputFolder` | Pasta onde o HTML é salvo. | Pasta do script |
| `-Period` | Período dos relatórios de uso: `D7`, `D30`, `D90`, `D180`. | `D30` |
| `-QuotaTB` | Cota total do SharePoint em TB (aparece como *n/a* se não informada e sem o módulo SPO). | não informada |
| `-SkipSPOQuota` | Não tenta ler a cota via módulo SharePoint Online. | desligado |
| `-IncluirExchangeDetalhado` | Usa o módulo EXO (tipo de caixa, arquivo morto, litigation hold) **sem perguntar**. | pergunta |
| `-TenantId` | Tenant do login, por exemplo `contoso.onmicrosoft.com`. Útil com conta de cliente. | tenant da conta |
| `-UseDeviceCode` | Força o login por código de dispositivo. | desligado |
| `-LogoPath` | Logo local (PNG/JPG/GIF/SVG até 1 MB). Sem ele, usa o branding do Entra ID. | branding |

## Receitas prontas

**Relatório padrão (30 dias), modo interativo**

```powershell
.\Get-SharePointReport.ps1
```

**Período de 90 dias e cota de 5,5 TB**

```powershell
.\Get-SharePointReport.ps1 -Period D90 -QuotaTB 5.5
```

**Com o logo da sua empresa**

```powershell
.\Get-SharePointReport.ps1 -LogoPath "C:\logos\empresa.png"
```

**Salvando em outra pasta**

```powershell
.\Get-SharePointReport.ps1 -OutputFolder "C:\Relatorios"
```

**Login de outro tenant com código de dispositivo**

```powershell
.\Get-SharePointReport.ps1 -UseDeviceCode -TenantId "contoso.onmicrosoft.com"
```

**Exchange com detalhes do EXO, sem perguntar**

```powershell
.\Get-SharePointReport.ps1 -IncluirExchangeDetalhado
```

**Sem tentar ler a cota**

```powershell
.\Get-SharePointReport.ps1 -SkipSPOQuota -QuotaTB 10
```

## Qual período escolher?

| Período | Indicado para |
| --- | --- |
| `D7` | Ver atividade muito recente. |
| `D30` | **Padrão.** Boa referência de atividade mensal. |
| `D90` | Identificar itens inativos ou abandonados com mais segurança. |
| `D180` | Levantamento amplo antes de uma migração. |

> 💡 O período afeta quais itens aparecem como **ativos/inativos**. O armazenamento total reflete o estado mais recente.

## Sobre a cota do SharePoint

O Microsoft Graph **não informa** a cota total do tenant. Há três formas de preencher:

1. Informar `-QuotaTB` (a mais simples; o valor está no Centro de administração do SharePoint).
2. Instalar o módulo `Microsoft.Online.SharePoint.PowerShell` e deixar o script lê-la.
3. Não fazer nada: o campo aparece como **n/a**.
