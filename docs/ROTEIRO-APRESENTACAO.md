# Roteiro de apresentação — EPI HC

Tempo sugerido: **15 minutos** (cerca de 5 min por integrante) + perguntas.
Cada integrante apresenta **5 itens**. O Integrante 1 apresenta a proposta com o
app parado na tela de login; a partir do Integrante 2 a demonstração segue um
fluxo contínuo no mesmo aparelho: quem fala também opera o app, e o próximo
integrante continua de onde o anterior parou.

| Integrante | Tema | Itens |
|---|---|---|
| **Integrante 1** | Proposta, extensão da HC e identidade visual | 1. Abertura e problema · 2. Proposta do aplicativo · 3. Extensão da HC Assessoria · 4. Identidade visual · 5. Identidade aplicada nas telas |
| **Integrante 2** | Acesso, painel e EPIs | 6. Login · 7. Criar acesso e sessão · 8. Painel · 9. Lista e cadastro de EPIs · 10. ListView e navegação |
| **Integrante 3** | Colaboradores e entregas | 11. Colaboradores · 12. Nova entrega · 13. Comprovante da entrega · 14. Histórico e painel atualizado · 15. Persistência (SQLite) |
| Todos | Encerramento | Requisitos atendidos e perguntas |

---

## Antes de apresentar (checklist)

- [ ] Desinstalar e reinstalar o app (ou limpar os dados dele) para começar com o
      banco zerado e só os dados de exemplo.
- [ ] Rodar `flutter run` no celular/emulador e testar o login uma vez. **Depois
      sair da conta** (menu do avatar → Sair) para começar na tela de login.
- [ ] Celular carregado, brilho no máximo, notificações em modo "não perturbe".
- [ ] Espelhamento da tela (scrcpy, Vysor ou o próprio emulador no projetor).
- [ ] VS Code aberto no projeto, caso o professor peça para ver o código
      (o Integrante 1 deixa `lib/theme/hc_theme.dart` aberto numa aba).
- [ ] Opcional: site da HC aberto no navegador, para comparar com o app no item 4.
- [ ] Ensaiar a passagem entre integrantes (quem segura o celular em cada parte).

Dados que serão digitados durante a demonstração:

| Onde | Valor |
|---|---|
| Login de demonstração | `admin@hc.com` / `hc123456` |
| Novo EPI | Nome: `Luva de raspa` · CA: `12345` · Validade: **daqui a uns 20 dias** (para aparecer o alerta de CA a vencer) · Estoque: `20` · Troca: `1 mês` · Categoria: o app sugere **Mãos e braços** sozinho |
| Novo colaborador | Nome: `Pedro Henrique Lopes` · CPF: `471.263.859-19` · Matrícula: `1200` · Setor: `Produção` · Função: `Montador` |

---

## Integrante 1 — Proposta, extensão da HC e identidade visual (≈5 min)

**Na tela durante toda a parte:** o app aberto na **tela de login**, sem entrar.

### 1. Abertura e problema
> "Boa noite. Nosso app se chama **EPI HC**: um aplicativo Android, feito em
> **Flutter**, para controlar a entrega de **Equipamentos de Proteção
> Individual** aos colaboradores de uma empresa.
>
> O problema é o seguinte: a **NR-6** obriga a empresa a fornecer o EPI de graça,
> com **Certificado de Aprovação (CA)** válido, a trocar o equipamento quando ele
> se desgasta e a **registrar cada entrega** com a prova de que o colaborador
> recebeu. Na prática, muitas empresas ainda fazem isso numa ficha de papel:
> ela se perde, ninguém lembra quando é a hora da troca e, numa fiscalização ou
> num processo trabalhista, a empresa não consegue provar a entrega."

### 2. Proposta do aplicativo
> "A nossa proposta é tirar essa ficha do papel e colocar no celular de quem faz
> a entrega: o **técnico de segurança do trabalho** ou o responsável pelo
> almoxarifado.
>
> Com o app ele consegue, num só lugar:
> - manter o **catálogo de EPIs**, organizado pelas **categorias da NR-6**
>   (cabeça, olhos e face, mãos e braços…), com o número do CA, a validade e o
>   estoque;
> - manter a **lista de colaboradores**, com a ficha de cada um;
> - **registrar a entrega** com uma **foto do colaborador** como comprovante;
> - e acompanhar num **painel** o que precisa de atenção: estoque baixo, CA
>   vencido ou **perto de vencer** e trocas que estão chegando.
>
> Duas regras da NR-6 ficam **dentro do app**: ele não deixa entregar EPI com CA
> vencido nem entregar mais do que existe em estoque. E tudo funciona **sem
> internet**, porque a entrega muitas vezes acontece no chão de fábrica ou na
> obra, onde o sinal é ruim."

