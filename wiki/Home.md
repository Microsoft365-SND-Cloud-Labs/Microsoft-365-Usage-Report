<p align="center">
  <img src="images/header-banner-v2.svg" alt="SND · Microsoft · SharePoint · OneDrive · Exchange Online" width="700">
</p>

# Microsoft 365 Usage Report: Wiki

Bem-vindo! Esta wiki ensina, **do zero e sem precisar saber programar**, como usar o script `Get-SharePointReport.ps1` para extrair do seu Microsoft 365 as informações de **SharePoint**, **OneDrive** e **Exchange Online** e gerar um relatório HTML pronto para apresentar.

![Roteiro em 7 passos](images/10-roteiro-7-passos.svg)

## Para que serve

O script coleta dados de uso (armazenamento, quantidade de arquivos, sites, tipo de acesso, proprietários, caixas de e-mail etc.) e gera **um único arquivo HTML** com KPIs, rankings Top 10, gráficos e tabelas com busca.

Esses números são úteis para:

- **Planejar uma migração** (tamanho real do ambiente, sites sem proprietário, itens inativos).
- **Dimensionar custo e prazo** com dados reais, e não com estimativas.
- **Fazer governança**: sites públicos, privados ou sem owner; caixas perto do limite.
- **Enviar a um consultor** o retrato do ambiente de forma segura.

![Prévia do relatório (dados de exemplo)](images/report-preview-pt.svg)

## Por onde começar

| Quero... | Vá para |
| --- | --- |
| Entender o que o script faz e o que ele **não** faz | [Visão geral](Visao-Geral) |
| Saber se minha conta e meu computador servem | [Pré-requisitos e permissões](Pre-requisitos-e-Permissoes) |
| Baixar o script e confirmar que é o original | [Baixando e verificando](Baixando-e-Verificando) |
| **Rodar o script, passo a passo** | [Passo a passo de execução](Passo-a-Passo-de-Execucao) |
| Usar parâmetros (período, logo, cota, tenant) | [Parâmetros e exemplos](Parametros-e-Exemplos) |
| Ler e interpretar o relatório | [Entendendo o relatório](Entendendo-o-Relatorio) |
| Resolver um erro | [Solução de problemas](Solucao-de-Problemas) |
| Saber como os dados são tratados | [Segurança e privacidade](Seguranca-e-Privacidade) |
| Dúvidas rápidas | [Perguntas frequentes](Perguntas-Frequentes) |

## Resumo em 30 segundos

1. Baixe o ZIP do repositório e extraia (`Get-SharePointReport.ps1` e `template.html` **na mesma pasta**).
2. Abra o PowerShell nessa pasta.
3. Execute `.\Get-SharePointReport.ps1`.
4. Escolha a opção **5** (SharePoint + OneDrive + Exchange) e faça login com uma conta de leitura.
5. Aguarde a barra de progresso: o relatório `Relatorio-...html` abre no navegador.
6. Se for enviar a alguém, envie o arquivo por um **canal seguro**: ele contém dados do seu ambiente.

> 🔒 **Somente leitura.** O script nunca cria, altera ou apaga nada no seu Microsoft 365.

## Idiomas

O README do repositório está em português, inglês e espanhol. O **relatório gerado** tem chave de idioma **EN / PT / ES** no canto superior direito.
