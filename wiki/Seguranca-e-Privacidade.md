# Segurança e privacidade

← [Início](Home) · [Solução de problemas](Solucao-de-Problemas) · Próximo: [Perguntas frequentes](Perguntas-Frequentes) →

## Princípios

| Princípio | Como é aplicado |
| --- | --- |
| **Somente leitura** | Todo escopo do Graph é `*.Read` / `*.Read.All`. O script **recusa** o login com qualquer outro escopo e descarta uma sessão existente que tenha permissão de escrita. |
| **Delegado** | O script nunca faz mais do que o usuário logado **e** os escopos de leitura concedidos permitem. |
| **Sem envio de dados** | Nada é enviado a terceiros. O relatório é um HTML **local**, autocontido (sem scripts, fontes ou CDNs externos). |
| **Entrada tratada** | Nomes vindos do seu tenant são *escapados* (HTML) antes de serem exibidos. |
| **Único `POST`** | É o endpoint `$batch` do Graph, que apenas agrupa consultas de leitura (`GET`). O módulo EXO executa só cmdlets `Get-*`. |
| **Logo seguro** | Baixado somente por **HTTPS**, de hosts da CDN da Microsoft, ou lido do arquivo que você informar em `-LogoPath`. |
| **Instalação consentida** | Módulos só são instalados após a sua confirmação, da PowerShell Gallery, para o usuário atual. |

## Que dados aparecem no relatório

- Nomes e URLs de sites, nomes de usuários/contas de OneDrive e de caixas (ou *hashes*, se os nomes estiverem ocultos).
- Tamanhos, contagens de arquivos/itens, datas de última atividade e owners.

**Não** inclui o conteúdo de arquivos, e-mails, conversas ou senhas.

## Boas práticas ao compartilhar o relatório

1. Trate o arquivo `Relatorio-*.html` como **confidencial**.
2. Envie por **canal seguro** (link protegido, com expiração, ou criptografia). Evite e-mail comum e mensageiros públicos.
3. Se a pasta do script estiver sincronizada com **OneDrive/SharePoint**, lembre-se de que o relatório também será sincronizado.
4. Apague o relatório quando não precisar mais.
5. **Nunca** versione relatórios no Git: o repositório já ignora `Relatorio-*.html`, `.env` e `*.token` no `.gitignore`.

## Boas práticas ao executar

- Use **Global Reader** + **Reports Reader** em vez de funções administrativas.
- Confira o **hash SHA256** antes de executar (veja [Baixando e verificando](Baixando-e-Verificando)).
- Baixe o script **somente** do repositório oficial.
- Ao terminar, use **0 – Sair** para desconectar Graph, Exchange Online e SharePoint Online.

## Auditoria

Você pode revisar o código: o script é um único arquivo de texto (`Get-SharePointReport.ps1`) e o layout do relatório está em `template.html`. As entradas de login aparecem normalmente nos logs de acesso (*sign-in logs*) do Entra ID.