### 3. Extensão da HC Assessoria
> "O app foi pensado como uma **extensão da HC Assessoria de Segurança do
> Trabalho**, que já presta serviços de segurança e medicina do trabalho para
> empresas. Hoje a HC orienta o cliente sobre o que fazer; com o app, ela passa
> a entregar também a **ferramenta do dia a dia**.
>
> Para o cliente da HC, o ganho é ter a ficha de EPI sempre organizada e o
> comprovante pronto. Para a HC, o app leva a marca dela para dentro da empresa
> atendida e abre espaço para crescer: no futuro, os dados poderiam ser
> sincronizados com a assessoria para gerar relatórios e acompanhar vários
> clientes ao mesmo tempo. Nesta versão, o foco é o registro no aparelho.
>
> Por ser uma extensão, ele não podia parecer um app genérico — tinha que
> parecer **da HC**. Por isso a identidade visual foi a primeira coisa que
> definimos."

### 4. Identidade visual
**Na tela:** apontar os elementos da tela de login (se possível, mostrar o site
da HC ao lado para comparar).

> "Toda a identidade foi tirada do **site da HC**:
> - a **logo oficial**, em SVG, com uma versão clara para fundo escuro — é a que
>   aparece aqui no topo;
> - um **azul da marca**, o `#00ADEF`, usado como **único acento**, sobre tons
>   neutros frios e um azul-marinho quase preto no fundo e nas barras;
> - e as **mesmas fontes do site**: **Archivo** nos títulos, **Oswald** nos
>   rótulos em caixa-alta — como esse 'CONTROLE DE EPI' e o botão 'ENTRAR' — e
>   **Public Sans** no texto corrido.
>
> O Oswald em caixa-alta foi escolhido de propósito: lembra as **placas de
> sinalização de segurança**, que é o universo do usuário. As fontes e a logo
> vão **dentro do app**, então a identidade não depende de internet."

### 5. Identidade aplicada nas telas
> "No código, tudo isso fica concentrado num arquivo só, o `hc_theme.dart`: as
> cores, as fontes e o tema do Material 3. Assim, qualquer tela nova já nasce com
> a cara da HC, sem repetir estilo.
>
> Além da marca, usamos **cores com significado**, como na sinalização de
> segurança: **verde** para o que está em ordem, **amarelo** para atenção — por
> exemplo, estoque baixo ou um CA que vence nos próximos 30 dias — e
> **vermelho** para o que bloqueia, como um CA vencido. Vocês vão ver essas
> cores nas próximas telas: nos números de estoque, nas etiquetas de CA e nos
> alertas do painel."

**Passagem:** "Agora o [Integrante 2] vai entrar no app e mostrar como funciona o acesso e o painel."
(Entregar o celular ainda na tela de login.)

---

## Integrante 2 — Acesso, painel e EPIs (≈5 min)

### 6. Tela de login
**Na tela:** a tela de login.
- Digitar `admin@hc.com` com uma senha errada e tocar em **ENTRAR** → aparece "E-mail ou senha incorretos".
- **Ainda não entrar:** tocar em **"Não tem conta? Criar acesso"**.

> "O acesso é por e-mail e senha. O formulário valida os campos antes de enviar,
> e a senha não fica guardada em texto puro: salvamos só um hash SHA-256 com salt."

### 7. Criar acesso e sessão
**Na tela:** abrir a tela de cadastro e mostrar as validações (deixar campos
vazios e tocar em **CRIAR E ENTRAR**; digitar senhas diferentes na confirmação).
Voltar (seta do topo) e fazer o login com `admin@hc.com` / `hc123456`.

> "Novos técnicos podem criar o próprio acesso. O app impede e-mail repetido e
> confere se as duas senhas são iguais.
>
> Depois de entrar, a sessão fica salva com `shared_preferences`: se eu fechar e
> abrir o app, continuo logado, até tocar em **Sair** no menu do avatar."

### 8. Painel
**Na tela:** o painel logo após o login.

