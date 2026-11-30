# Roadmap SI700

As Etapas 01 e 02 foram aprovadas. O Android está vinculado ao projeto Spark `si700-workout`. A Etapa 03 aguarda validação do fluxo de autenticação em Android. O banco remoto da Etapa 04 foi provisionado e validado com usuários comuns. A execução pelo APK continua pendente. A Etapa 05 está autorizada e suas verificações Android seguem pendentes. A Etapa 06 depende de autorização. Android é a plataforma de referência inicial. Prioridade alta identifica itens que destravam etapas seguintes ou cumprem exigências acadêmicas. Offline é um compromisso arquitetural complementar.

| Etapa | Prioridade e dependência | Trabalho previsto e conclusão verificável |
| --- | --- | --- |
| 01 — Inspeção | Alta, base existente e PDF | Inventário, enunciado integral, matriz, AGENTS, decisões e desenho preliminar documentados. Registrar limitações de ambiente e ausência do vídeo. |
| 02 — Refatoração estrutural | Implementação concluída. Ver estado das validações no [relatório](project-status.md#validação-da-etapa-02). | Registros extraídos primeiro. BLoCs e Providers em memória conectam planejamento, execução e histórico. Tema centralizado, entrada provisória e testes atualizados. |
| 03 — Firebase e Auth | Alta. Implementação FlutterFire local disponível. | Executar o roteiro de validação em Android com o projeto e o método por senha já conferidos. Conferir as contas de teste no Console. Conclusão com duas contas testáveis, sessão restaurada, navegação privada bloqueada para visitante e saída sem voltar à pilha privada. |
| 04 — Firestore | Alta. Banco em São Paulo com regras publicadas e serviço remoto validado. | Executar o fluxo Android e demonstrar no Console os documentos produzidos pelo APK. A integração cobre CRUD de planos, execução, histórico, indicadores e figuras locais. Conclusão com CRUD contextual e recuperação após reinício, consultas compatíveis com regras, contas isoladas e dados da operação visíveis no Firestore. |
| 05 — Offline | Complementar, 04 e dispositivo compatível | Testar cache frio/quente, sessão restaurada, escrita local, rejeição, reconexão, reinício, saída pendente, revogação e troca entre A e B. Conclusão com estados corretos, fila preservada e nenhuma apresentação de dados de outra conta. |
| 06 — Conclusão e entrega | Alta, 04–05 e primeira entrega conferida | Revisar promessas e matriz, corrigir lacunas relevantes, testar fluxos completos, checar cotas. Demonstrar código entre camadas, operações e dados no console e no app. Todos os integrantes presentes no vídeo, com contribuição identificada. Entregar ZIP com código-fonte e gravação no Classroom. |

## Pendências de decisão

- Android é o alvo inicial confirmado. Confirmar a necessidade de iOS, Web ou desktop antes de registrar outros alvos. Conservar as dependências travadas.
- Obter vídeo ou roteiro confiável da primeira entrega e conferir alarme, lembretes, metas, conquistas, métricas, progresso parcial e ofensiva. Os controles do protótipo não bastam para determinar regras de negócio.
- Confirmar papel do descanso, prioridade/seleção de planos em um mesmo dia, semana e fuso, período do gráfico e definição de ofensiva e total. Confirmar escopo da edição de sessões e limites de campos.
- Confirmar quais dados de perfil são editáveis, ilustrações e licenças, uso em dispositivos compartilhados, UX de espera para sair offline e alvos em que a persistência será habilitada. Usar o banco padrão de São Paulo para as validações restantes.
- Decidir sobre App Check apenas após Auth e regras funcionais, conforme alvo. Revalidar versões, configuração nativa e cotas no início da etapa correspondente.

## Roteiro de demonstração

Apresentar finalidade, integrantes e contribuições. Entrar com conta de teste, percorrer as telas e digitar um plano durante a apresentação. Abrir e concluir o treino, recuperar Registros e conferir o resumo. Exibir no console documentos realmente gerados pelo app e mostrar os dados enviados e recebidos. Editar e excluir um item e demonstrar isolamento com outra conta. Mostrar no código View, BLoC e Provider da mesma operação. Demonstrar cache, pendência e confirmação como recurso complementar. Gravar a navegação completa com os integrantes e validar o ZIP antes de enviar pelo Classroom.
