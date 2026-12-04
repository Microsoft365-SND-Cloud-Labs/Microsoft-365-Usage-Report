# Perguntas frequentes

← [Início](Home) · [Segurança e privacidade](Seguranca-e-Privacidade)

### O script altera alguma coisa no meu Microsoft 365?
Não. Todas as permissões são de **leitura** e o script recusa escopos de escrita. Veja [Segurança e privacidade](Seguranca-e-Privacidade).

### Preciso ser administrador do Windows?
Não. Os módulos são instalados no **usuário atual**. O que importa é a **função no Entra ID** da conta usada no login.

### Preciso ser Global Administrator?
Não, e é melhor **não** usar. *Global Reader* + *Reports Reader* bastam.

### Quanto tempo leva?
De segundos a alguns minutos, conforme o tamanho do ambiente. A opção EXO é a mais demorada.

### Posso rodar mais de uma vez?
Sim. Cada execução cria um arquivo novo com data e hora no nome. O menu volta ao fim de cada relatório.

### Posso gerar os três relatórios de uma vez?
Sim, escolha a opção **5** (SharePoint + OneDrive + Exchange) e você recebe **um único HTML**.

### Como sei quanto espaço as caixas compartilhadas ocupam?
Gere o relatório do **Exchange** (opção 3 ou 5) e responda **S** à pergunta do EXO. Os cartões **UserMailbox** e **SharedMailbox** mostram a quantidade e o espaço total de cada tipo, e o gráfico **Espaço por tipo de caixa** mostra a proporção. Detalhes em [Entendendo o relatório](Entendendo-o-Relatorio).

### Os dados são em tempo real?
Não. Os relatórios de uso da Microsoft têm **24 a 48 horas de atraso**. A data aparece no cabeçalho do relatório.

### Posso usar em um tenant de cliente?
Sim, com uma conta que tenha função no tenant dele. Use `-TenantId "cliente.onmicrosoft.com"` e, se o pop-up falhar, `-UseDeviceCode`.

### O relatório funciona offline?
Sim. É um HTML autocontido: depois de gerado, abre sem internet.

### Como coloco o logo da minha empresa?
Use `-LogoPath "C:\logos\empresa.png"` (PNG/JPG/GIF/SVG até 1 MB) ou configure o *Company branding* no Entra ID.

### Por que os nomes dos sites aparecem como códigos?
Seu tenant oculta nomes nos relatórios de uso. Veja [Nomes ocultos](Entendendo-o-Relatorio#nomes-ocultos).

### Por que a cota do SharePoint aparece como n/a?
O Graph não expõe esse valor. Informe com `-QuotaTB`. Veja [Parâmetros e exemplos](Parametros-e-Exemplos).

### O “Migrável” do relatório é garantido?
É uma **estimativa** baseada em modelo e URL do site. Veja as [regras de classificação](Entendendo-o-Relatorio#regras-de-classificação).

### Posso enviar o relatório para um consultor?
Pode, mas ele contém dados do seu ambiente. Envie por **canal seguro** e remova depois, como descrito em [Segurança e privacidade](Seguranca-e-Privacidade).

### O script funciona no Mac ou no Linux?
Foi pensado para **Windows**, com PowerShell 5.1 ou 7+. Em outros sistemas, o PowerShell 7 pode funcionar em parte, mas não é o cenário testado.

### Como atualizo o script?
Baixe o ZIP novamente do repositório, substitua **os dois arquivos** (`.ps1` e `template.html`) e confira o novo hash em `SHA256SUMS.txt`.
