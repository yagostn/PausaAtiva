# Uso de Inteligência Artificial — PausaAtiva

Conforme a Portaria CNPq nº 2.664/2026:

Declara-se a utilização de ferramentas de Inteligência Artificial (IA) generativa neste trabalho como recurso de apoio. As informações sobre o uso estão estruturadas conforme as diretrizes:

- **(i) Nome das ferramentas utilizadas:**
  - ChatGPT
  - Claude
  - Codex
  - Gemini
  - Copilot

- **(ii) Etapa do trabalho em que foi empregada:**
  - **ChatGPT:** empregado na Unidade I (seções 3.1 a 3.4), na etapa de levantamento visual e modelagem inicial do sistema.
  - **Claude:** empregado na Unidade II (seções 3.5 a 3.9), nas etapas de organização das sprints e issues do projeto, na configuração e implementação inicial da casca (*shell*) em Flutter/Dart e na leitura do estudo de caso para a decisão de escopo.
  - **Codex, Gemini e Copilot:** empregados nas etapas de suporte técnico, consultas auxiliares de sintaxe e revisão de documentação.

- **(iii) Finalidade específica de uso em cada etapa:**
  - **ChatGPT (3.1 a 3.4):** geração inicial dos diagramas conceituais UML (Caso de Uso e Classes) e das propostas de modelagem de dados no Firebase Firestore e seu mapeamento para Dart.
  - **Claude (3.5 a 3.9):** organização e estruturação do quadro de tarefas/sprints no GitHub Projects, geração da estrutura base de pastas por funcionalidade, tema, abas e tela de abertura do aplicativo Flutter, e apoio na leitura e comparação do estudo de caso com a proposta de escopo.
  - **Codex, Gemini e Copilot:** validações pontuais, conferências técnicas e apoio geral à elaboração de documentação.

A IA foi utilizada estritamente como ferramenta de apoio, não substituindo a análise crítica, a validação técnica e as decisões dos integrantes do grupo.

## 1. Objetivo

Este documento apresenta como ferramentas de Inteligência Artificial foram utilizadas como apoio na elaboração dos diagramas e modelos do projeto PausaAtiva e, na Unidade II, na organização do quadro, das sprints e do texto das issues, e na implementação do shell do aplicativo Flutter. Também registra os prompts utilizados, os erros identificados nas respostas geradas e as soluções adotadas pelo grupo para corrigir as inconsistências.

## 2. Ferramentas utilizadas

- **ChatGPT:** geração inicial dos diagramas de caso de uso e classes UML, além dos modelos de banco de dados Firebase/Firestore (seções 3.1 a 3.4).
- **Claude:** organização de sprints, elaboração de issues e configuração/implementação do shell do app Flutter/Dart e apoio na leitura do estudo de caso para a decisão de escopo (seções 3.5 a 3.9).
- **Codex, Gemini e Copilot:** consultas de suporte, sintaxe e checagem de código e documentação.
- **Validação pelo grupo:** análise das informações geradas, comparação com os requisitos do projeto e realização dos ajustes necessários. No código, a conferência foi feita com `flutter analyze`, `flutter test` e execução no emulador.

## 3. Prompts utilizados

### 3.1. Diagrama de Caso de Uso

**Ferramenta:** ChatGPT.

**Objetivo:** representar os atores e as principais funcionalidades do PausaAtiva, demonstrando suas interações com o sistema.

**Prompt:**

> Elabore um diagrama de caso de uso UML para o aplicativo PausaAtiva, uma aplicação mobile desenvolvida para auxiliar trabalhadores que passam longos períodos sentados a realizarem pausas ativas durante o expediente.
>
> Considere os principais atores do sistema e suas respectivas permissões. Represente funcionalidades como cadastro, autenticação, configuração de intervalos de pausa, acompanhamento do timer, recebimento de notificações, visualização de alongamentos, registro de pausas e consulta ao histórico e relatórios.
>
> Organize o diagrama seguindo as convenções UML, utilizando corretamente atores, casos de uso, relacionamentos e limites do sistema. Evite funcionalidades duplicadas e mantenha uma representação clara e coerente com os requisitos do projeto.

### 3.2. Diagrama de Classes

**Ferramenta:** ChatGPT.

**Objetivo:** representar a estrutura do sistema por meio de classes, atributos, métodos e relacionamentos.

**Prompt:**