> "Esta é a tela inicial. Os quatro cartões mostram as **entregas do mês**, os
> **colaboradores ativos**, os **EPIs com estoque baixo** e os **CAs vencidos ou
> a vencer**. Os cartões são clicáveis e levam para a aba correspondente.
>
> Abaixo temos as **trocas previstas**: o app calcula, pela última entrega e pela
> periodicidade de cada EPI, quando o colaborador precisa trocar o equipamento,
> e avisa com **15 dias** de antecedência. Como ainda não fizemos nenhuma
> entrega, está vazio — vamos ver isso funcionar no final.
>
> Logo depois vem **CAs vencendo · próximos 30 dias**: o app avisa antes de o
> CA vencer, para dar tempo de comprar o EPI com CA novo. Tocando no item, abre
> o EPI para editar."

Apontar que já existe **1 CA vencido** (respirador PFF2, em vermelho na lista de
CAs) e **1 EPI com estoque baixo** (luva nitrílica). Os avisos ficam **dentro do
app**: não há notificação no celular.

### 9. Lista e cadastro de EPIs
**Na tela:** tocar na aba **EPIs**.

> "Aqui fica o catálogo de EPIs. Cada item mostra a **categoria**, o número do
> **CA**, a validade, a periodicidade de troca e o estoque — com as cores que o
> [Integrante 1] comentou: verde normal, amarelo quando está baixo e vermelho
> quando zera. O respirador está marcado com **CA vencido**."

- Digitar `luva` na busca para mostrar o filtro e depois apagar.
- Tocar no chip **Respiratória** e depois em **Todos**, mostrando o filtro por
  categoria.
- Tocar no **+** e cadastrar a **Luva de raspa** (dados do checklist). Ao
  digitar o nome, mostrar que a **Categoria** muda sozinha para **Mãos e
  braços**. Mostrar o seletor de data em português (validade daqui a uns 20
  dias) e a lista de periodicidade de troca. Salvar.
- Mostrar no card da luva de raspa a etiqueta amarela **"CA vence em 20 dias"**.

> "As categorias seguem os grupos do anexo I da **NR-6**: cabeça, olhos e face,
> auditiva, respiratória, mãos e braços, pés e pernas, tronco e corpo, contra
> quedas e outros. Os chips filtram a lista e funcionam junto com a busca. E
> como essa luva tem CA vencendo em menos de 30 dias, ela já ganhou a etiqueta
> amarela — e também entrou no aviso do painel."

> "Tocando num EPI dá para editar ou excluir. O app só deixa excluir EPI que
> nunca foi entregue, para não perder o histórico."

### 10. ListView e navegação (requisito técnico)
> "Todas as listas usam **ListView** — mais precisamente `ListView.separated`,
> que só constrói os itens visíveis na tela. A navegação usa a **NavigationBar**
> com quatro abas e o **Navigator** para abrir as telas de cadastro. Quando um
> cadastro é salvo, a tela devolve um resultado e a lista anterior recarrega
> sozinha — foi o que aconteceu agora com a luva de raspa. O filtro de
> categoria escolhido continua marcado depois de salvar."

**Passagem:** "Com os EPIs prontos, o [Integrante 3] vai cadastrar um colaborador e fazer a entrega."

---

## Integrante 3 — Colaboradores e entregas (≈5 min)

### 11. Colaboradores
**Na tela:** aba **Colaboradores**.
- Buscar por `Produção` para mostrar o filtro por setor e depois apagar.
- Tocar no botão de adicionar e cadastrar o **Pedro Henrique Lopes**. Antes,
  digitar um CPF inválido (ex.: `111.111.111-11`) para mostrar o erro; depois
  corrigir para `471.263.859-19` e salvar.
- Tocar no **Pedro** para abrir a ficha.

> "A lista mostra nome, função, setor e matrícula, e a busca funciona por nome,
> matrícula ou setor. O CPF é validado pelos dígitos verificadores e não pode se
> repetir. Um colaborador que saiu da empresa pode ser inativado: continua no
> histórico, mas não aparece para novas entregas.
>
> Esta é a **ficha de EPI** do colaborador, que substitui a ficha de papel. Daqui
> mesmo eu toco em **ENTREGAR EPI**, e o colaborador já vem selecionado."

### 12. Nova entrega
**Na tela:** formulário de entrega com o Pedro já selecionado.
- Mostrar que os EPIs aparecem **agrupados por categoria** (Cabeça, Olhos e
  face, Mãos e braços…).
- Mostrar que o **Respirador PFF2** aparece bloqueado com a etiqueta **CA vencido**.
- Adicionar **1 Luva de raspa**, **1 Luva nitrílica** e **1 Capacete**.
- Na luva nitrílica, tentar aumentar além de 4 → o botão **+** trava no estoque.
- Escrever uma observação: `Primeira entrega - admissão`.
- Em **Comprovante de registro**, tocar em **Tirar foto** e fotografar alguém da turma (ou o professor).
- Tocar em **REGISTRAR ENTREGA**.

