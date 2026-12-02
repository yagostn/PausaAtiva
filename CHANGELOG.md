# CHANGELOG — PausaAtiva

Registro das mudanças relevantes do projeto PausaAtiva.

## [Não lançado] — 01/12/2026

### Adicionado
- `docs/decisao-escopo-unidade-ii.md`: proposta do **Caminho A** para a Unidade II, com escopo do trabalhador, modelo único de dados (conta, configurações e pausas) e persistência offline-first. A deliberação final depende de consenso do grupo e registro em ATA.
- `pubspec.yaml`, `analysis_options.yaml`, `android/`, `ios/`, `linux/`, `macos/`, `web/`, `windows/`: projeto Flutter no repositório, com `flutter_riverpod` e `ProviderScope` na raiz. Firebase, Hive, GoRouter e notificação ficam para as issues seguintes. — *Caio Machado, issue #24*.
- `lib/features/{timer,alongar,lembretes,relatorio}/`: pastas por funcionalidade, cada uma com `presentation/`, `domain/` e `data/`, com os nomes das quatro áreas do protótipo. — *Caio Machado, issue #24*.
- `lib/shell/`: abertura com o nome PausaAtiva e a frase "Pausas da sua jornada" (900 ms) e as quatro abas Timer, Alongar, Lembretes e Relatório, com barra inferior abaixo de 600 de largura e lateral a partir dela. — *Caio Machado, issues #25 e #26*.
- `lib/features/timer/domain/timer_status.dart`: textos "Pronto para iniciar", "Em andamento" e "Pausado", para o estado do timer não depender só de cor. Só o primeiro aparece por enquanto. — *Caio Machado, issue #25*.
- `lib/core/theme/app_theme.dart`: tema sóbrio em azul e verde, com a paleta da documentação técnica (`#176B73`, `#0F4C5C`, `#42A579`, fundo `#F5F7F8`, texto `#17252A`) e alvos de toque ampliados. — *Caio Machado, issue #25*.
- `AGENTS.md`, `.githooks/commit-msg` e `.github/workflows/sem-atribuicao-ia.yml`: regra de que commits e PRs não citam a ferramenta de IA ou o agente usado, com hook local e verificação no PR. O uso de IA fica registrado só em `docs/uso-de-ia.md`. — *Caio Machado*.
- `lib/features/alongar/`: entidade `Alongamento` e `enum Ilustracao` em `domain/` (Dart puro), lista `alongamentosEstaticos` com os quatro movimentos sentados em `data/` e tela da aba Alongar em `presentation/`, com um cartão por movimento e ícones provisórios do Material. — *Caio Machado, issue #30*.
- `docs/uso-de-ia.md`: seção 3.8 com o registro do uso de IA na #30, incluindo que a tela da aba foi escrita pela IA e estudada e testada por Caio. A declaração da Portaria passa a citar as seções 3.5 a 3.8 para o Claude. — *Caio Machado, issue #30*.
- `test/widget_test.dart`: teste que confere a abertura, os rótulos de leitor de tela das quatro abas e o texto "Pronto para iniciar". — *Caio Machado, issue #26*.