> Elabore um diagrama de classes UML para o aplicativo PausaAtiva, considerando sua proposta, seus requisitos funcionais e sua arquitetura planejada em Flutter e Dart, com Firebase e Cloud Firestore.
>
> Identifique as principais classes do domínio, seus atributos, métodos e responsabilidades. Considere as entidades relacionadas aos usuários, empresas, equipes, configurações de pausas, registros de pausas, exercícios e notificações, conforme aplicável ao escopo definido.
>
> Defina corretamente os relacionamentos, multiplicidades, associações e dependências entre as classes. Evite duplicidade de informações e não inclua atributos ou funcionalidades que não tenham justificativa nos requisitos do projeto.
>
> Utilize a notação UML e mantenha a estrutura organizada, legível e consistente com o modelo de dados.

### 3.3. Modelo do Banco de Dados Firebase

**Ferramenta:** ChatGPT.

**Objetivo:** representar a organização dos dados que serão armazenados no Firebase, considerando a estrutura planejada para o aplicativo.

**Prompt:**

> Proponha um modelo de banco de dados para o aplicativo PausaAtiva utilizando Firebase Cloud Firestore.
>
> Organize a estrutura em coleções e documentos, considerando os dados necessários para usuários, empresas, equipes, configurações de pausas, registros de pausas, exercícios e demais informações previstas nos requisitos.
>
> Para cada coleção, apresente os campos, seus respectivos tipos de dados e os relacionamentos ou referências entre documentos.
>
> Considere boas práticas do Firestore, evitando estruturas desnecessariamente complexas, duplicação excessiva de dados e dificuldades de consulta. O modelo deve ser coerente com as funcionalidades e regras de negócio do PausaAtiva.

### 3.4. Modelo do Banco de Dados — Firestore e Dart

**Ferramenta:** ChatGPT.

**Objetivo:** relacionar a estrutura de armazenamento do Firestore com as classes utilizadas no desenvolvimento em Dart.

**Prompt:**

> Com base no modelo de dados do PausaAtiva, elabore uma representação que relacione as coleções e os documentos do Firebase Cloud Firestore às classes de domínio desenvolvidas em Dart.
>
> Apresente os nomes das coleções, os campos armazenados, os tipos de dados no Firestore e seus correspondentes em Dart.
>
> Considere a conversão entre documentos do Firestore e objetos Dart, incluindo identificadores, datas, listas, referências e campos opcionais.
>
> Garanta que os nomes, tipos e responsabilidades sejam consistentes entre o modelo de banco de dados e as classes. Não crie campos ou classes sem justificativa nos requisitos do projeto.

### 3.5. Organização do quadro, das sprints e das issues da Unidade II

**Responsável:** Caio Machado.

**Objetivo:** distribuir o trabalho da Unidade II em sprints até 16/12/2026, com cinco integrantes, e deixar cada issue explicando o que a pessoa precisa fazer.