> "O formulário tem três passos: colaborador e data, os EPIs com a quantidade, e
> o comprovante. Os EPIs vêm separados pelas categorias da NR-6, para achar
> rápido o que entregar. Aqui estão as duas regras da NR-6 que o [Integrante 1] citou:
> o app **não deixa entregar EPI com CA vencido**, e a quantidade não passa do
> estoque. O comprovante é uma foto do colaborador, tirada pela câmera ou
> escolhida da galeria com o pacote `image_picker`."

### 13. Comprovante da entrega
**Na tela:** de volta à ficha, tocar na entrega que acabou de aparecer.

> "Este é o comprovante: colaborador, data e hora, quem entregou, cada EPI com
> o CA e a **data da próxima troca**, e a foto do colaborador, com o termo de
> recebimento da NR-6."

### 14. Histórico e painel atualizado
**Na tela:** voltar, ir à aba **Entregas** e depois ao **Painel**.

> "Na aba Entregas fica o histórico geral, com busca por colaborador. E no painel
> agora aparece **1 entrega no mês**, a entrega nas **últimas entregas** e, em
> **trocas previstas**, a luva nitrílica do Pedro — ela tem troca a cada 15 dias,
> então já entra no alerta. Em **CAs vencendo**, continuam o respirador, com CA
> vencido, e a luva de raspa que o [Integrante 2] cadastrou, com CA vencendo."

Mostrar também na aba **EPIs** que o estoque da luva nitrílica caiu de 4 para 3.

### 15. Persistência de dados (requisito técnico)
> "Tudo fica salvo num banco **SQLite** no próprio aparelho, usando o pacote
> `sqflite`, então funciona sem internet. São cinco tabelas: usuários,
> colaboradores, EPIs, entregas e itens da entrega. O registro da entrega e a baixa
> de estoque acontecem numa **transação**: se um item não tiver saldo, nada é
> gravado. O banco tem **versão**: quando adicionamos as categorias, ele passou
> para a versão 3 com uma **migração**, que cria a coluna nova sem apagar os
> dados de quem já usava o app. Essas regras têm **20 testes automatizados**,
> que rodam com `flutter test`."

**Passagem:** "Para fechar, voltamos para o resumo."

---

## Encerramento — todos (≈1 min)

Cada integrante fala uma linha:

- **Integrante 1:** "Resumindo a proposta: o EPI HC tira a ficha de EPI do papel, aplica as regras da NR-6 e leva a marca da HC para dentro dos clientes. E atendemos o requisito de telas com folga: são **11 telas**, e o mínimo para grupo de três era 5."
- **Integrante 2:** "Usamos componentes de interface do Material, **ListView** nas listas e navegação com abas e `Navigator`."
- **Integrante 3:** "E a persistência é em **SQLite**, com a sessão do usuário em `shared_preferences`. Obrigado! Alguma pergunta?"

---

## O que cada um precisa estudar no código

Os números de linha são de referência. Se o código mudar, procure pelo nome da
classe ou da função.

### Todos (base comum, ≈15 min de leitura)

Todo mundo precisa saber explicar como o app **liga** e como as pastas estão
organizadas, porque o professor pode perguntar para qualquer um.

| Arquivo | O que entender |
|---|---|
| `lib/main.dart` | A ordem da inicialização: abre o banco (`AppDatabase.abrir`), carrega o `SharedPreferences`, cria a `Sessao`, chama `sessao.restaurar()` e só então roda o app dentro de `AppServices`. |
| `lib/app.dart` | O `MaterialApp` com o tema da HC (`buildHcTheme()`), o idioma pt-BR e o `ListenableBuilder`, que mostra `LoginScreen` ou `HomeScreen` conforme `sessao.logado`. É por isso que entrar e sair troca a tela sozinho. |
| `lib/services/app_services.dart` (linhas 51–71) | `AppServices` é um `InheritedWidget`: guarda o banco, a sessão e os repositórios, e qualquer tela pega com `AppServices.of(context)`. |
| Estrutura das pastas (README, seção "Estrutura") | `screens/` são as telas, `data/` é o banco e as regras, `core/` são os utilitários, `theme/` é a identidade visual e `widgets/` são os componentes reaproveitados. |

