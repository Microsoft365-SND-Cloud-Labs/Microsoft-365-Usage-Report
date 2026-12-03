# Baixando e verificando o script

← [Início](Home) · [Pré-requisitos](Pre-requisitos-e-Permissoes) · Próximo: [Passo a passo de execução](Passo-a-Passo-de-Execucao) →

## 1. Baixar o repositório

1. Abra o repositório no GitHub: <https://github.com/Microsoft365-SND-Cloud-Labs/Microsoft-365-Usage-Report>
2. Clique no botão verde **Code**.
3. Clique em **Download ZIP**.
4. Clique com o botão direito no ZIP e escolha **Extrair tudo**.

![Como baixar o ZIP](images/01-baixar-zip.svg)

> 💡 Quem usa Git pode preferir: `git clone https://github.com/Microsoft365-SND-Cloud-Labs/Microsoft-365-Usage-Report.git`

## 2. Conferir a pasta

Dentro da pasta extraída você precisa ter **pelo menos** estes dois arquivos **juntos**:

![Arquivos na mesma pasta](images/02-pasta-arquivos.svg)

| Arquivo | Obrigatório |
| --- | --- |
| `Get-SharePointReport.ps1` | ✅ |
| `template.html` | ✅ |
| `SHA256SUMS.txt` | Recomendado (para conferência) |

## 3. Verificar a integridade (recomendado)

O repositório publica o **SHA256** do script e do template em `SHA256SUMS.txt`. Conferir o hash garante que o arquivo é **exatamente** o publicado e não foi alterado.

1. Abra o PowerShell na pasta (veja [como abrir](Passo-a-Passo-de-Execucao#2-abrir-o-powershell-na-pasta)).
2. Execute:

```powershell
Get-FileHash .\Get-SharePointReport.ps1 -Algorithm SHA256
```

![Verificando o hash](images/03-verificar-hash.svg)

3. Compare o resultado com o valor abaixo (maiúsculas/minúsculas não importam):

| Arquivo | SHA256 esperado |
| --- | --- |
| `Get-SharePointReport.ps1` | `1caf66bb8cfd3bd873bf0769a96a418179d1046ff59f731610aef2b46afa802a` |
| `template.html` | `9b410af20b3edaadf6d0251ac97b2e5b77f7630ba490ff769f9c0350faf67e40` |

### Comparação automática

Imprime `True` quando o hash é idêntico:

```powershell
$expected = ((Get-Content .\SHA256SUMS.txt | Where-Object { $_ -match 'Get-SharePointReport.ps1' }) -split '\s+')[0]
(Get-FileHash .\Get-SharePointReport.ps1 -Algorithm SHA256).Hash -eq $expected
```

> ⚠️ **Se for diferente, não execute.** Baixe novamente do repositório oficial. Para mais segurança, confirme também com o hash que o autor enviou por outro canal (por exemplo, e-mail).

> ℹ️ Os valores da tabela refletem a versão publicada neste momento. O `SHA256SUMS.txt` é atualizado sempre que o script muda: em caso de dúvida, ele é a fonte da verdade.

## 4. Desbloquear o arquivo (se necessário)

Arquivos baixados da internet podem vir marcados pelo Windows e ser bloqueados. Se o PowerShell reclamar, execute:

```powershell
Unblock-File .\Get-SharePointReport.ps1
```

Alternativa, sem desbloquear:

```powershell
powershell -ExecutionPolicy Bypass -File .\Get-SharePointReport.ps1
```
