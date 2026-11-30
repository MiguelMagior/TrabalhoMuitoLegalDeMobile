# Decisões arquiteturais

Os registros abaixo consolidam decisões estabelecidas pelo responsável. Os detalhes de implementação em [arquitetura](../architecture.md) e [Firestore](../firestore-design.md) são propostas da Etapa 01.

| Decisão | Contexto e justificativa | Consequências |
| --- | --- | --- |
| View → BLoC → Data Provider | O enunciado exige três camadas. A base Flutter concentra regras e dados nos widgets. | Extrair casos de uso e origem de dados, manter navegação e renderização na View e demonstrar o fluxo na apresentação. |
| Firebase BaaS com SDKs oficiais | O enunciado admite Firestore para internet e armazenamento. O projeto tem escopo acadêmico e já é um app Flutter. | Um único aplicativo, sem backend, API própria ou máquinas virtuais. Configuração externa exige autorização. |
| Firebase Authentication | Login atual só navega. A experiência privada precisa de identidade real. | Credenciais e sessão delegadas ao SDK. O UID individualiza dados. E-mail e senha é a proposta inicial. |
| Firestore documental | Formulário, execução e histórico têm padrões de consulta distintos e dados privados. | Organizar documentos para os acessos reais e usar referência histórica simples. Os detalhes de coleção ainda são propostas. |
| Firestore Security Rules | O cliente fala com o serviço diretamente. | Controlar cada operação no servidor por UID e validar tipos e campos. Testar isolamento e versionar as regras. |
| Cache e sincronização nativos | O SDK já oferece cache, fila e sincronização. | Distinguir cache, pendência e confirmação. Testar transições de sessão e preservar escritas pendentes. Sem banco paralelo ou replicação própria. |
| Spark | O projeto deve permanecer gratuito. | Medir uso, usar Emulator Suite em desenvolvimento e exigir autorização antes de faturamento. Assets locais atendem as imagens sem upload. |
| Preservar a identidade visual | As telas e o estilo já foram trabalhados. | Centralizar visual de forma incremental e reproduzir os padrões nas telas de Auth. Mudanças de layout só por demanda funcional ou acadêmica. |

## Decisões da Etapa 02

| Decisão | Contexto e consequência |
| --- | --- |
| BLoCs com Streams do Dart | A base usava `setState` e não tinha biblioteca de estado. Streams simples e contratos injetáveis mantêm a estrutura pequena. O escopo que cria os objetos também encerra as assinaturas e timers. |
| Fonte em memória por acesso de demonstração | As abas compartilham a mesma origem, inclusive após trocas de página. Sair encerra a área e descarta os dados inseridos. A entrada provisória não autentica, identifica ou autoriza contas. |
| Plano e sessão separados | Salvar plano altera apenas planejamento. Concluir é o ponto de criação da sessão com ID estável, categoria e título históricos. O cronômetro usa `Stopwatch`, pausável, e Timer para atualização visual. |
| Indicadores provisórios | O resumo usa a semana local de domingo a sábado e sessões concluídas. A ofensiva usa dias consecutivos a partir de hoje ou ontem e ignora descanso. A regra e o fuso continuam sujeitos à conferência da primeira entrega. |

## Decisões da Etapa 03

| Decisão | Contexto e consequência |
| --- | --- |
| Sessão orientada por `authStateChanges()` | O gate aguarda o primeiro evento, desmonta todas as rotas privadas quando a sessão muda e cria os BLoCs e dados em memória para a nova identidade. A restauração nativa offline pode preceder a confirmação remota. |
| E-mail e senha com verificação de endereço facultativa | O escopo acadêmico permite entrar após cadastro. O cliente valida os campos e o Firebase aplica a política de senha. O reset usa confirmação neutra. |
| Android em projeto Spark único | O applicationId é `com.si700a.si700a`. O FlutterFire CLI gerou as opções do projeto `si700-workout` em `lib/firebase_options.dart`. O Auth Provider usa esse arquivo e o Android aplica o plugin Google Services. Os projetos das demais plataformas estão preservados e o registro nesses alvos fica pendente. |
| Identidade do Auth e treinos em memória | A composição disponibiliza o UID da sessão. O e-mail real aparece no Perfil. Métricas de exemplo permanecem locais. A autorização dos documentos será aplicada na Etapa 04. |

## Decisões da Etapa 04

| Decisão | Contexto e consequência |
| --- | --- |
| Coleções abaixo do UID | `workoutPlans` e `workoutSessions` isolam consultas e escritas. Regras permitem acesso apenas ao titular e recusam documentos fora desse esquema. |
| Histórico independente do plano | A sessão conserva o ID, o título e a categoria da execução. Alterações e exclusões de planos preservam o histórico. |
| Duas assinaturas compartilhadas | Uma fonte de planos e uma de sessões evitam leituras redundantes entre telas. O custo inicial acompanha o tamanho do histórico de cada conta. |
| Dados reais no Perfil | Identidade vem do Auth e o total vem das sessões. Peso e altura ficam indisponíveis até existir perfil de negócio. |
| Saída aguarda sincronização | A composição suspende novas escritas e aguarda a fila nativa por até quatro segundos. Em caso de espera superior, mantém a sessão e a fila do SDK. |


## Decisões da Etapa 05

| Decisão | Contexto e consequência |
| --- | --- |
| Aceitação local e confirmação remota | O listener pode liberar o fluxo com sincronização pendente. O SDK continua responsável pela fila, confirmação e reconciliação. |
| Preservar a fila na saída | A espera continua limitada a quatro segundos. Após o prazo, a conta e as alterações permanecem no dispositivo. |
| Cache persistente por instalação | A interface é isolada por UID e ciclo de vida da sessão. Arquivos locais e mutações retomadas permanecem sob controle do SDK. |
