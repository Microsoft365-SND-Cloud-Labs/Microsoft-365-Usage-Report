# Solução de problemas

← [Início](Home) · [Entendendo o relatório](Entendendo-o-Relatorio) · Próximo: [Segurança e privacidade](Seguranca-e-Privacidade) →

Procure o sintoma na tabela. Cada item tem a causa provável e a solução.

| Sintoma | Causa provável | Solução |
| --- | --- | --- |
| `…não pode ser carregado porque a execução de scripts foi desabilitada` | Política de execução do PowerShell | `powershell -ExecutionPolicy Bypass -File .\Get-SharePointReport.ps1` |
| Aviso de segurança ao executar / arquivo bloqueado | Arquivo marcado como baixado da internet | `Unblock-File .\Get-SharePointReport.ps1` |
| `O termo '.\Get-SharePointReport.ps1' não é reconhecido` | PowerShell aberto em outra pasta | Abra o PowerShell **dentro** da pasta do script (digite `powershell` na barra de endereço) |
| Erro dizendo que não encontra o `template.html` | Template em outra pasta | Deixe `template.html` **ao lado** do script |
| “Sem o módulo Microsoft Graph não é possível gerar o relatório.” | Você respondeu **N** à instalação | Execute de novo e responda **S**, ou `Install-Module Microsoft.Graph.Authentication -Scope CurrentUser` |
| Falha ao instalar módulo (PSGallery não confiável / provedor NuGet) | Primeira instalação na máquina | Aceite os prompts do PowerShell (`S`/`Y`) e tente de novo |
| O pop-up de login não aparece | Janela atrás de outras / bloqueio do WAM | Aguarde: o script tenta o navegador e depois o código. Ou use `-UseDeviceCode` |
| “Aprovação necessária” / *need admin approval* | Escopos sem consentimento | Peça a um administrador para consentir (ou aprovar a solicitação) |
| Entrou com a conta errada | Sessão anterior reaproveitada | Escolha **0 – Sair** (desconecta) e execute de novo, ou use `-TenantId` |
| Erro de permissão (403) ao coletar | Conta sem função adequada | Use *Global Reader* + *Reports Reader* (ou SharePoint/Exchange Administrator) |
| Mensagem de que a sessão do Graph tem permissões de escrita | Sessão antiga com escopos amplos | Normal: o script se desconecta e entra de novo **somente leitura** |
| Nomes e URLs aparecem como códigos estranhos | Ocultação de nomes ativa no tenant | Veja [Nomes ocultos](Entendendo-o-Relatorio#nomes-ocultos); a classificação continua válida |
| Cota do SharePoint aparece como *n/a* | O Graph não expõe a cota | Use `-QuotaTB 5.5` (ou instale o módulo SPO) |
| Tipo de caixa aparece como *n/a* no Exchange | Sem EXO, ou nomes ocultos com EXO | Responda **S** ao EXO e, se possível, desative a ocultação de nomes |
| “Logo não encontrado” | Tenant sem logo no Entra ID | Use `-LogoPath "C:\logos\empresa.png"` (até 1 MB) ou configure o *Company branding* |
| Relatório mostra dados de ontem | Atraso normal da Microsoft | Relatórios de uso têm 24–48 h de atraso |
| A coleta demora muito | Tenant grande, principalmente com EXO | Aguarde; responda **N** ao EXO se não precisar dos detalhes |
| Duas janelas de login | Opção EXO usa processo separado | Esperado: faça os dois logins |

## Como coletar informações para pedir ajuda

1. Anote a **mensagem de erro** completa (copie do PowerShell).
2. Informe a **versão do PowerShell**: `$PSVersionTable.PSVersion`.
3. Informe a **opção do menu** escolhida e os **parâmetros** usados.
4. Confirme o hash do script (veja [Baixando e verificando](Baixando-e-Verificando)).

> ⚠️ **Nunca** envie prints ou arquivos `Relatorio-*.html` por canais públicos: eles contêm dados do seu ambiente.

## Recomeçar do zero

```powershell
# Sai da sessão: use a opção 0 do menu. Se travou, feche o PowerShell e abra de novo:
Disconnect-MgGraph
.\Get-SharePointReport.ps1
```