Conceitos que todos devem saber explicar em uma frase: `StatelessWidget` ×
`StatefulWidget`, `setState`, `Future`/`async`/`await` e `FutureBuilder` (todas as
listas carregam do banco com ele).

### Integrante 1 — Proposta e identidade visual

**Arquivos principais**

| Arquivo | O que estudar |
|---|---|
| `lib/theme/hc_theme.dart` | **O arquivo mais importante da sua parte.** Leia inteiro (191 linhas). |
| ↳ `HcColors` (linha 6) | A paleta: `brand` `#00ADEF` (azul da marca), `brandInk` (azul mais escuro, usado em botões e texto por ter mais contraste), `navy` (barras e fundo do login), os neutros `bg`/`surface`/`line` e as cores de status `success` (verde), `amber` (amarelo) e `danger` (vermelho). |
| ↳ `HcFonts` (linha 23) e `HcText.eyebrow` (linha 31) | Os nomes das três famílias de fonte e o estilo do rótulo "placa": Oswald 600, 12 px, caixa-alta e espaçamento entre letras de 1.6. |
| ↳ `buildHcTheme()` (linha 44) | Monta o `ThemeData` do **Material 3**: o `ColorScheme` (qual cor é `primary`, `secondary`, `tertiary`, `error`), o `textTheme` (Archivo nos títulos, Public Sans no corpo) e os temas de componente — `appBarTheme` (barra azul-marinho), `inputDecorationTheme` (borda azul ao focar o campo, vermelha no erro), `filledButtonTheme` (botões com Oswald), `navigationBarTheme` e `snackBarTheme`. |
| `lib/widgets/comuns.dart` (linhas 1–33 e 75–99) | `HcLogo` escolhe entre a logo normal e a versão para fundo escuro (`sobreEscuro`); `Eyebrow` é o rótulo em caixa-alta; `Etiqueta` é a etiqueta colorida ("CA vencido" em vermelho, "CA vence em N dias" em amarelo). |
| `lib/widgets/categoria_icone.dart` | O ícone de cada categoria de EPI. Fica separado do modelo para a parte de dados não depender da interface. |
| `pubspec.yaml` (final do arquivo) | Onde as fontes `.ttf` e a pasta de imagens são registradas como **assets**. É isso que faz a identidade funcionar sem internet. Note também o pacote `flutter_svg`, que desenha a logo em SVG. |
| `assets/images/` e `assets/fonts/` | Os arquivos da logo (normal e `-dark`) e das fontes, com os pesos usados. |
| `lib/screens/login_screen.dart` (linhas 50–60) | A tela que fica no projetor durante a sua parte: `HcLogo(sobreEscuro: true)` e `Eyebrow('Controle de EPI')`. |
| `lib/screens/epis_screen.dart` (linha 131) | Exemplo concreto das cores de status: `corEstoque` fica vermelho se o estoque é 0, amarelo se está baixo e verde nos outros casos. |
| `lib/data/models.dart` (linhas 159–173) | As regras por trás das cores: `caVencido` (validade antes de hoje), `caVencendo` (vence em até 30 dias, cor amarela) e `estoqueBaixo` (5 unidades ou menos). |

**Para a proposta e a extensão**
- O README inteiro, principalmente a tabela de **requisitos funcionais
  (RF01–RF10)**: ela é a "proposta" em forma de lista.
- O enunciado do trabalho (`t3.pdf`): mínimo de 5 telas para grupo de 3 e os quatro
  itens obrigatórios (componentes, ListView, navegação e persistência).
- A NR-6 em linhas gerais: EPI gratuito, CA válido, troca quando necessário e
  registro da entrega (pode ser em ficha, livro ou **sistema eletrônico**).

**Se o professor pedir para ver o código:** abra `hc_theme.dart` e mostre
`HcColors` → `buildHcTheme()` → `appBarTheme`. Depois explique que nenhuma tela
define cor ou fonte "na mão": elas usam `Theme.of(context)` ou as constantes
`HcColors`.

### Integrante 2 — Acesso, painel e EPIs