**Ferramenta:** Claude (utilizado como assistente de código no Cursor, com acesso de escrita ao repositório e, depois da liberação, ao project [PausaAtiva - Estrutura](https://github.com/users/yagostn/projects/2)).

**Prompts:**

> me passe todos os comandos e passos que preciso fazer para reealizar a primeira task de #4 a issue no caso

> yago criou o projects, quero que organize em sprints com base no que temos que fazer essa semana e nas proximas, organize tudo em sprint do que temos que fazer essa semana, pensando na quantidade de intagrantes que temos e que temos entrega para hoje

> Estou achando poucas tasks, e a visualização no projetcs não especifica qual faz parte daquela sprint ou não

> Tenho acesso agora, implemente essa visualização

> tem muita task que é mais documentação, por exemplo, toda pessoa que realizar uma implementação, ela automaticamente já vai ter que mexer no README e já vai ter que mexer na parte de tipo o que é que ela fez. [...] não precisa ter tanta task de documentação. A gente tem mais tasks de fazer realmente o que precisa ser feito

> verifica se todas as tasks que a gente cadastrou lá dentro do projeto tá alinhado [...] Eu quero bem explicativo mesmo, pra que a pessoa abra a issue e consiga ver o que ela precisa fazer. [...] de acordo com o projeto, de acordo com a documentação, de tudo aquilo que eu te mandei.

**Como foi feito:** a IA leu a issue #16, os prazos de 02/12, 09/12 e 16/12 e os documentos do repositório. Em seguida leu os PDFs do enunciado e as duas documentações técnicas enviadas por Caio. O quadro ganhou o campo Sprint e uma aba por período. As tarefas de implementação foram escritas para dizer o que fazer, o que não fazer e quando a issue acaba. README e CHANGELOG deixaram de ser tarefa solta e passaram a entrar no commit de quem implementa.

### 3.6. Shell do aplicativo Flutter (#4, tarefas #24, #25 e #26)

**Responsável:** Caio Machado.

**Objetivo:** colocar no repositório um app Flutter que compila e abre no emulador Android, com a abertura curta e as quatro abas do protótipo, sem adiantar Firebase, timer ou notificação.

**Ferramenta:** Claude (utilizado como assistente de código com acesso ao repositório local).

**Como os prompts foram montados:** cada pedido seguiu a mesma estrutura: **contexto** (o que já existe), **tarefa** (o que fazer agora), **restrições** (o que não fazer) e **pronto quando** (como conferir). Os pedidos foram feitos em etapas, na ordem das tarefas da issue. Primeiro Caio pediu explicações para entender o que ia construir. Depois pediu o código, uma parte por vez. No fim pediu a revisão do que foi gerado. Cada etapa só começou depois de a anterior rodar.

#### Etapa 1 — Entender antes de codar

**O que eu queria aprender:** como um projeto Flutter se organiza e por que separar por funcionalidade.

> **Contexto:** sou do grupo do PausaAtiva e vou fazer a #4. Nunca organizei um projeto Flutter do zero. O `lib/main.dart` atual é o contador do template e não compila.
>
> **Tarefa:** me explique a diferença entre organizar as pastas por tipo (`screens/`, `widgets/`) e por funcionalidade (`features/timer/`, `features/alongar/`). Explique também o papel de `presentation/`, `domain/` e `data/` dentro de cada funcionalidade e o que o `ProviderScope` do Riverpod faz na raiz do app.
>
> **Restrições:** não escreva código ainda. Use exemplos do próprio PausaAtiva (timer, alongamentos, lembretes, relatório).
>
> **Pronto quando:** eu conseguir dizer em qual pasta fica cada coisa que as próximas issues vão criar.

**O que aprendi:** organizar por funcionalidade deixa cada área do protótipo num lugar só, o que ajuda quando cinco pessoas mexem no código ao mesmo tempo. `domain/` guarda as regras sem depender de tela, `data/` guarda o acesso a banco e armazenamento, e `presentation/` guarda as telas. O `ProviderScope` precisa envolver o app inteiro para qualquer tela conseguir ler um provider.

#### Etapa 2 — Estrutura, Riverpod e minSdk (#24)

> **Contexto:** a #24 pede a árvore `lib/core/theme/` e `lib/features/{timer,alongar,lembretes,relatorio}/`, cada uma com `presentation/`, `domain/` e `data/`.
>
> **Tarefa:** apague o contador do template, crie `main.dart` e `app.dart` com `ProviderScope` na raiz, adicione `flutter_riverpod` ao `pubspec.yaml` e fixe `minSdk = 24` em `android/app/build.gradle.kts`. Me passe também os comandos para eu rodar e conferir.
>
> **Restrições:** não instale Firebase, Hive, GoRouter nem notificação, porque são de outras issues. Não desenhe as abas ainda, isso é a #25.
>
> **Pronto quando:** `flutter analyze` não acusar erro e o app abrir sem o contador.

**O que aprendi:** o `minSdk` fica no Gradle do Android, não no `pubspec`. Instalar só o que a issue pede evita conflito de versão quando outra pessoa adicionar o Firebase na #5.

#### Etapa 3 — Quatro abas, tema e acessibilidade (#25)

> **Contexto:** o protótipo de alta fidelidade tem quatro abas: Timer, Alongar, Lembretes e Relatório. A documentação técnica sugere a paleta `#176B73`, `#0F4C5C`, `#42A579`, fundo `#F5F7F8` e texto `#17252A`.
>
> **Tarefa:** crie as quatro telas vazias dentro de `features/<funcionalidade>/presentation/` e uma navegação que use barra inferior abaixo de 600 de largura e barra lateral a partir disso. Monte o tema com a paleta acima. Na aba Timer, mostre o texto "Pronto para iniciar" e deixe os textos "Em andamento" e "Pausado" prontos num enum, para a #38.
>
> **Restrições:** o estado do timer não pode depender só de cor. Sem largura fixa de 390. O histórico de pausas não é a quinta aba. Alvos de toque confortáveis e rótulo para leitor de tela em cada aba.
>
> **Pronto quando:** eu trocar de aba no emulador e o leitor de tela anunciar o nome de cada uma.

**O que aprendi:** `NavigationBar` e `NavigationRail` recebem os mesmos destinos, então basta uma lista e uma verificação de largura com `MediaQuery`. O rótulo da aba já é anunciado pelo leitor de tela, então envolver o ícone num `Semantics` extra faz o nome ser lido duas vezes. Guardar os textos do timer num `enum` no `domain/` deixa a regra fora da tela.

#### Etapa 4 — Abertura curta e teste (#26)

> **Contexto:** a #26 pede uma abertura com "PausaAtiva" e "Pausas da sua jornada", com menos de um segundo, antes das abas.
>
> **Tarefa:** crie a tela de abertura que segue sozinha para as abas e troque o teste do template por um teste que confira a abertura, os rótulos das quatro abas e o texto "Pronto para iniciar".
>
> **Restrições:** sem as três animações do preload do protótipo, sem vídeo e sem asset de alongamento.
>
> **Pronto quando:** `flutter test` passar e `flutter run` mostrar a abertura e depois as abas.

**O que aprendi:** antes de navegar depois de um `Future.delayed` é preciso checar `mounted`, senão o app quebra se a tela já tiver saído. No teste, `tester.pump(Duration)` avança o relógio falso até o fim da abertura, e `ensureSemantics()` permite procurar as abas pelo rótulo que o leitor de tela lê.

#### Etapa 5 — Revisão do que a IA gerou

> **Contexto:** o código das etapas 2 a 4 foi gerado pela IA.
>
> **Tarefa:** compare o código com o texto das issues #24, #25 e #26 e liste o que está diferente do pedido: pastas, cores, textos e acessibilidade. Explique cada erro do `flutter analyze` antes de corrigir.
>
> **Restrições:** onde a documentação técnica discorda da issue, vale a issue.
>
> **Pronto quando:** `flutter analyze` e `flutter test` passarem sem erro e cada item das três issues estiver atendido.

**O que aprendi:** não aceitar o código só porque parece certo. Os erros encontrados nessa revisão e as correções estão na seção 4.

### 3.7. Leitura do estudo de caso para a decisão de escopo (#1)

**Responsável:** Caio Machado.

**Objetivo:** ler o estudo de caso e comparar com a proposta de escopo de `docs/decisao-escopo-unidade-ii.md` antes de votar na #1.

**Ferramenta:** assistente de código com acesso ao repositório local.

**Como foi usada:** a IA ajudou a ler e comparar o estudo de caso (seções 2.2 e 2.6) com a proposta de escopo, e apontou que a meta semanal e o comportamento dos lembretes fora do expediente não têm campo no modelo. A IA também redigiu o rascunho do comentário que Caio publicou na #1. A decisão foi do grupo.

### 3.8. Domínio, dados e tela do guia de alongamentos (#30, etapas A e B)

**Responsável:** Caio Machado.

**Objetivo:** criar o conteúdo dos quatro alongamentos sentados, separá-lo em camadas, seguindo a organização por funcionalidade (`domain/` e `data/`), e mostrá-lo na aba Alongar (`presentation/`).

**Ferramenta:** assistente de código com acesso ao repositório local.

**Como foi feito:** Caio escreveu a classe `Alongamento` e a primeira entrada da lista, a partir do texto da issue #30, e rodou `flutter analyze` e `dart format`. A IA apontou que a lista ainda estava incompleta, que a entidade importava o Flutter (`IconData`) dentro de `domain/`, e escreveu a versão final dos dois arquivos: `domain/alongamento.dart` (entidade e `enum Ilustracao`, em Dart puro) e `data/alongamentos_estaticos.dart` (os quatro movimentos). Os textos dos passos vêm do protótipo, descrito na issue #10. A IA explicou por que o conteúdo fica em `data/` e a decisão de qual desenho usar fica na tela. Caio decidiu remover as plataformas fora do escopo (PR #72) e conferiu cada etapa antes de seguir. A tela da aba (etapa B), `presentation/alongar_screen.dart`, foi escrita pela IA a pedido de Caio: uma lista com um cartão por alongamento, que lê `alongamentosEstaticos` e traduz o `enum Ilustracao` em ícones do Material (provisórios). Caio não escreveu esse arquivo. Ele estudou o código com a explicação da IA (árvore de widgets, `StatelessWidget`, `Row`, `Column`, `Expanded` e o papel de cada camada), rodou o app no simulador do iPhone 17 e testou que mudar um texto em `data/` altera a tela sem mexer em `presentation/`.

**Erro identificado e correção:** a primeira versão colocava `IconData` na entidade, o que acoplava o domínio ao Flutter, e a lista ficou com o item de exemplo da IA, com `'...'` nos textos, que o `flutter analyze` não acusa. Foi corrigido trocando o ícone por um `enum` e conferindo o número de itens e a ausência de textos provisórios.

### 3.9. Ciclo offline do aplicativo: jornada, timer, alongamento, histórico, relatório e PDF (#31, #32, #36, #38 a #41, #44, #45, #51 e #52)

**Responsável:** Caio Machado.

**Objetivo:** adiantar, em 01/12/2026, as tarefas do ciclo que funcionam sem internet, depois que o grupo soube que a entrega seria antecipada.

**Ferramenta:** Claude (assistente de código com acesso ao repositório local).

**Supervisão de Caio Machado:** o trabalho desta etapa foi feito sob a supervisão de Caio, do começo ao fim, e nada foi publicado sem a aprovação dele:

1. Caio definiu o que fazer: adiantar o aplicativo inteiro, seguindo os padrões já usados no repositório (pastas por funcionalidade, Riverpod, regras e textos das issues).
2. Caio decidiu a ordem: primeiro o ciclo que funciona sem internet; depois o Firebase, a notificação e o executável.
3. Caio fez o login na conta Firebase e autorizou a criação do projeto `pausaativa-unit`.
4. Caio autorizou cada envio ao GitHub, aprovou e fez o merge dos PRs #74, #75, #76 e #77, e autorizou a publicação da versão `v1.0.0`.
5. Caio declara que acompanhou e leu o código à medida que ele era escrito.
6. Caio pediu que as limitações ficassem registradas, em vez de dar como pronto o que não foi testado.

**Papel da IA:** escrever o código de cada issue a partir do texto dela, configurar o Firebase pelo terminal e rodar a conferência automática (`flutter analyze`, `flutter test` e o build no simulador do iPhone).

**Próxima etapa de Caio:** conferir o app no emulador antes da apresentação. O resultado entra nesta seção.

**Decisões técnicas registradas:** `SharedPreferences` para a jornada, a contagem, o histórico e a meta; contagem guardada como horário previsto da pausa, e não num `Timer.periodic`, para sobreviver ao fechamento do app; o fato "pausa concluída" emitido só pelo botão Concluir pausa; relatório sem porcentagem enquanto a pessoa não define meta; PDF gerado no aparelho com `pdf` e `printing`.

**Segunda parte, Firebase e notificação:** com o login de Caio na conta Firebase, a IA criou o projeto `pausaativa-unit`, registrou os apps, rodou o `flutterfire configure`, publicou as regras e escreveu o código de conta, espelho no Firestore, sincronização e notificação local (#28, #29, #33 a #35, #37, #42, #43, #47 a #50, #54). Verificado com `flutter analyze`, `flutter test test/widget_test.dart` e o ensaio de ponta a ponta no simulador do iPhone (`integration_test/ciclo_test.dart`). O APK Android é compilado pelo GitHub Actions, porque a máquina usada não tem o Android SDK.

**Erros identificados e correções:**

- O ensaio de ponta a ponta mostrou que uma conta nova pulava a configuração da jornada: a sincronização subia a jornada padrão antes de o app conferir a nuvem. A sincronização passou a começar depois de preparar a conta e só sobe a jornada configurada pela pessoa.
- O primeiro build do APK no GitHub falhou porque `flutter_local_notifications` exige compilar com o Android SDK 37. O `compileSdk` foi para 37.
- O próprio ensaio tocava no título "Criar conta" da barra superior, e não no botão. Foi corrigido para tocar no botão.
- O teste da abertura usava `pumpAndSettle`, que nunca termina com o relógio de um segundo da tela do timer, e o `PausaAtivaRoot` passou a exigir a `SharedPreferences`. O teste foi ajustado para avançar o tempo com `pump` e abrir a `SharedPreferences` com valores de teste.

**Pontos centrais do código:** `contagem.dart` (contagem persistida), `sequencia_screen.dart` (concluir pausa) e `resumo_semana.dart` (semana de segunda a domingo). A conferência no simulador segue o roteiro da #46.

## 4. Erros identificados e soluções adotadas

Durante a utilização da Inteligência Artificial, foram identificadas inconsistências nos diagramas gerados. O principal problema ocorreu porque a IA interpretou inicialmente o projeto considerando apenas o escopo do MVP, deixando de contemplar toda a estrutura planejada para o PausaAtiva.

| Material | Erro identificado | Solução adotada pelo grupo |
|---|---|---|
| Diagrama de Caso de Uso | A IA interpretou o projeto considerando apenas o escopo inicial do MVP, deixando de representar funcionalidades importantes, como autenticação e outras interações previstas nos requisitos. | O grupo revisou o escopo fornecido à IA, detalhou as funcionalidades e os atores do sistema e solicitou a atualização do diagrama para contemplar a proposta completa do PausaAtiva. |
| Diagrama de Classes | A primeira representação não contemplava completamente a estrutura planejada para o sistema, pois também considerava uma visão limitada ao MVP, deixando de incluir elementos importantes relacionados às funcionalidades e à organização do aplicativo. | O grupo complementou as informações fornecidas à IA e revisou as classes, atributos e relacionamentos para que representassem melhor a estrutura completa do projeto. |
| Modelo do Banco de Dados Firebase | Não foram identificados problemas relevantes na estrutura gerada. | O grupo realizou a conferência do modelo e verificou sua coerência com as necessidades e funcionalidades previstas para o aplicativo. |
| Modelo do Banco de Dados — Firestore e Dart | Não foram identificados problemas relevantes na correspondência entre a estrutura do Firestore e as classes Dart. | O grupo revisou a representação e verificou a consistência entre os campos, tipos de dados e classes correspondentes. |
| Quadro e sprints da Unidade II | A primeira organização misturou tarefas de README e CHANGELOG com o trabalho de implementação, e a issue pai do Flutter sumiu do filtro da sprint de hoje. Os PDFs técnicos também divergiam do repositório: um pedia Firebase Cloud Messaging para a pausa, outro sugeria adiar em 5 minutos e incluir o passo de levantar e caminhar. | Caio comparou o quadro com o plano do grupo. As tarefas que só pediam README ou CHANGELOG foram encerradas, porque esse registro entra no commit de quem implementa. A issue do Flutter voltou para a aba de 11/11. Nas issues de implementação, a regra escrita do repositório ficou explícita: notificação local, adiamento de 10 minutos e quatro alongamentos sentados. |
| Shell do aplicativo Flutter (#4) | O código gerado pela IA não compilava: `imort` no lugar de `import` em `shell_screen.dart`, `const` sobre um valor de enum (`TimerStatus.pronto.rotulo`) em `timer_screen.dart`, e o teste do contador do template ainda apontava para `MyApp`. As telas também ficaram em `lib/screens/`, e não nas pastas por funcionalidade pedidas na #24, e o tema usava cores diferentes das da documentação técnica. | Caio rodou `flutter analyze` e `flutter test`, corrigiu a digitação e o `const`, reescreveu o teste para a abertura e as quatro abas, moveu as telas para `lib/features/<funcionalidade>/presentation/` e trocou as cores pela paleta da documentação. O `Semantics` extra em volta dos ícones das abas foi retirado, porque o rótulo da própria aba já é anunciado. |

## 5. Processo de validação

Após a geração dos materiais, o grupo realizou a revisão das informações considerando:

- Coerência com os requisitos funcionais e não funcionais do PausaAtiva.
- Compatibilidade entre os diagramas e a proposta completa do aplicativo.
- Consistência entre as classes Dart e a estrutura planejada no Firestore.
- Identificação de informações duplicadas, relacionamentos incorretos ou elementos desnecessários.
- Clareza e padronização das representações.
- No código, `flutter analyze` sem avisos, `flutter test` passando e cada item do "pronto quando" das issues conferido no emulador.

As inconsistências identificadas nos diagramas foram analisadas e corrigidas pelo grupo antes da inclusão dos materiais na documentação do projeto.

## 6. Considerações finais

A utilização da Inteligência Artificial contribuiu para agilizar a elaboração e a organização dos diagramas, dos modelos e do quadro da Unidade II do PausaAtiva, e serviu de apoio ao aprendizado na primeira implementação em Flutter: cada trecho de código foi pedido depois de uma explicação e conferido antes de entrar no repositório. Entretanto, os resultados não foram considerados definitivos sem revisão.

O grupo manteve a responsabilidade pela análise crítica, validação das informações e realização dos ajustes necessários, garantindo que os materiais estivessem alinhados à proposta e aos requisitos do aplicativo.
