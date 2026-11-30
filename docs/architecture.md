# Arquitetura da aplicação

O [estado do projeto](project-status.md) descreve as implementações das Etapas 02 a 04. O código atual usa Streams do Dart e injeção por construtor. O diagrama inclui os serviços planejados para as próximas etapas.

| Componente atual | Responsabilidade |
| --- | --- |
| `main.dart` | Composição, tema, gate de sessão, navegação e ciclo de vida dos objetos compartilhados. |
| `HistoryBloc` | Filtro por dia civil local e comando de atualização por ID. |
| `PlanBloc` | Categoria, dias, flag de alarme, modo de edição e validação do formulário. |
| `TrainingBloc` | Checklist, relógio monotônico, pausa e retomada, ID estável e criação de sessão na conclusão. A rota detém e descarta o BLoC. |
| `OverviewBloc` | Seleção de planos e indicadores derivados de sessões. Início e Perfil observam alterações no mesmo Provider. |
| `AuthBloc` | Valida login, cadastro e recuperação, coordena logout e observa a sessão emitida pelo Provider. |
| `FirebaseAuthDataProvider` | Inicializa o Firebase, encapsula Auth, traduz erros e expõe identidade e sessão como tipos Dart. |
| `FirestoreWorkoutDataProvider` | Duas assinaturas por UID abastecem planos e sessões, com conversão de timestamps e estados de sincronização. O Provider em memória atende à suíte de testes. |

As Views recebem BLoCs e mantêm apresentação, navegação, controllers e rascunhos textuais. Os modelos Dart são independentes de Flutter. O diagrama abaixo mostra o destino da integração.

```mermaid
flowchart LR
    V["View"] --> B["BLoC"]
    B --> P["Data Provider"]
    P --> A["Firebase Authentication"]
    P --> F["Cloud Firestore"]
    F --- R["Security Rules"]
    P -.-> M["Modelos Dart"]
    B -.-> M
```

- **View** mantém navegação, aba selecionada, foco, controllers, calendário e renderização do gráfico. Entrega valores e intenções ao BLoC. Exibe carregamento, vazio, erro, dados do cache, escrita pendente e confirmação.
- **BLoC** coordena planos, sessão de treino e histórico, deriva os resumos dos dados e delimita o ciclo de vida das assinaturas. Uma implementação pequena com Streams do Dart e descarte explícito atende ao padrão e dispensa dependência nova. BLoCs recebem Providers por construtor. Modelos Dart ficam independentes do SDK.
- **Data Provider** expõe operações e resultados tipados, converte documentos, encapsula exceções e traduz metadados de snapshots. O Provider Firestore mantém os últimos snapshots em memória para os getters e publica mudanças por Streams. Auth usa FlutterFire, e a identidade básica usada no Perfil vem do Auth.
- **Composição** em `si700a/lib/main.dart` inicializa serviços e injeta as dependências. Gate de autenticação e navegação reagem ao estado do BLoC. Use um único pacote em `si700a/`, com `bloc/` e `provider/` introduzidos conforme os casos de uso. Contratos pequenos são suficientes para trocar a origem e testar.

## Mapa de mudanças por arquivo

| Arquivo da base | Correção proposta |
| --- | --- |
| `main.dart` | Separar tema e composição. Compor o gate após inicializar Firebase. |
| `login_screen.dart` | Manter os campos e encaminhar credenciais ao BLoC de Auth. Navegar conforme sessão. |
| `navigation_screen.dart` | Manter estado visual das abas. Delimitar assinaturas de dados pelo uso e desmontar a árvore privada na saída. |
| `home_screen.dart` | Receber do BLoC o treino selecionável e o resumo. Manter o painter para renderização. |
| `insert_screen.dart` | Manter controllers de apresentação. Encaminhar valores tipados ao BLoC e exibir confirmação conforme o resultado. Reutilizar o formulário na edição. |
| `training_screen.dart` | Mover ciclo de execução e decisões de conclusão ao BLoC. Receber os exercícios do plano, usar tempo decorrido monotônico e entregar resultado tipado. |
| `record_screen.dart` | Mover consulta, filtro e atualização ao BLoC e Provider. Preservar calendário e checar montagem no retorno assíncrono. |
| `profile_screen.dart` | Consumir identidade e métricas da conta e encaminhar logout ao BLoC. Validar escopo das demais entradas. |
| `model/workout.dart` | Preservar o modelo da linha de base durante a extração e tipar planos, etapas e sessões quando seus contratos estiverem definidos. |

## Autenticação e navegação na Etapa 03

