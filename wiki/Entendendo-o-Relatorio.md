# Entendendo o relatório

← [Início](Home) · [Parâmetros e exemplos](Parametros-e-Exemplos) · Próximo: [Solução de problemas](Solucao-de-Problemas) →

![Prévia do relatório (dados de exemplo)](images/report-preview-pt.svg)

## Como navegar

- **Idioma:** botões **EN / PT / ES** no canto superior direito. A última escolha fica salva no navegador.
- **Logo:** canto superior direito. Ordem de busca: `-LogoPath` → branding do Entra ID (banner, logo quadrado, CDN). Está incorporado ao HTML.
- **Tabelas:** todas aceitam **busca, filtro e ordenação**. Tabelas grandes mostram 100 linhas por vez.
- **Data dos dados:** aparece no cabeçalho. Os relatórios de uso da Microsoft têm **24 a 48 horas de atraso**.

## O que cada relatório mostra

### SharePoint

Cota do tenant (se conhecida), armazenamento usado, sites ativos, arquivos, sites migráveis, contagem de **públicos / privados / sem grupo**, **sites sem owner**, Top 10 por tamanho e por arquivos, gráficos de acesso e tipo, e uma tabela com nome, URL, tipo, acesso, etiqueta de migração, owner, arquivos, tamanho e última atividade.

### OneDrive

Total alocado, usado, contas, arquivos, **contas acima de 75 % de uso**, Top 10 por tamanho e por arquivos, gráficos de uso e uma tabela por conta.

### Exchange

Caixas, armazenamento, itens, caixas **acima de 75 % da cota**, caixas **com arquivo morto**, **inativas há mais de 90 dias**, Top 10 por tamanho e itens, gráfico por faixa de cota e uma tabela por caixa. Com EXO: tipo de caixa, *litigation hold* e tamanho do arquivo morto.

#### Caixas de usuário × caixas compartilhadas (com EXO)

Com a opção EXO, o relatório separa o tenant por **tipo de caixa** e mostra, nos cartões do topo:

| Cartão | O que mostra |
| --- | --- |
| **UserMailbox · caixas** | Quantidade de caixas de usuário. |
| **UserMailbox · espaço** | **Soma do espaço** de todas as caixas de usuário, a participação no espaço total e o tamanho médio por caixa. |
| **SharedMailbox · caixas** | Quantidade de caixas compartilhadas. |
| **SharedMailbox · espaço** | **Soma do espaço** de todas as caixas compartilhadas, a participação no espaço total e o tamanho médio por caixa. |
| **Outros tipos** | Aparece só se existirem outros tipos (por exemplo, `RoomMailbox`): quantidade e espaço. |
| **Tipo não identificado** | Aparece só se alguma caixa não puder ser associada a um tipo (veja a nota abaixo). |

Dois gráficos acompanham os cartões:

- **Espaço por tipo de caixa**: quanto cada tipo consome do espaço total, com o valor e o percentual.
- **Caixas por tipo**: quantidade de caixas de cada tipo, com o percentual.

Isso responde, por exemplo, quanto do armazenamento do Exchange está em caixas compartilhadas e quanto está em caixas de usuário, informação útil para dimensionar a migração.

> Sem a opção EXO, o relatório não consegue separar os tipos e mostra um cartão avisando para executar de novo incluindo os detalhes do Exchange Online. Com os **nomes ocultos** no tenant, o relatório pode não conseguir ligar a caixa ao tipo e parte delas aparece como *Tipo não identificado*. Os tamanhos vêm do relatório de uso de caixas do Microsoft 365.

## Regras de classificação

| Etiqueta | Regra |
| --- | --- |
| **Público / Privado** | Site conectado a um grupo do Microsoft 365; usa a visibilidade do grupo. A ligação é feita pelo **Site ID**, então funciona mesmo com nomes ocultos. |
| **Sem grupo** | Site sem grupo (por exemplo, sites de comunicação e sites de sistema). |
| **Não classificado** | Site de modelo “grupo” cujo grupo não foi encontrado (por exemplo, grupo excluído). |
| **Sem owner** | Nenhum owner no relatório de uso, ou grupo com zero owners. |
| **Migrável / Sistema** | Heurística por modelo e URL. Catálogo de aplicativos, Search Center, Content Type Hub, My Site Host, Redirect, Tenant Admin, Compliance Policy Center, eDiscovery, Records Center, Home Site, site raiz e URLs padrão de sistema são **Sistema**; o restante é **Migrável**. |

> 💡 O relatório de uso não diz quem criou o site, então “Migrável” é uma **aproximação**. Passe o mouse sobre a etiqueta para ver o motivo.

## Como usar os números em uma migração

| Indicador | O que significa na prática |
| --- | --- |
| Armazenamento total e nº de arquivos | Dimensiona **volume** e **tempo** de transferência. |
| Sites públicos, privados e sem owner | Mostra a complexidade de **permissões e governança**. Sites sem proprietário precisam de uma decisão antes de migrar. |
| OneDrive por usuário | Permite planejar a migração **em lotes** e estimar o esforço por pessoa. |
| Caixas e arquivos mortos | Dimensiona o volume de e-mail e a complexidade de arquivo morto e retenção. |
| Itens inativos ou abandonados | Candidatos a ficar **fora** da migração ou a ser arquivados, o que reduz volume e custo. |

## Nomes ocultos

Por padrão, o Microsoft 365 pode **ocultar nomes e URLs** nos relatórios de uso (você vê *hashes*). O script é somente leitura: ele **detecta**, **avisa** e gera o relatório com identificadores no lugar dos nomes.

Para ver os nomes reais, um administrador pode desmarcar a ocultação em:

**Centro de administração do Microsoft 365 → Configurações → Configurações da organização → Relatórios**

A classificação público/privado/sem grupo continua válida nos dois casos, pois usa o **Site ID**.

## Limitações

- Relatórios de uso têm **24–48 h de atraso** (a data aparece no cabeçalho).
- A **cota do tenant** não vem do Graph: use `-QuotaTB` ou o módulo SPO; senão aparece *n/a*.
- Exchange via Graph **não separa** tipos de caixa nem tamanho do arquivo morto: use a opção EXO (segundo login, mais lento em tenants grandes).
- Com nomes ocultos e EXO, o tipo de caixa pode aparecer como *n/a*, porque os logins do relatório vêm em *hash*.
