# Passo a passo de execução

← [Início](Home) · [Baixando e verificando](Baixando-e-Verificando) · Próximo: [Parâmetros e exemplos](Parametros-e-Exemplos) →

![Roteiro em 7 passos](images/10-roteiro-7-passos.svg)

## 1. Prepare a pasta

Baixe e extraia o repositório, deixando `Get-SharePointReport.ps1` e `template.html` **na mesma pasta**. Detalhes em [Baixando e verificando](Baixando-e-Verificando).

## 2. Abrir o PowerShell na pasta

**Jeito mais fácil:** no Explorador de Arquivos, dentro da pasta, clique na barra de endereço, digite `powershell` e pressione **ENTER**.

![Abrindo o PowerShell na pasta](images/04-abrir-powershell.svg)

Se o Windows bloquear o script, execute antes (uma vez):

```powershell
Unblock-File .\Get-SharePointReport.ps1
```

## 3. Executar o script

```powershell
.\Get-SharePointReport.ps1
```

> 💡 O `.\` na frente é obrigatório: significa “o arquivo desta pasta”.

## 4. Escolher o relatório

O script mostra o menu. Digite o número e pressione **ENTER**.

![Menu, tela de permissões e barra de progresso](images/terminal-menu.svg)

| Opção | Relatório | Use quando... |
| --- | --- | --- |
| **1** | SharePoint | Só interessa o SharePoint. |
| **2** | OneDrive | Só interessa o OneDrive. |
| **3** | Exchange | Só interessa o e-mail. |
| **4** | SharePoint + OneDrive | Migração de arquivos. |
| **5** | SharePoint + OneDrive + Exchange | **Visão completa do ambiente** (recomendado para propostas). |
| **0** | Sair | Desconecta do Graph e do EXO e encerra. |

### Pergunta extra no Exchange (opções 3 e 5)

> *Deseja incluir os detalhes via Exchange Online (EXO)? [S/N]*

| Resposta | Resultado |
| --- | --- |
| **N** | Exchange lido só pelo Graph: uso, itens e cotas. Mais rápido, **um** login. |
| **S** | Separa **UserMailbox** e **SharedMailbox** (quantidade e espaço de cada tipo, com gráficos), e inclui o tamanho do **arquivo morto** e *litigation hold*. Exige um **segundo login** e é mais lento em tenants grandes. |

### Instalação de módulos

Se faltar algum módulo, o script avisa e pergunta `[S/N]` antes de instalar. Responda **S**.

## 5. Conferir permissões e fazer login

Antes de abrir qualquer janela, o script mostra as **funções** e os **escopos** necessários (veja [Pré-requisitos](Pre-requisitos-e-Permissoes)). Leia e pressione **ENTER** para continuar.

![Login da Microsoft e consentimento](images/06-login-microsoft.svg)

1. No pop-up, entre com uma conta que tenha uma das funções exigidas.
2. Na primeira vez, **aceite** as permissões (ou peça a um administrador).
3. Volte ao PowerShell: aparece **Login concluído.**

### O pop-up não abriu?

O script tenta sozinho o navegador e depois o **código de dispositivo**. Você também pode forçar:

```powershell
.\Get-SharePointReport.ps1 -UseDeviceCode
```

![Login por código de dispositivo](images/07-codigo-dispositivo.svg)

1. Abra <https://microsoft.com/devicelogin>.
2. Digite o código mostrado no PowerShell.
3. Entre com a conta e volte ao terminal.

### Conta de outro tenant (cliente)?

```powershell
.\Get-SharePointReport.ps1 -TenantId "contoso.onmicrosoft.com"
```

## 6. Acompanhar a coleta

Uma **barra de progresso** mostra a etapa atual (por exemplo, `[4/10] Baixando uso dos sites SharePoint`). O tempo varia com o tamanho do ambiente: de alguns segundos a alguns minutos.

Durante a coleta o script também informa se os **nomes estão ocultos** nos relatórios (veja [Nomes ocultos](Entendendo-o-Relatorio#nomes-ocultos)). Ele só **avisa**; nunca altera a configuração.

> ⚠️ Com a opção EXO, uma segunda janela de login do Exchange Online abre em **processo separado**. É normal.

## 7. Abrir e guardar o relatório

![Relatório gerado](images/08-relatorio-gerado.svg)

- O arquivo `Relatorio-<escopo>_<yyyy-MM-dd_HH-mm>.html` é salvo na **pasta do script** (ou em `-OutputFolder`).
- Ele **abre sozinho** no navegador.
- O menu **volta**: você pode gerar outro relatório sem reiniciar. O login é **reaproveitado**.
- Para terminar, escolha **0 – Sair**. Isso desconecta Graph, Exchange Online e SharePoint Online.

> 🔒 O relatório contém **dados do seu ambiente**. Trate como **confidencial** e envie somente por canal seguro. Se a pasta for sincronizada com o OneDrive/SharePoint, o arquivo também será.

## Resumo dos comandos

```powershell
# abrir PowerShell na pasta, depois:
Unblock-File .\Get-SharePointReport.ps1     # só se o Windows bloquear
.\Get-SharePointReport.ps1                  # menu interativo
```

Algo deu errado? Veja [Solução de problemas](Solucao-de-Problemas).
