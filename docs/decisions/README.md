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