| Arquivo | O que estudar |
|---|---|
| `lib/screens/login_screen.dart` | `_entrar()` (linha 30): valida o `Form`, chama `sessao.entrar()` e mostra o erro com `mostrarMensagem`. Os `validator` dos campos (linhas 82 e 109) e o botão que abre o cadastro com `Navigator.push` (linha 127). |
| `lib/screens/cadastro_usuario_screen.dart` | O `Form` com os quatro campos e os validadores (nome, e-mail, senha com no mínimo 6 caracteres e confirmação igual); `_salvar()` (linha 30). |
| `lib/core/senha.dart` (25 linhas) | `gerarHash`: gera um salt aleatório de 16 bytes e guarda `salt:hash`. `confere`: separa o salt e recalcula o hash. Saber explicar **por que o salt existe**: duas senhas iguais geram hashes diferentes. |
| `lib/data/repositorios.dart` (linhas 15–60) | `UsuarioRepositorio.autenticar` (busca pelo e-mail e confere o hash) e `cadastrar` (bloqueia e-mail repetido). |
| `lib/services/app_services.dart` (linhas 9–49) | A classe `Sessao` (`ChangeNotifier`): `entrar`, `sair` e `restaurar` salvam, apagam e leem o id do usuário no `shared_preferences`; o `notifyListeners()` avisa o `app.dart` para trocar a tela. |
| `lib/screens/painel_screen.dart` | `_carregar()` (linha 53): usa `Future.wait` para buscar as cinco informações em paralelo. `alertasCa(d.epis)` (linha 89) monta o cartão "CAs vencidos ou a vencer" e a seção "CAs vencendo · próximos 30 dias" a partir da lista de EPIs que já foi carregada. O widget `_Indicador` (linha 257) desenha os cartões clicáveis, e o `RefreshIndicator` permite puxar para atualizar. |
| `lib/data/models.dart` (linhas 81–200) | **Essencial para os alertas e as categorias.** O `enum CategoriaEpi` (linha 81) com os grupos da NR-6 e o rótulo de cada um; `sugerirPeloNome` (linha 115), que adivinha a categoria por palavra-chave no nome, sem diferenciar maiúscula e acento; `diasParaVencerCa` (linha 162), que conta dias de calendário até a validade; e a função `alertasCa` (linha 197), que junta os CAs vencidos e os que vencem em até 30 dias, do mais urgente ao menos. |
| `lib/screens/epis_screen.dart` | A busca (o `onChanged` recarrega a lista), os chips de categoria (`ChoiceChip`, linha 74), o `FutureBuilder` + `ListView.separated` (linha 107) e o `_EpiCard` (linha 124), com a etiqueta "CA vence em N dias" (texto de `Formatos.prazoCa`). |
| `lib/screens/epi_form_screen.dart` | `showDatePicker` (linha 53), o `DropdownButtonFormField` da **categoria** (linha 155), que acompanha o nome digitado num EPI novo, o da periodicidade (linha 219), `_salvar()` com `Navigator.pop(true)` (linha 81) e a exclusão com `showDialog` de confirmação (linha 84). |
| `lib/data/repositorios.dart` (linhas 121–168) | `EpiRepositorio.listar`, que monta o `WHERE` juntando busca e categoria; `salvar` (insert ou update, conforme o id) e `excluir`, que bloqueia EPI já entregue. |
| `lib/screens/home_screen.dart` | **Essencial para o item 10.** `_abrir()` (linha 32) faz o `push` e, se voltar `true`, incrementa `_versao`; a `KeyedSubtree` com a chave `'$_aba-$_versao'` (linha 152) recria a aba e recarrega a lista. O filtro de categoria fica guardado aqui em `_categoriaEpis` (linha 28) para não se perder quando a aba é recriada. Também `_corpo()` (linha 40), `_fab()` (o botão + muda conforme a aba) e a `NavigationBar` (linha 154). |
| `test/login_test.dart` e `test/epis_test.dart` | Testes de widget: o de login digita uma senha errada e depois a certa; o de EPIs abre o app logado, filtra por categoria, confere a etiqueta de CA a vencer, a seção do painel e o agrupamento na nova entrega. Bons para citar se perguntarem sobre testes de interface. |

**Se o professor pedir para ver o código:** abra `home_screen.dart` e mostre
`_abrir()` → `KeyedSubtree`. É a melhor forma de explicar navegação com retorno
de resultado.

### Integrante 3 — Colaboradores, entregas e persistência

