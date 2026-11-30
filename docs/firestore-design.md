# Cloud Firestore na Etapa 04

O aplicativo Android usa o banco padrão Firestore Native, edição Standard, em `southamerica-east1`, no projeto Spark `si700-workout`. A identidade básica vem do Firebase Authentication. Cada sessão do app assina apenas os caminhos do UID reconhecido pelo SDK.

| Caminho | Campos e tipos | Ciclo de vida |
| --- | --- | --- |
| `users/{uid}/workoutPlans/{planId}` | `name` string (1–80), `category` string (`strength`, `cardio`, `flexibility`), `weekdays` lista de inteiros ISO 1–7 distintos, `steps` lista de 1–12 mapas com `name` (1–80) e `detail` (0–500), `alarmEnabled` bool, `createdAt` e `updatedAt` timestamps. | ID automático. Atualização preserva a data de criação. Excluir remove somente o plano. A preferência de alarme está registrada no plano. Agendamento de notificações aguarda o escopo da primeira entrega. |
| `users/{uid}/workoutSessions/{sessionId}` | `planId` string, `title` string, `category` string, `startedAt` e `endedAt` timestamps, `durationSeconds` int, `completed` bool, `createdAt` e `updatedAt` timestamps. | ID automático reservado ao iniciar o treino e mantido durante tentativas de registrar a conclusão. O vínculo e os dados históricos ficam imutáveis, com edição restrita à conclusão e ao timestamp de atualização. |
| `users/{uid}` | Reservado para eventual perfil de negócio. | As subcoleções funcionam sem documento pai. A Etapa 04 usa a identidade do Auth e exibe peso e altura como indisponíveis. |

Os timestamps de criação e atualização são atribuídos pelo servidor. Os horários de execução vêm do relógio do dispositivo e a duração vem do cronômetro monotônico. O Provider converte `DateTime` para `Timestamp` e o histórico usa a data civil local. Título e categoria são os únicos dados copiados do plano para a sessão. O caminho do titular e a cópia histórica mantêm sessões consultáveis após edição ou exclusão do plano. A escrita de uma sessão admite a conclusão de um plano que já estava aberto quando foi excluído.

## Consultas, índices e consumo

- Uma assinatura lista planos do UID por nome. A View usa a mesma lista na edição e na seleção do treino de hoje.
- Uma assinatura lista sessões do UID por início decrescente. A mesma lista atende ao filtro local por dia, à semana, à ofensiva, à distribuição por categoria e ao total do Perfil. Alterações nas abas e no filtro dispensam consultas adicionais.
- As ordenações usam índices de campo único. `si700a/firestore.indexes.json` desativa a indexação de `steps`, campo usado somente como conteúdo, e declara zero índices compostos.
- O total histórico conserva a semântica do app e exige carregar o histórico daquela conta. O custo inicial cresce com o número de sessões. Para 20 contas com 10 planos e 100 sessões cada, duas aberturas diárias geram cerca de 4.400 leituras iniciais por dia. Atualizações, reconexões e reaberturas acrescentam leituras. Com 1 gravação de plano, 2 sessões, 1 atualização e até 1 exclusão por conta/dia, são cerca de 80 gravações e 20 exclusões/dia. Compare com 50.000 leituras, 20.000 gravações e 20.000 exclusões diárias no Spark. Meça o volume real antes de adotar paginação, agregações ou outros recortes. [Cotas](https://firebase.google.com/docs/firestore/quotas) · [Cobrança](https://firebase.google.com/docs/firestore/pricing)

## Regras, cache e sessão

As regras de `si700a/firestore.rules` só concedem acesso às duas subcoleções quando `request.auth.uid == uid`. Elas rejeitam campos adicionais, protegem o timestamp de criação, limitam dias e etapas, verificam tipos e duração e restringem as mudanças na sessão histórica. Consultas globais e documentos de perfil são negados. A suíte do Emulator Suite e a validação remota confirmaram a recusa de acesso cruzado e anônimo com dois UIDs de teste e um visitante. [Registro da publicação e dos testes](project-status.md#validação-da-etapa-04)

O Provider mantém uma assinatura por coleção com metadados de cache e confirmação. As gravações usam a fila nativa do Firestore e o app indica alterações pendentes. Na saída, o Provider congela novas escritas e aguarda operações em andamento e a fila do SDK. Se a sincronização não concluir em quatro segundos, a tentativa é interrompida, a sessão continua e a interface permite tentar novamente. A transição de autenticação descarta Providers, assinaturas e rotas da conta anterior. O cache e a fila persistente ficam sob responsabilidade do SDK. A Etapa 05 libera as interações após a atualização local do listener, acompanha o reconhecimento do servidor e apresenta rejeições tardias na sessão. A comprovação de reconexão e reinício no SDK Android permanece no [roteiro de validação](android-validation.md).

As três ilustrações PNG em `si700a/assets/workouts/` foram criadas para o app e representam força, cardio e flexibilidade. A listagem as seleciona pela categoria persistida, com rótulo acessível.
