# Pré-requisitos e permissões

← [Início](Home) · [Visão geral](Visao-Geral) · Próximo: [Baixando e verificando](Baixando-e-Verificando) →

## Checklist rápido

- [ ] Windows com **PowerShell 5.1** (já vem no Windows 10/11) ou **PowerShell 7+**.
- [ ] Acesso à **internet**.
- [ ] Uma conta do Microsoft 365 com **uma** das funções abaixo.
- [ ] Permissão para instalar módulos no **usuário atual** (não precisa ser administrador do Windows).
- [ ] (Primeira vez) um administrador disponível para **consentir** as permissões.

### Como saber qual versão do PowerShell eu tenho?

```powershell
$PSVersionTable.PSVersion
```

Se o `Major` for **5** ou maior, está tudo certo.

## Quem pode executar

![Funções aceitas](images/05-funcoes-necessarias.svg)

| Função no Entra ID | Para quê |
| --- | --- |
| **Global Reader** | Leitura em todo o tenant (recomendada). |
| **Reports Reader** | Leitura dos relatórios de uso (recomendada). |
| **SharePoint Administrator** | SharePoint e OneDrive. |
| **Exchange Administrator** | Exchange (e detalhes via EXO). |
| **Global Administrator** | Funciona, mas é excessivo: prefira as de leitura. |

> 💡 **Boa prática:** use *Global Reader* + *Reports Reader*. O script não precisa de direito de escrita.

## Permissões solicitadas no login

O script as lista na tela **antes** de abrir o pop-up. Todas são **delegadas** e **somente leitura**:

| Escopo | Para quê | Quando |
| --- | --- | --- |
| `Reports.Read.All` | Relatórios de uso (SharePoint, OneDrive, Exchange) | Sempre |
| `Organization.Read.All` | Nome do tenant | Sempre |
| `ReportSettings.Read.All` | Detectar se os nomes estão ocultos nos relatórios | Sempre |
| `Sites.Read.All` · `Group.Read.All` | Ligar sites aos grupos (público/privado) e ler owners | SharePoint |
| `OrganizationalBranding.Read.All` | Logo da empresa no Entra ID | Exceto com `-LogoPath` |

*Delegada* significa que o script **nunca consegue mais do que a pessoa logada**, e ainda limitado aos escopos de leitura acima.

### Consentimento do administrador

Na primeira execução pode aparecer **“Aprovação necessária”**. Isso é normal: um administrador do tenant precisa aceitar as permissões uma vez (ou aprovar pelo fluxo de solicitação). Depois disso, qualquer usuário com função adequada entra sem problemas.

## Módulos do PowerShell

| Módulo | Obrigatório? | Para quê |
| --- | --- | --- |
| `Microsoft.Graph.Authentication` | **Sim** | Login e chamadas ao Microsoft Graph |
| `ExchangeOnlineManagement` | Não | Tipo de caixa, tamanho do arquivo morto, litigation hold |
| `Microsoft.Online.SharePoint.PowerShell` | Não | Cota total do tenant SharePoint |

O script **pergunta antes de instalar** (`[S/N]`) e instala no escopo do **usuário atual**, direto da PowerShell Gallery. Se você recusar o módulo obrigatório, o script não consegue gerar o relatório e volta ao menu.

Para instalar manualmente:

```powershell
Install-Module Microsoft.Graph.Authentication -Scope CurrentUser
```