A composição aguarda a inicialização do Firebase por `FirebaseAuthDataProvider`. O `AuthBloc` assina `authStateChanges()` e espera o primeiro evento antes de montar Login ou a área privada. O resultado de uma chamada de login, cadastro ou logout atualiza o estado de operação. O evento do SDK determina a sessão. Cada transição de identidade recria o Navigator, os BLoCs privados e as assinaturas do Provider Firestore, inclusive se houver um treino aberto. O BLoC e sua assinatura são descartados ao retirar o gate. Uma falha de observação bloqueia o acesso privado e oferece nova tentativa.

Login, cadastro e recuperação compartilham os componentes de autenticação do tema. Cadastro valida campos, confirma a senha e aplica o mínimo de seis caracteres no cliente. A política completa de cadastro é aplicada pelo Firebase ao criar a conta e rejeições são traduzidas na interface. As operações bloqueiam submissões concorrentes. Recuperação usa confirmação condicional tanto para solicitação aceita quanto para a resposta `user-not-found`. A primeira autenticação, o cadastro e a recuperação precisam de rede. O SDK pode restaurar localmente uma sessão já estabelecida antes de uma nova validação remota.

`AuthUser` carrega UID e os campos de identidade disponíveis no Auth. O perfil privado exibe o e-mail dessa sessão e calcula os treinos concluídos a partir das sessões armazenadas. O Provider de treino recebe esse UID ao ser criado e o usa como raiz de todas as consultas e gravações. Consulte a [configuração e validação](project-status.md#validação-da-etapa-03) e o [guia Firebase Auth](https://firebase.google.com/docs/auth/flutter/start).

A separação mínima da identidade visual fica em `si700a/lib/config/app_theme.dart`. A Etapa 02 extraiu o `ThemeData` Material 3 com seed roxa, as cores semânticas, estilos de card, botões e campos recorrentes. Preserve valores locais que distinguem componentes, como padding 7 dos cards de Início e botões com diferentes raios. Cadastro e recuperação reutilizam campos com borda, ícones, tipografia e botão vermelho de Login. Nos fluxos privados, as mudanças visuais necessárias são estados de dados, ações de edição/exclusão e figuras de categoria nos registros. Os valores observados estão no [inventário visual](project-status.md#identidade-visual-observada).

## Configuração e plataformas

Dependências da aplicação `firebase_core`, `firebase_auth` e `cloud_firestore`. As três famílias publicam Android, iOS, Web, macOS e Windows. Linux fica fora da matriz oficial. O catálogo Firebase indica suporte beta para Auth e Firestore em outras plataformas Apple e Windows, com Windows voltado a desenvolvimento local. O Dart 3.13.7 e o Flutter registrado como 3.47.9 são a referência do projeto. Core 5.2.0, Auth 7.1.0 e Firestore 7.2.0 foram resolvidos com o SDK de referência. [Versões Core](https://pub.dev/packages/firebase_core/versions) · [Versões Auth](https://pub.dev/packages/firebase_auth/versions) · [Versões Firestore](https://pub.dev/packages/cloud_firestore/versions)

Core 5.2.0 e Auth 7.1.0 foram resolvidos juntos para a Etapa 03. O Flutter e o plugin Auth usam API mínima 24 no Android. Cloud Firestore 7.2.0 foi integrado e compilado em Android. A compatibilidade dos demais alvos aguarda configuração e validação. Android é o primeiro alvo proposto para a demonstração. O destino precisa ser confirmado antes de registrar aplicativos. [Configuração FlutterFire](https://firebase.google.com/docs/flutter/setup) · [Core](https://pub.dev/packages/firebase_core) · [Auth](https://pub.dev/packages/firebase_auth) · [Firestore](https://pub.dev/packages/cloud_firestore)

| Alvo | Configuração a validar quando autorizado | Cache persistente esperado |
| --- | --- | --- |
| Android | Registrar o application ID atual, conferir mínimos do SDK, manifest principal com INTERNET, configuração Google Services quando exigida e build de distribuição. | Ativo por padrão. Validar em dispositivo ou emulador Android. |
| iOS | Registrar bundle ID, validar versão mínima do SDK com o iOS 15 declarado, Xcode, integração nativa e assinatura do alvo. | Ativo por padrão. Validar em simulador ou dispositivo. |
| Web | Registrar app Web, conferir opções do cliente e domínio autorizado quando exigido. | Desativado por padrão. Avaliar IndexedDB em Chrome, Safari e Firefox e habilitação em dispositivo confiável. |
| macOS | Registrar app Apple, validar mínimo do SDK e entitlement de rede do sandbox App Sandbox. | Padrão da família Apple. Validar o plugin no alvo. |
| Windows / Linux | Windows beta local, Linux sem os três plugins oficiais. | Sem compromisso de entrega ou validação de persistência nessas plataformas. |

O Android está registrado no projeto `si700-workout`. O Auth Provider inicializa o Firebase com `DefaultFirebaseOptions.currentPlatform` de `si700a/lib/firebase_options.dart` antes de montar o gate de sessão. O plugin Google Services integra `si700a/android/app/google-services.json` ao APK. Os metadados da geração estão em `si700a/firebase.json`. As opções e os metadados são configuração pública de cliente. Chaves de conta de serviço, Admin SDK, segredos CI, tokens e material de assinatura ficam fora do aplicativo e do Git. A configuração dos demais alvos requer novos registros. [Configuração e evidências](project-status.md#validação-da-etapa-03) · [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup)

Para o Emulator Suite, use um projeto de teste explícito e configure o host apropriado ao alvo antes dos listeners. As regras da Etapa 04 passaram no Emulator Suite antes da publicação no banco padrão em São Paulo. As regras ativas e os índices foram conferidos no serviço remoto. [Evidências](project-status.md#validação-da-etapa-04) [Emulator Suite](https://firebase.google.com/docs/emulator-suite)

## Offline, transições de conta e confirmação

O Provider solicita snapshots com mudanças de metadados. `isFromCache` indica a origem do snapshot e possível defasagem, sem provar ausência de conexão. `hasPendingWrites` indica alterações locais pendentes. Um resultado vazio vindo do cache significa apenas ausência de resultado local. Planos, etapas, histórico e perfil já carregados podem ser consultados com uma sessão previamente restaurada. Criar e editar plano, gravar conclusão, alterar marcação e excluir itens por ID são operações independentes que podem ser enfileiradas pelo SDK. Desabilite repetição do envio enquanto a operação correspondente estiver em andamento. A View deve indicar alteração local pendente antes do reconhecimento individual pelo servidor e refletir a reversão se a regra rejeitar a escrita. Para exclusão, acompanhe a operação pelo retorno da escrita, pois a linha pode sumir do snapshot local. Após reinício, use os snapshots atuais e o estado geral de sincronização, sem prometer que o motivo de um erro anterior continuará disponível. Transações que dependem de leitura falham offline. Alterações concorrentes no mesmo documento seguem a semântica nativa de última escrita, com atualizações parciais de campos onde cabível. [Cache e sincronização](https://firebase.google.com/docs/firestore/manage-data/enable-offline) · [Transações](https://firebase.google.com/docs/firestore/manage-data/transactions)

1. Todos os Providers privados nascem com o UID ativo e consultam apenas os caminhos desse UID. Vincule estados, rotas e callbacks assíncronos à sessão capturada. Na saída, troca ou invalidação, retire a árvore privada, cancele assinaturas e descarte eventos atrasados e estado em memória do UID anterior.
2. Antes de uma saída solicitada, suspenda novas escritas e use `waitForPendingWrites()` com o mesmo usuário ativo. A chamada inclui escritas da sessão anterior do app. Após quatro segundos de espera, o app mantém a sessão e informa que a saída depende da sincronização. Preserve a fila. Enquanto a sessão não mudar, resultados de uma tentativa cancelada não devem disparar logout. Trate falhas de operações individualmente quando seus resultados estiverem disponíveis. [FlutterFire waitForPendingWrites](https://pub.dev/documentation/cloud_firestore/latest/cloud_firestore/FirebaseFirestore/waitForPendingWrites.html)
3. Após reiniciar, abra apenas dados do UID que o Auth restaurar. Em falha de autenticação confirmada, revogação detectada online ou alteração externa do UID, bloqueie acesso privado imediatamente e interrompa assinaturas. Preserve a fila nativa e trate a recuperação somente quando o UID original voltar a estar autorizado. Uma sessão restaurada offline pode ainda não refletir revogação remota. Valide atualização de token, rejeições e recuperação quando a conexão voltar.
4. O cache persistente pode conter vários UIDs. O isolamento de apresentação vem dos caminhos, da sessão e da limpeza de estado em memória. As regras protegem o acesso no servidor. Para dispositivos compartilhados sem confiança local, avalie cache em memória como opção nativa, com perda de acesso após reinício e teste de escritas pendentes. A estratégia padrão não invoca `clearPersistence()`, pois ela apaga a fila junto com os dados, depende de o Firestore estar parado e não faz apagamento seguro. Valide isolamento com A e B, troca online e offline, reinício, pendências e sessão revogada antes da entrega. [FlutterFire clearPersistence](https://pub.dev/documentation/cloud_firestore/latest/cloud_firestore/FirebaseFirestore/clearPersistence.html)