- `docs/uso-de-ia.md`: seção 3.9 passa a registrar a supervisão de Caio Machado nesta etapa (decisões de escopo e ordem, login no Firebase, leitura do código durante a escrita, aprovação de cada envio e merge dos PRs #74 a #77). — *Caio Machado*.
- Firebase no projeto `pausaativa-unit`: `firebase_core`, `firebase_auth` e `cloud_firestore`, com um único ponto de inicialização no `main`, `firebase_options.dart`, `google-services.json` e `GoogleService-Info.plist` (arquivos de cliente, sem chave de serviço). Login por e-mail e senha ligado e banco do Firestore em `southamerica-east1`. — *Caio Machado, issue #28*.
- `firestore.rules` e `firebase.json`: regras do Caminho A publicadas. Só a pessoa autenticada lê e escreve `users/{uid}`, a configuração e as pausas; pausa não se edita. — *Caio Machado, issue #29*.
- `lib/features/conta/`: login, cadastro com aceite dos termos, recuperação de senha, perfil com sair e excluir a conta (apaga Authentication, Firestore e a cópia local). Mensagens de falha sem culpar a pessoa. — *Caio Machado, issues #33, #34, #35, #49 e #50*.
- `lib/core/nuvem/nuvem.dart` e `lib/features/conta/data/sincronizacao.dart`: jornada e pausas espelhadas no Firestore da conta e reenviadas quando a rede volta (`connectivity_plus`), com ID estável por pausa. O timer não espera a nuvem. — *Caio Machado, issues #37, #44 e #54*.
- `lib/features/lembretes/data/notificacoes.dart`: notificação local com `flutter_local_notifications` e `timezone`, agendada no aparelho, só no expediente e nos dias ativos, silenciosa por padrão; ações Alongar, Adiar 10 min (uma vez) e Dispensar. Ajustes no `AndroidManifest.xml`, `build.gradle.kts` (desugaring) e `AppDelegate.swift`. — *Caio Machado, issues #42, #43, #47 e #48*.
- `integration_test/ciclo_test.dart`: ensaio do ciclo da #46 no simulador, com Firebase real: cadastro, configuração da jornada, timer, alongar e concluir, relatório, histórico, documentos no Firestore, exclusão da conta e bloqueio do login depois dela. Passa no simulador do iPhone. — *Caio Machado, issue #46*.
- `.github/workflows/apk.yml`: compila o APK Android no GitHub e o anexa à Release quando uma tag `v*` é publicada. — *Caio Machado*.
- `docs/fluxo-navegacao.md`: fluxo de navegação real do app, com diagrama, passo a passo e o que o protótipo desenhou e o app não faz de propósito. — *Caio Machado, issue #14*.
- `lib/core/storage/prefs.dart` e `lib/main.dart`: a `SharedPreferences` abre antes do `runApp` e fica disponível para todas as funcionalidades, sem depender de rede. Dependência `shared_preferences`. — *Caio Machado, issue #36*.
- `lib/features/lembretes/`: entidade `Jornada` (intervalo 30, 45, 60 ou 90 min; pausa de 1, 2 ou 3 min; silencioso, vibração suave ou som discreto; expediente e dias ativos) e aba Lembretes, que grava ao tocar no chip. Sem botão de apagar; "Voltar ao padrão" é uma atualização. — *Caio Machado, issue #36*.
- `lib/features/alongar/presentation/sequencia_screen.dart`: countdown por passo, proporcional ao conteúdo e escalado para a duração configurada (soma até 3 min), e o botão Concluir pausa, que pode ser usado no meio e é o único gesto que registra a pausa, com duração real e rótulo "Alongamento". Próximo e Pular etapa não gravam nada. — *Caio Machado, issues #31 e #32*.
- `lib/features/timer/`: contagem grande com os estados "Pronto para iniciar", "Em andamento" e "Pausado"; Iniciar, Pausar, Retomar e Encerrar (sem gravar pausa); horário previsto da pausa salvo no aparelho, para a contagem continuar depois de fechar o app; dica de postura em rotação e botão "Testar lembrete em 10 s", que não grava pausa. — *Caio Machado, issues #38, #39, #40 e #41*.
- `lib/features/historico/`: registro local só da pausa concluída (instante, duração e rótulo), sem editar nem apagar, e a tela "Histórico de pausas" agrupada em Hoje, Ontem e dias anteriores, aberta pelo Relatório. — *Caio Machado, issues #44 e #45*.
- `lib/features/relatorio/`: relatório da semana corrente com quantidade, tempo total e barras de segunda a domingo; meta semanal opcional definida pela pessoa; exportação em PDF no aparelho com `pdf` e `printing`, pelo compartilhamento do sistema. Sem cartão de RH (Caminho A). — *Caio Machado, issues #51 e #52*.
- `docs/uso-de-ia.md`: seção 3.9 com o registro do uso de IA nessas issues e o que ficou de fora. — *Caio Machado*.

### Corrigido
- `lib/shell/auth_gate.dart` e `lib/features/conta/data/sincronizacao.dart`: conta nova pulava a configuração da jornada, porque a sincronização subia a jornada padrão antes de o app conferir a nuvem. A sincronização agora começa depois de preparar a conta e só sobe a jornada que a pessoa configurou. — *Caio Machado, issue #46*.
- `android/app/build.gradle.kts`, `android/settings.gradle.kts` e `android/gradle.properties`: o Android compila com o SDK 37 e o Android Gradle Plugin 9.1.1, exigidos por `flutter_local_notifications` e `androidx.core`. — *Caio Machado, issue #42*.

### Alterado
- `README.md`: inclusão do link da proposta, de seu status pendente e do novo arquivo na árvore de documentação. – *Yago Santana (@yagostn)*.
- `android/app/build.gradle.kts`: `minSdk` fixado em 24 (Android 7.0). — *Caio Machado, issue #24*.
- `README.md`: inclusão da Atividade 06, da responsabilidade de Caio Machado, das instruções para rodar o app e de `lib/`, `test/`, `pubspec.yaml` e `android/` na estrutura do repositório. — *Caio Machado, issue #26*.
- `README.md`: a Atividade 06 passa a reunir a sprint 1 da Unidade II, com a responsabilidade de Antonio Henrique (#22), Caio Machado (#4 e #56), João Pedro Oliveira (#14) e Yago Santana (#20). A proposta de escopo do Yago sai da seção solta no fim do arquivo e entra nessa atividade. Na Atividade 03, o Antonio aparece como autor dos RF13 a RF20. — *Caio Machado*.
- `CHANGELOG.md`: a entrada da 0.8.0 sobre `docs/uso-de-ia.md` volta a citar Caio Machado como autor (commit dc09aba, PR #57). A autoria tinha mudado na resolução de um conflito. — *Caio Machado*.
- `docs/uso-de-ia.md`: seção 3.6 com os prompts da #4 em etapas (entender, implementar e revisar), o que foi aprendido em cada uma e os erros corrigidos no código gerado. — *Caio Machado, issue #4*.
- `docs/uso-de-ia.md`: declaração de uso de IA conforme a Portaria CNPq nº 2.664/2026, especificando o uso de ChatGPT (diagramas e modelos 3.1 a 3.4), Claude (sprints e shell Flutter 3.5 e 3.6), Codex, Gemini e Copilot. — *João Vitor*.
- `README.md`: atualização da árvore da estrutura do repositório com a remoção das pastas de regras de automação. — *João Vitor*.
- `README.md`: inclusão das entregas e da responsabilidade de João Vitor na Atividade 06 (estrutura de pastas e declaração sobre o uso de IA conforme a Portaria CNPq nº 2.664/2026). — *João Vitor*.
- `docs/decisao-escopo-unidade-ii.md` e `README.md`: status do Caminho A passa de proposta para aprovado em 18/11/2026, por decisão de Caio Machado como líder do grupo, e a #13 fica fora do escopo. — *Caio Machado, issue #1*.
- `docs/uso-de-ia.md`: seção 3.7 com o registro do uso de IA na leitura do estudo de caso e na comparação com a proposta de escopo, antes do voto na #1. A declaração da Portaria passa a citar a seção 3.7 para o Claude. — *Caio Machado, issue #1*.

### Removido
- Contador do template do `flutter create`, que impedia o `lib/main.dart` de compilar. — *Caio Machado, issue #24*.
- `AGENTS.md`, `.githooks/` e `.github/workflows/sem-atribuicao-ia.yml`: remoção dos arquivos de regras de contribuição e verificação de automação. — *João Vitor*.

## [0.8.0] — 11/11/2026

### Adicionado
- `docs/requisitos.md`: especificação dos requisitos funcionais RF13 a RF20, contemplando registro de pausas, histórico, relatório semanal sem frases de culpa, exportação em PDF local, operação offline-first, sincronização em nuvem, ações rápidas e persistência do cronômetro. – *Antonio Henrique*
- `docs/uso-de-ia.md`: registro de como a IA foi usada para organizar o quadro, as sprints até 16/12 e o texto das issues da Unidade II, com os prompts, o erro de misturar documentação de commit com implementação e a correção feita. — *Caio Machado*

### Alterado
- `README.md`: atualização do resumo da Atividade 03 registrando a cobertura completa de RF01 a RF20. – *Antonio Henrique*
- `README.md`: a seção de uso de Inteligência Artificial passa a citar também a organização das sprints e das issues.

## [0.7.0] — 04/11/2026

### Adicionado
- `docs/uso-de-ia.md`: criação de documento para registrar a utilização de Inteligência Artificial na elaboração dos diagramas e modelos do PausaAtiva, incluindo os prompts utilizados, os erros identificados e as soluções adotadas pelo grupo. — *João Vitor*

### Alterado
- `README.md`: inclusão de uma seção dedicada à documentação sobre o uso de Inteligência Artificial, com link para o arquivo `docs/uso-de-ia.md`.
- `README.md`: atualização da estrutura do repositório para incluir o novo documento.

## [0.6.0] — 04/11/2026

### Adicionado
- `docs/DiagramaCasoDeUso.pdf`: inclusão do diagrama de caso de uso do PausaAtiva. — *João Vitor*
- `docs/DiagramaDeClasse.pdf`: inclusão do diagrama de classes do projeto. — *João Vitor*
- `docs/ModeloBancoDeDadosFirebase.png`: inclusão da representação visual do modelo do banco de dados Firebase. — *João Vitor*
- `docs/ModeloBancoDeDadosFirestoreEDart.png`: inclusão do modelo relacionando a estrutura do Firestore às classes Dart. — *João Vitor*

### Alterado
- `README.md`: atualização da documentação para incluir os novos diagramas e seus respectivos links.
- `README.md`: atualização da estrutura do repositório para refletir os novos arquivos presentes na pasta `docs/`.

## [0.5.0] — 23/09/2026

### Adicionado
- `docs/prototipo-baixa-fidelidade.pdf`: protótipo de baixa fidelidade do PausaAtiva, em escala de cinza, com login, configuração da jornada, timer e lembrete discreto. A versão editável está no [Figma](https://www.figma.com/design/MJnlkIWOGdclrMMe4bS1tb) — *Caio Machado*
- `docs/prototipo-baixa-fidelidade.pdf`: protótipo de baixa fidelidade do PausaAtiva, em escala de cinza, com alongamentos, histórico de pausas e relatório — *João Vitor*
- `docs/prototipoAltaFidelidade.pdf`: contendo o protótipo de alta fidelidade do aplicativo PausaAtiva. A versão editável está no [Figma](https://www.figma.com/design/HNelFDm3qMNY9oqZkBX4gE/PausaAtiva---MVP?m=auto&t=MefqKc5xkhktOjn1-1) — *Yago, Antonio, João Pedro*
- `docs/apresentacaoFinalUnidade1.pdf`: Adicionado o arquivo contendo a apresentação final da Unidade 1.

### Alterado
- `README.md`: inclusão da Atividade 04, do link do protótipo em PDF e da responsabilidade de Caio Machado, João Vitor, Antonio, Yago, João Pedro.
- `README.md`: atualização da estrutura do repositório para incluir o protótipo e listar os arquivos que estão em `docs/`.
- Entrega do protótipo ajustada para PDF, formato pedido na atividade, no lugar de PNG e SVG.

## [0.4.0] — 16/09/2026

### Adicionado
- `docs/requisitos.md`: criação do documento de requisitos e inclusão do tópico **2.1 Funcionalidades**, com oito funcionalidades principais descritas por nome, descrição, necessidade do usuário atendida e justificativa — *João Pedro Oliveira*
- `docs/requisitos.md`: inclusão do tópico 2.2 Requisitos funcionais, com 18 requisitos funcionais numerados de RF01 a RF18, contemplando cadastro, login, timer, configuração de pausas, lembretes discretos, guia e cronômetro de alongamentos, dicas ergonômicas, histórico, relatório semanal, exportação em PDF, funcionamento offline e sincronização com Firebase — *Yago Santana*.
- `docs/requisitos.md`: inclusão do tópico **2.3 Requisitos não funcionais**, contemplando usabilidade, acessibilidade, segurança/LGPD, modo offline, discreção e compatibilidade com Android 7.0+ – *Antonio Henrique*
- `docs/requisitos.md`: inclusão do tópico **2.4 CRUD**, identificando o que precisa ser criado, consultado, atualizado ou excluído em conta, configurações de pausa, histórico, relatório/PDF e conteúdo estático, com justificativa das operações que não se aplicam — *Caio Machado*
- `docs/requisitos.md`: inclusão do tópico 2.5 Priorização das Funcionalidades, classificando as oito funcionalidades principais do aplicativo em essenciais, importantes e secundárias, de acordo com sua relevância para a proposta principal e o valor agregado ao usuário — *João Vitor*.

### Alterado
- `README.md`: inclusão da Atividade 03, do link para o documento de requisitos e da responsabilidade de João Pedro Oliveira pelo tópico 2.1.
- `README.md`: atualização da estrutura do repositório para refletir os documentos existentes.
- `README.md`: registro da responsabilidade de Yago Santana pelo tópico 2.2 da Atividade 03 e resumo do escopo dos requisitos funcionais documentados.
- `README.md`: registro da responsabilidade de Caio Machado pelo tópico 2.4 da Atividade 03 e resumo do escopo do CRUD documentado.
- `README.md`: registro da responsabilidade de João Vitor pelo tópico 2.5 da Atividade 03 e inclusão do resumo da classificação e priorização das funcionalidades documentadas.

## [0.3.0] — 09/09/2026

### Adicionado
- `docs/pesquisa.md`: pesquisa de fundamentação com informações sobre sedentarismo ocupacional, necessidades e dificuldades dos usuários, dados sobre LER/DORT e impacto cognitivo das micropausas. Inclui 3 fontes confiáveis (OMS, Ministério da Saúde, Harvard Health) e 3 descobertas com influência direta no projeto — *Antonio Henrique*
- `docs/benchmark.md`: análise comparativa de 3 soluções existentes (Stretchly, Stand Up! e Moova), com funcionalidades, pontos positivos e negativos, aspectos de interface/experiência, o que pode ser aproveitado ou melhorado em cada solução, conclusão com 6 diferenciais do PausaAtiva e seção de fontes consultadas com links — *Caio Machado*
- `docs/personas.md`: criação de 2 personas principais do PausaAtiva, Lucas Almeida (desenvolvedor em home office) e Mariana Souza (assistente administrativa em escritório compartilhado), contemplando perfil/contexto, objetivos, necessidades, dores, comportamentos e relação com o aplicativo. Lucas foi definido como persona prioritária por representar de forma mais completa o fluxo e as funcionalidades centrais do MVP — *Yago Santana*
- `docs/pesquisa.md`: Levantamento de dados sobre sedentarismo e ergonomia no ambiente de trabalho, mapeamento de dores e necessidades dos usuários, seleção de fontes confiáveis e definição das 3 principais descobertas que fundamentam o projeto. — *Antonio Henrique*
- `docs/apresentacao.pdf`: criação da apresentação do projeto, reunindo uma descoberta da pesquisa sobre a importância de micropausas, a análise da solução Moova (anteriormente StretchMinder) no benchmark, a persona prioritária Lucas Almeida e a principal necessidade que o aplicativo deverá atender — *João Vitor*

### Alterado
- `docs/benchmark.md`: Solução 3 substituída de WorkRave (desktop) por Moova/StretchMinder (Android e iOS), tornando a análise mais aderente ao contexto de aplicação mobile do projeto — *Caio Machado*
- `docs/benchmark.md`: links das fontes consultadas adicionados em cada solução e organizados em seção dedicada ao final do documento — *Caio Machado*
- `docs/personas.md`: definição de Lucas Almeida como persona prioritária e refinamento das necessidades do MVP a partir dos dois contextos de uso analisados — home office e escritório compartilhado — destacando requisitos de lembretes discretos, pausas configuráveis, privacidade, funcionamento em segundo plano e acompanhamento do histórico — *Yago Santana*

## [0.2.0] — 03/09/2026

### Adicionado
- `docs/estudo-de-caso.md`: tópico **2.4 Objetivo e proposta de valor**, exigido pela Atividade 01 e ausente na versão anterior.
- `docs/estudo-de-caso.md`: subtópico **Tom da experiência do usuário** em 2.5.
- `docs/estudo-de-caso.md`: condições de contexto **dispositivo, iluminação e ausência de urgência** em 2.3.
- `docs/estudo-de-caso.md`: restrições de **número de interações, tamanho do aplicativo e acessibilidade** em 2.7.
- `docs/estudo-de-caso.md`: análise do conflito entre **notificação push (FCM) e funcionamento offline** em 2.7.

### Alterado
- `docs/estudo-de-caso.md`: o antigo tópico "2.4 Funcionalidades" duplicava o 2.6; sua análise foi incorporada ao 2.6 como "Leitura das funcionalidades".
- `docs/estudo-de-caso.md`: níveis de título padronizados entre os tópicos 2.1 e 2.8.
- `README.md`: perfis do GitHub convertidos em links (antes renderizavam em itálico).

## [0.1.0] — 02/09/2026

### Adicionado
- Estrutura inicial do repositório do projeto PausaAtiva.
- `README.md` com nome do projeto, integrantes, turma, descrição e responsabilidade de cada integrante na Atividade 01.
- `CHANGELOG.md` para registro das mudanças do projeto.
- `docs/estudo-de-caso.md` com a análise inicial do estudo de caso, contemplando:
  - 2.1 Problema, relevância e necessidade central — *Caio Machado*
  - 2.2 Público e usuários — *Caio Machado*
  - 2.3 Contexto de uso — *Yago Santana*
  - 2.4 Objetivo e proposta de valor — *Yago Santana*
  - 2.5 Personalidade, identidade e experiência — *João Vitor*
  - 2.6 Funcionalidades e características já definidas — *João Vitor*
  - 2.7 Restrições e condições — *Antonio Henrique*
  - 2.8 Pontos de atenção — *Antonio Henrique*