| Arquivo | O que estudar |
|---|---|
| `lib/screens/colaboradores_screen.dart` | Mesmo padrão da lista de EPIs: busca + `FutureBuilder` + `ListView.separated` (linha 62). |
| `lib/screens/colaborador_form_screen.dart` | Validadores, `SwitchListTile` de ativo/inativo (linha 120) e `_salvar()` (linha 40). |
| `lib/core/formatos.dart` (linhas 73–94) | `cpfValido`: rejeita CPF com todos os dígitos iguais e calcula os **dois dígitos verificadores** (pesos de 10 a 2 e de 11 a 2, resto da divisão por 11). Treine fazer a conta de cabeça uma vez. |
| `lib/data/repositorios.dart` (linhas 62–119) | `ColaboradorRepositorio.listar` (filtro `somenteAtivos` e busca com `LIKE`) e `salvar`, que transforma o erro de `UNIQUE` do CPF na mensagem "Já existe um colaborador com este CPF". |
| `lib/screens/colaborador_detalhe_screen.dart` | A ficha: carrega o colaborador e as entregas dele juntos, e o botão **ENTREGAR EPI** abre o formulário já com o colaborador. |
| `lib/screens/entrega_form_screen.dart` | **O arquivo mais importante da sua parte.** `_carregar()` (linha 47) só traz colaboradores ativos; `_alterarQuantidade()` (linha 81) não deixa passar do estoque; `_salvar()` (linha 92) exige pelo menos um EPI e a foto; `porCategoria` (linha 142) ordena os EPIs pelas categorias da NR-6, e um cabeçalho aparece sempre que a categoria muda; `_LinhaEpi` (linha 266) bloqueia EPI com `caVencido` ou estoque 0 e desativa o botão **+** no limite do estoque. Também o `DropdownButtonFormField` do colaborador e o `showDatePicker` da data. |
| `lib/widgets/foto_comprovante.dart` | `_escolher()` (linha 20): `ImagePicker().pickImage` com câmera ou galeria, reduzindo para 1280 px e qualidade 75, e converte em bytes (`Uint8List`). |
| `lib/data/repositorios.dart` (linhas 171–240) | **Essencial para o item 15.** `NovaEntrega` e `EntregaRepositorio.registrar`: dentro de `db.transaction`, primeiro confere o estoque de todos os itens, depois grava a entrega, os itens e faz o `UPDATE estoque = estoque - ?`. Se qualquer coisa lança exceção, a transação desfaz tudo. |
| `lib/data/repositorios.dart` (linhas 345–382) | `trocasPrevistas`: a consulta com `MAX(en.data)` agrupada por colaborador e EPI, a soma da periodicidade e o filtro de vencidas ou que vencem em até 15 dias. |
| `lib/data/database.dart` | `abrir()` (linha 18): `openDatabase` com versão (hoje **3**), `PRAGMA foreign_keys = ON`, `onCreate` (cria as tabelas e os dados de exemplo, já com categoria) e `onUpgrade`, com as migrações: v1→v2 trocou a assinatura pela foto, e v2→v3 (linha 37) cria a coluna `categoria` e preenche os EPIs antigos com a categoria sugerida pelo nome. `_criarEsquema()` (linha 62): as cinco tabelas com `UNIQUE` e chaves estrangeiras. |
| `lib/data/models.dart` | Cada modelo tem `fromMap`/`toMap` para converter entre a linha do banco e o objeto Dart. Veja `Entrega.totalItens` e `TrocaPrevista.vencida`. |
| `lib/screens/entrega_detalhe_screen.dart` e `entregas_screen.dart` | O comprovante (a foto vem do BLOB e é exibida com `Image.memory`) e o histórico com busca. |
| `test/app_test.dart` | Os testes "registrar entrega baixa o estoque", "estoque insuficiente não grava nada", "aponta troca vencida pela periodicidade" e "migração 2→3 mantém EPIs e sugere categoria". Saber que eles usam um **banco em memória** (`sqflite_common_ffi`), exceto o da migração, que cria um arquivo de banco no formato antigo, e rodam com `flutter test`. |

**Se o professor pedir para ver o código:** abra `repositorios.dart` em
`registrar()` e mostre o `db.transaction`. Depois rode `flutter test` para
mostrar os testes passando.

---

## Perguntas que o professor pode fazer

