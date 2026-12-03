# Visão geral

← [Início](Home)

## O que o script faz

- Mostra um **menu** (SharePoint, OneDrive, Exchange ou combinações).
- Verifica os módulos do PowerShell necessários e **pergunta antes de instalar** qualquer coisa.
- Mostra as **funções e permissões** exigidas **antes** de pedir o login.
- Abre o **login da Microsoft** (pop-up) e exibe uma **barra de progresso**.
- Gera **um arquivo HTML** autocontido, com data e hora no nome.
- Ao terminar, **volta ao menu**; a opção **0** desconecta tudo e encerra.

## O que o script não faz

| Não faz | Detalhe |
| --- | --- |
| Alterar dados | Todas as permissões são `*.Read`/`*.Read.All`. Ele recusa qualquer escopo diferente. |
| Enviar dados para a internet | O relatório é um HTML local, sem scripts, fontes ou CDNs externos. |
| Ler o **conteúdo** de arquivos ou e-mails | Só lê relatórios de uso e metadados (tamanhos, contagens, datas, owners). |
| Mostrar a cota total do SharePoint sozinho | O Graph não expõe esse número: use `-QuotaTB` ou o módulo SPO. |

## Como o fluxo funciona

![Fluxo de execução](images/flow-pt.svg)

| Etapa | O que acontece |
| --- | --- |
| 1 · Menu | Você escolhe o relatório. Só é coletado o que você escolheu. |
| 2 · Módulos | Confere `Microsoft.Graph.Authentication`. Se faltar, **pergunta** antes de instalar. No Exchange, pergunta se quer incluir detalhes via módulo EXO. |
| 3 · Permissões | Lista as funções e os escopos necessários. Nada abre até você pressionar ENTER. |
| 4 · Login | Abre o pop-up da Microsoft. Se falhar, tenta o navegador e depois o **código de dispositivo**. |
| 5 · Nomes ocultos | Lê (somente leitura) se o tenant oculta nomes nos relatórios e **apenas informa** você. |
| 6 · Coleta | Baixa os relatórios de uso do Graph e liga cada site ao seu grupo do Microsoft 365. |
| 7 · HTML | Lê `template.html`, injeta os dados e incorpora o logo. |
| 8 · Saída | Salva `Relatorio-<escopo>_<data>.html`, abre o arquivo e volta ao menu. |

## De onde vêm os dados

![Fontes de dados e processamento](images/architecture-pt.svg)

| Relatório | Fonte (Microsoft Graph / EXO) |
| --- | --- |
| SharePoint | `reports/getSharePointSiteUsageDetail`, grupos Microsoft 365, `$batch` para sites e owners |
| OneDrive | `reports/getOneDriveUsageAccountDetail` |
| Exchange | `reports/getMailboxUsageDetail`; opcional: `Get-EXOMailbox` e `Get-EXOMailboxStatistics -Archive` |
| Comum | `/organization`, `/organization/{id}/branding`, `/admin/reportSettings` |

## Arquivos do repositório

| Arquivo | Função |
| --- | --- |
| `Get-SharePointReport.ps1` | O script (menu, login, coleta, geração do HTML). |
| `template.html` | Layout do relatório. **Precisa ficar na mesma pasta do script.** |
| `SHA256SUMS.txt` | Hashes para conferir a integridade do download. |
| `README.md` / `README.html` | Documentação resumida (PT, EN, ES). |
| `Relatorio-<escopo>_<yyyy-MM-dd_HH-mm>.html` | Relatório gerado (saída, **não** vai para o Git). |

Próximo: [Pré-requisitos e permissões](Pre-requisitos-e-Permissoes) →
