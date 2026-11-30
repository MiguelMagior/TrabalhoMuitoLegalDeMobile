# SI700 — Programação para Dispositivos Móveis

Projeto acadêmico da Faculdade de Tecnologia da UNICAMP. Evolua o aplicativo Flutter existente de planejamento, execução e acompanhamento de treinos. O pacote Flutter fica em `si700a/`. Execute os comandos da aplicação nesse diretório. Consulte [o levantamento técnico](docs/project-status.md), [os requisitos](docs/requirements.md), [a arquitetura](docs/architecture.md), [o desenho Firestore](docs/firestore-design.md), [o roadmap](docs/roadmap.md) e [as decisões](docs/decisions/README.md).

## Escopo vigente

As Etapas 01 e 02 foram aprovadas. A Etapa 03 está autorizada. O app Android está registrado no projeto Firebase Spark `si700-workout`. Use esse projeto para as verificações de Auth da Etapa 03. O Firestore padrão da Etapa 04 está no projeto Spark `si700-workout`, região `southamerica-east1`, edição Standard e modo Native. O serviço remoto foi validado com usuários comuns. A validação pelo APK das Etapas 03 e 04 segue pendente. A Etapa 05 está autorizada. A comprovação dos fluxos pelo APK exige dispositivo Android. A Etapa 06 aguarda autorização. Android é a primeira plataforma de referência. O `enunciado_2.pdf` foi lido integralmente. Registre a disponibilidade do vídeo da primeira entrega e confira as promessas quando houver acesso.

## Decisões estabelecidas

- Use Flutter e Dart, com dependências no sentido View → BLoC → Data Provider → Firebase. A View renderiza, recebe interações, navega e mostra estados. O BLoC valida, coordena casos de uso e publica estados. O Data Provider encapsula os SDKs, consultas, gravações, conversão de dados, erros e metadados. Models representam o domínio e dão suporte às três camadas.
- Use Firebase como BaaS no plano Spark. Use Firebase Authentication para identidade, credenciais, sessão e logout. Considere e-mail e senha como método inicial. Restrinja as telas privadas pela sessão e individualize os dados pelo UID. Reserve o Firestore para dados de negócio e, se necessário, de perfil.
- Use Cloud Firestore documental como fonte oficial. Versione as Security Rules com negação por padrão, posse por UID, permissões por operação, validação de tipos e campos e proteção de propriedade. Versione índices adicionais quando necessários. Valide isolamento entre contas e entradas inválidas com o Emulator Suite quando disponível.
- Use cache e sincronização nativos do Firestore. Distinga dados em cache, escritas pendentes e confirmação pelo servidor. Valide logout, troca de conta, reinício e revogação. Preserve operações pendentes e impeça a exposição de dados de outra conta na interface.
- Preserve layouts, cores, fontes, ícones, componentes e navegação. Centralize a configuração visual em arquivo de tema durante a etapa autorizada e mantenha as configurações Firebase em arquivo separado.

## Restrições permanentes

- Não redesenhe telas sem solicitação, não troque a stack, não introduza abstrações desnecessárias e não ignore a divisão em três camadas. Views e BLoCs acessam o Firebase por intermédio de Data Providers.
- Não substitua Firebase Authentication por autenticação proprietária nem Cloud Firestore por outro banco. Não implemente backend, API REST, sincronização própria ou banco local paralelo e não provisione máquinas virtuais.
- Não use regras permissivas nem dependa apenas de validações do cliente. Não armazene senhas, hashes ou tokens no Firestore. Não versione credenciais administrativas, chaves privadas ou material de assinatura. Identifique a configuração pública do SDK separadamente.
- Não habilite faturamento ou serviços pagos sem autorização. Não faça commits ou pushes sem autorização. Preserve alterações locais e evite operações destrutivas.
- Não declare testes executados sem evidência. O Flutter 3.47.9 e Dart 3.13.7 foram verificados com o SDK em uma cópia gravável. Em `si700a/`, use `flutter pub get --enforce-lockfile`, `flutter analyze --no-pub`, `flutter test --no-pub` e `flutter build apk --debug --no-pub`. O executor de testes precisa de socket local. Preserve o lockfile e consulte o [registro dos comandos e resultados](docs/project-status.md#validação-da-etapa-03).

## Desenvolvimento e conclusão

Mantenha o aplicativo único em `si700a/`, com documentação na raiz e em `docs/`. Prefira mudanças incrementais com referências aos requisitos e preserve as referências de assets e os fluxos existentes. Atualize o estado do projeto, a matriz acadêmica e os registros de decisões quando surgirem evidências ou decisões aprovadas. Conclua uma tarefa quando o fluxo normal demonstrar o comportamento esperado, as verificações pertinentes tiverem resultado registrado e as limitações remanescentes estiverem explícitas.