| Pergunta | Resposta curta | Quem responde |
|---|---|---|
| Por que esse tema? | A NR-6 exige registro e comprovante da entrega, e muitas empresas ainda usam papel. É um problema real dos clientes da HC. | Integrante 1 |
| Quem usaria o app? | O técnico de segurança ou o responsável pelo almoxarifado da empresa atendida pela HC. | Integrante 1 |
| Por que Flutter? | Tecnologia diferente do T1, como pede o trabalho; um código só em Dart, com componentes Material prontos e boa performance no Android. | Integrante 1 |
| De onde veio a identidade visual? | Do site da HC: logo oficial em SVG, azul `#00ADEF`, fontes Archivo, Oswald e Public Sans, tudo centralizado em `lib/theme/hc_theme.dart`. | Integrante 1 |
| Funciona sem internet? | Sim: banco local, fontes e logo vão dentro do app. | Integrante 1 |
| Como a senha é guardada? | Hash SHA-256 com um salt aleatório por usuário (`lib/core/senha.dart`). Nunca em texto puro. | Integrante 2 |
| Como o app sabe que o usuário continua logado? | Guarda o id do usuário em `shared_preferences` e restaura ao abrir (`lib/services/app_services.dart`). | Integrante 2 |
| Por que `ListView.separated` e não `Column`? | Ele constrói só os itens visíveis, então a lista continua leve com muitos registros. | Integrante 2 |
| Como a lista atualiza depois de salvar? | A tela de cadastro faz `Navigator.pop(true)`; quem abriu recebe o `true` e recarrega (`lib/screens/home_screen.dart`). | Integrante 2 |
| Como o CPF é validado? | Cálculo dos dois dígitos verificadores (`lib/core/formatos.dart`), e o banco tem `UNIQUE` no CPF. | Integrante 3 |
| E se faltar estoque no meio da entrega? | Tudo roda em uma transação (`db.transaction`); se um item falha, nada é gravado (`lib/data/repositorios.dart`). | Integrante 3 |
| Como o comprovante é salvo? | A foto vem da câmera ou galeria pelo `image_picker`, é reduzida para no máximo 1280 px e gravada como BLOB na coluna `foto` da tabela `entregas`. | Integrante 3 |
| Como são calculadas as trocas previstas? | Para cada colaborador e EPI, pega a última entrega e soma a periodicidade; mostra as vencidas e as que vencem em até 15 dias. | Integrante 3 |
| Como o app avisa que um CA vai vencer? | Compara a validade do CA com a data de hoje (`diasParaVencerCa` em `lib/data/models.dart`). Faltando até 30 dias, o EPI ganha a etiqueta amarela e entra na seção do painel; vencido, fica vermelho e não pode ser entregue. O aviso é dentro do app, sem notificação no celular. | Integrante 2 |
| De onde vieram as categorias? | Dos grupos de EPI do anexo I da NR-6. É uma lista fixa (`enum CategoriaEpi`), gravada no banco como texto; "Outros" cobre o que não se encaixa. | Integrante 2 |
| Como o app sabe a categoria sozinho? | Procura palavras-chave no nome ("luva", "capacete", "respirador"…), sem diferenciar maiúscula e acento. É só uma sugestão: o usuário pode trocar. | Integrante 2 |
| O que acontece com quem já tinha o app instalado? | O banco tem versão; ao abrir, a migração para a v3 cria a coluna de categoria e preenche os EPIs antigos pela sugestão do nome, sem perder dados (`onUpgrade` em `lib/data/database.dart`). | Integrante 3 |
| Que bolinha flutuante é essa quando digito? | É a barra de atalhos do Gboard: o emulador trata o teclado do computador como teclado físico. Não é do app; num celular de verdade não aparece. | Quem estiver operando |

## Onde está cada parte no código

| Parte | Arquivo |
|---|---|
| Tema e identidade visual | `lib/theme/hc_theme.dart` |
| Categorias e alerta de CA | `lib/data/models.dart` (`CategoriaEpi`, `caVencendo`, `alertasCa`), `lib/widgets/categoria_icone.dart` |
| Logo e rótulos (Eyebrow) | `lib/widgets/comuns.dart`, `assets/images/`, `assets/fonts/` |
| Login / criar acesso | `lib/screens/login_screen.dart`, `lib/screens/cadastro_usuario_screen.dart` |
| Painel | `lib/screens/painel_screen.dart` |
| Abas e navegação | `lib/screens/home_screen.dart` |
| EPIs | `lib/screens/epis_screen.dart`, `lib/screens/epi_form_screen.dart` |
| Colaboradores | `lib/screens/colaboradores_screen.dart`, `lib/screens/colaborador_form_screen.dart`, `lib/screens/colaborador_detalhe_screen.dart` |
| Entregas | `lib/screens/entrega_form_screen.dart`, `lib/screens/entrega_detalhe_screen.dart`, `lib/screens/entregas_screen.dart` |
| Comprovante de registro (foto) | `lib/widgets/foto_comprovante.dart` |
| Banco e regras | `lib/data/database.dart`, `lib/data/repositorios.dart` |
| Testes | `test/app_test.dart`, `test/login_test.dart`, `test/epis_test.dart` |
