# Estado do projeto SI700

A Etapa 01 foi aprovada. A Etapa 02 conectou os fluxos do protótipo usando memória, com Android como alvo inicial. A conferência detalhada está na [matriz do enunciado](requirements.md). O [PDF](../enunciado_2.pdf) tem três páginas, lidas integralmente. O vídeo da primeira entrega continua indisponível. A Etapa 03 substituiu a entrada provisória e vinculou o app Android ao projeto Spark `si700-workout`. A conclusão depende da validação do fluxo autenticado em Android.

## Estrutura ao final da Etapa 02

```text
AGENTS.md
enunciado_2.pdf
docs/
si700a/
  lib/
    main.dart
    bloc/{auth,history,overview,plan,training}_bloc.dart
    config/app_theme.dart
    model/workout_{plan,profile,session}.dart
    provider/{auth_data_provider,workout_data_provider,workout_examples}.dart
    view/{home,insert,login,navigation,profile,record,training}_screen.dart
    view/workout_labels.dart
  test/{widget_test,workout_bloc_test}.dart
  android/ ios/ linux/ macos/ web/ windows/
  pubspec.yaml
  pubspec.lock
```

O pacote permanece `si700a`, versão `1.0.0+1`. A árvore inicial da Etapa 02 estava em `main` sobre o commit `7e8dded`, com o PDF e a documentação da Etapa 01 ainda sem commit. Nenhum arquivo de plataforma ou dependência versionada foi alterado. O manifesto Android principal ainda não declara INTERNET, presente somente em debug/profile. A configuração Android delega min/target/compile SDK ao Flutter, usa Java 17 como alvo de compilação, Gradle 9.3.1, AGP 9.1.0 e Kotlin 2.4.0. iOS e macOS declaram mínimos 15 e 12. Os projetos de plataforma existentes foram mantidos.

## Fluxos e limites ao final da Etapa 02

- `main.dart` cria o Provider provisório de acesso e compõe a área acessada pelo botão Entrar. Sair retorna ao Login e descarta o Provider de treinos, os BLoCs e os dados da demonstração. O Provider de acesso ignora credenciais. Nenhum dado identifica uma conta real.
- Início mostra o plano programado para hoje quando disponível e permite selecionar entre planos salvos. Sem planos salvos, oferece o treino demonstrativo existente na base. Resumo semanal, ofensiva e gráfico derivam das sessões concluídas. Perfil lê métricas fictícias do Provider e deriva o total de sessões concluídas.
- Inserir mantém campos, categorias, seleção de dias, flag de alarme e etapas. Salvar valida nome, nomes de etapas e o limite de 12 etapas. O seletor mostra Novo treino e planos salvos para edição. Uma criação de plano não cria sessão. O alarme permanece como opção sem efeito de notificação.
- Treino recebe as etapas do plano selecionado. O BLoC mantém checklist e cronômetro com pausa/retomada. Concluir grava uma sessão com título e categoria do plano e a mostra em Registros. O ID é reservado na abertura e reutilizado se houver repetição do envio.
- Registros usa os seis exemplos originais e as novas sessões, consulta pelo dia civil e mantém o checkbox. A alteração é propagada a Início e Perfil. A linha de descanso do protótipo permanece no histórico e fica fora de métricas de treino.
- O tema mantém Material 3 com seed roxa, fundo `#F5F6F8`, branco, cinza, vermelho, verde `#00E600` e grafite. Centraliza cards com raio 20, espaçamentos, título típico, campos e botões recorrentes. Seletores de planos e mensagens de validação dão acesso aos fluxos conectados. O Flutter usa Material Icons e o projeto ainda não registra assets de domínio para as listagens.
- Firestore, Firebase Authentication, persistência, imagens de categoria e exclusão de registros ficam para as etapas autorizadas correspondentes. O escopo de metas, conquistas, lembretes e alarmes depende do primeiro vídeo.

## Validação da Etapa 02

| Comando ou verificação | Resultado |
| --- | --- |
| `git status --short --branch`, `git diff --check`, `sha256sum si700a/pubspec.lock`, `cmp` | Alterações confinadas aos arquivos de código, testes e documentação previstos. Lockfile igual ao original nas cópias. |
| `flutter --version`, `dart --version` no SDK instalado | O sandbox monta o caminho externo como somente leitura. O wrapper tenta atualizar `engine.stamp` e `engine.realm`. A cópia gravável confirmou Flutter 3.47.9 stable e Dart 3.13.7. |
| `flutter pub get --offline --enforce-lockfile` na primeira cópia | Falhou porque `vm_service` 15.3.0 estava ausente. O modo offline sugeria 15.4.0. |
| `flutter pub get --enforce-lockfile` na cópia isolada | Com autorização de rede, recuperou 15.3.0 e preservou o lockfile. A cópia refatorada resolveu todas as dependências em modo offline estrito. |
| `flutter analyze --no-pub`, base | 13 diagnósticos preexistentes, entre depreciações e campo de horário final não usado. |
| `flutter test --no-pub`, base | No sandbox, o executor não abriu socket local. Fora do sandbox, o teste de contador falhou na linha 19 à procura de `0`, ausente na tela de Login. |
| `flutter build apk --debug --no-pub`, base | A tentativa no sandbox falhou no download de artefatos Android. Com autorização, Gradle chegou ao `assembleDebug`, instalou o NDK 28.2.13676358 e a plataforma 36 no SDK Android local e falhou por cota de disco no cache temporário em `/tmp`. |
| `flutter analyze --no-pub`, refatoração | Nenhum diagnóstico. |
| `flutter build apk --debug --no-pub`, refatoração | `assembleDebug` concluído após mover o cache Gradle para a área de build ignorada pelo Git. APK gerado em `si700a/build/app/outputs/flutter-apk/app-debug.apk`. |
| `flutter test --no-pub`, refatoração | Seis testes passaram. Cobrem validação, criação e edição de planos, conversão dos modelos, filtro, atualização de métricas, conclusão sem duplicação, cronômetro, entrada/saída provisórias e o fluxo entre telas. |

As verificações usaram uma cópia isolada e o lockfile do repositório. O APK foi compilado e a navegação foi validada por teste de widgets. A instalação e execução em um aparelho ou emulador Android ficam sem verificação nesta etapa. Consultar [roadmap](roadmap.md) para as próximas autorizações.

## Validação da Etapa 03

O aplicativo usa `FirebaseAuthDataProvider` na execução normal. Login, cadastro e recuperação usam o tema existente. O Perfil recebe o e-mail da sessão, mantém métricas demonstrativas e dispara o logout. A sessão observada pelo BLoC define o acesso. A troca de sessão invalida a pilha de navegação, o cronômetro de treino, os BLoCs e a fonte de dados em memória. O UID está disponível para a Etapa 04. A validação local de cadastro cobre campos, confirmação e mínimo de seis caracteres. O Firebase aplica a política completa do projeto. A verificação de e-mail é facultativa.

### Configuração Android e Spark

O FlutterFire CLI 1.5.0 gerou a configuração para **SI700 Workout** (`si700-workout`), applicationId `com.si700a.si700a` e Firebase App ID `1:141020953399:android:ec6ec4602fbd07e862b8b2`. Os identificadores e a chave de cliente coincidem em `lib/firebase_options.dart` e `android/app/google-services.json`. Os metadados correspondentes estão em `firebase.json`, na raiz do pacote Flutter. O CLI adicionou o plugin Google Services 4.3.15 a `android/settings.gradle.kts` e aplicou o plugin em `android/app/build.gradle.kts`. O manifesto principal declara INTERNET.

O Auth Provider usa o arquivo Dart gerado, e a implementação provisória em `lib/config/firebase_options.dart` foi retirada. A compilação processou o JSON do Google Services para o mesmo projeto e App ID. Os arquivos gerados contêm configuração pública do SDK cliente. Com eles presentes, os integrantes podem compilar e executar o app diretamente. Credenciais administrativas e material de assinatura ficam fora do app e do repositório.

Quando houver necessidade de regenerar a configuração Android, use o Firebase CLI autenticado com acesso ao projeto e execute em `si700a/`:

```bash
flutterfire configure --project=si700-workout --platforms=android \
  --android-package-name=com.si700a.si700a --out=lib/firebase_options.dart
```

As consultas remotas em modo de leitura confirmaram faturamento desativado e ausência de conta de faturamento associada, compatíveis com Spark. O provedor de e-mail está habilitado. O servidor permite e-mail e senha e também aceita e-mail por link na configuração do projeto. O aplicativo implementa o fluxo por senha. [Cloud Billing](https://cloud.google.com/billing/docs/reference/rest/v1/projects/getBillingInfo) · [Configuração do provedor de e-mail](https://cloud.google.com/identity-platform/docs/reference/rest/v2/Config#email)

No Spark, o limite publicado de envio de reset é de 150 e-mails por dia, e a criação de contas está sujeita ao limite de 100 por hora por IP. O cliente bloqueia requisições concorrentes durante uma operação e apresenta erro de excesso de tentativas. [Limites do Firebase Authentication](https://firebase.google.com/docs/auth/limits)

### Evidências

| Comando ou verificação | Resultado |
| --- | --- |
| Resolução estrita do lockfile | `flutter pub get --offline --enforce-lockfile` passou. Core 5.2.0 e Auth 7.1.0 já estavam no cache e o lockfile permaneceu igual. |
| `flutter analyze --no-pub` | Sem diagnósticos com as opções oficiais. |
| `flutter test --no-pub` | 14 passaram com permissão para socket local. A suíte usa um Provider de autenticação falso. |
| `flutter build apk --debug --no-pub` | Sucesso com Google Services integrado. APK em `si700a/build/app/outputs/flutter-apk/app-debug.apk`. O `aapt2` confirmou o applicationId, API mínima 24, alvo 36 e permissão INTERNET. |
| Consulta autenticada de configuração | Faturamento desativado, sem conta de faturamento vinculada. Login por e-mail e senha habilitado. |
| API remota de Authentication | Cadastro da conta sintética efêmera aceito. Login retornou o mesmo UID. A conta criada foi removida ao fim do teste. Uma tentativa independente com credenciais inválidas retornou HTTP 400 e `INVALID_LOGIN_CREDENTIALS`. O teste chamou o Firebase diretamente, fora do APK. |
| Execução em Android | ADB sem dispositivo físico. O AVD local está sem KVM. Na primeira tentativa de boot em software, permaneceu offline por 90 segundos. Na segunda, encerrou com falha de segmentação antes de disponibilizar o Android no ADB. A instalação e as verificações no app ficam pendentes. |
| Firebase Console e Authentication Emulator | A inspeção de usuários de teste no Console e o uso do Authentication Emulator continuam pendentes. |

Os testes do BLoC usam exclusivamente um Provider falso em `test/`. Cobrem validações de login e cadastro, erro de política, erro de conexão, envios concorrentes, reset neutro, eventos de sessão e cancelamento de assinatura. Os testes de widgets percorrem recuperação de falha de inicialização, credenciais recusadas, cadastro, restauração simulada, troca de conta com treino aberto, logout sem voltar às rotas privadas e ausência dos dados inseridos na sessão anterior. Os fluxos anteriores de treinos continuam cobertos.

O Authentication Emulator é adequado para verificar a integração do SDK sem gastar cota Spark. Uma validação separada pode usar um projeto `demo-*` e `useAuthEmulator` antes dos listeners, com host local apropriado para o Android. O emulador disponibiliza links de reset na saída local. A validação no app ainda deve confirmar a entrega real do e-mail, a restauração da sessão e a troca de contas. [Authentication Emulator](https://firebase.google.com/docs/emulator-suite/connect_auth)

### Roteiro de validação manual em Android

Use duas caixas de e-mail de teste acessíveis e o APK de depuração. Em `si700a/`, execute `flutter devices` e `flutter run -d <id>` ou instale o APK com `adb install -r build/app/outputs/flutter-apk/app-debug.apk`.

| Passo | Resultado esperado |
| --- | --- |
| 1. Abra o app sem sessão prévia. | O Firebase inicializa e o app mostra Login. As abas de treino ficam privadas. |
| 2. Cadastre a conta A com e-mail, senha e confirmação. | A área privada abre, Perfil mostra o e-mail de A e o Console exibe a conta em **Authentication → Usuários**. |
| 3. Saia pelo Perfil e pressione Voltar. Tente entrar com uma senha errada e depois com a correta. | A pilha anterior é descartada. A senha errada mantém o Login com mensagem de erro. A senha correta abre as abas. |
| 4. Force a parada do app pelo Android, sem limpar dados, e reabra. | O SDK restaura a sessão da conta A. |
| 5. Com a conta A aberta, crie e conclua um treino com nome exclusivo. Saia e cadastre ou autentique a conta B. | Perfil mostra o e-mail de B. O plano e o registro exclusivos de A não aparecem. |
| 6. Saia e solicite recuperação para A. Use o e-mail recebido para redefinir a senha. | O app exibe confirmação neutra. A senha nova funciona e a anterior é rejeitada. |

Registre a versão do Android, a identificação do APK e o resultado de cada passo. O armazenamento persistente de treinos e a autorização por documento ficam para a Etapa 04.

## Validação da Etapa 04

A implementação em Android passou a usar `cloud_firestore` 7.2.0 com as opções FlutterFire de `si700-workout`. O Provider assina o banco padrão para o UID de cada sessão e atende Início, Inserir, Treino, Registros e Perfil. A modelagem e a estimativa de consumo estão no [desenho Firestore](firestore-design.md).

### Provisionamento

Na finalização, o CLI voltou a receber HTTP 403 por indisponibilidade da API Firestore. Após reativá-la, `firebase firestore:databases:list --project si700-workout` retornou `No databases found`. O responsável autorizou a região `southamerica-east1`.

O Firebase CLI criou o banco `projects/si700-workout/databases/(default)` em **30/11/2026 às 02:52:43 UTC**. O comando `firestore:databases:get` confirmou **Firestore Native**, edição **Standard** e região **São Paulo (`southamerica-east1`)**. O banco iniciou com regras fechadas por padrão. As consultas anterior e posterior ao provisionamento confirmaram `billingEnabled=false` e ausência de conta de faturamento vinculada, compatíveis com Spark.

Após a aprovação dos testes locais, a publicação foi restrita aos arquivos `firestore.rules` e `firestore.indexes.json`:

```bash
firebase deploy --only firestore:rules,firestore:indexes --project si700-workout
```

O ruleset ativo é `38f9744d-99ae-4691-863b-4c5bd13a72de`. O conteúdo remoto foi comparado com o arquivo local e era idêntico. O CLI e a consulta de metadados confirmaram a isenção de indexação de `workoutPlans.steps`, sem reversão pendente. As consultas reais por `name` e `startedAt` confirmaram os índices simples usados pelo aplicativo. [Banco no Firebase Console](https://console.firebase.google.com/project/si700-workout/firestore/databases/-default-/data)

### Verificações

| Verificação | Resultado |
| --- | --- |
| Resolução Flutter | `flutter pub get` e `flutter pub get --offline --enforce-lockfile` passaram. O lockfile acrescentou somente Firestore, a interface de plataforma e a implementação Web. |
| Flutter | `flutter analyze --no-pub` sem diagnósticos, `flutter test --no-pub` com 18 testes aprovados e `flutter build apk --debug --no-pub` concluído. APK em `si700a/build/app/outputs/flutter-apk/app-debug.apk`. |
| Emulator Suite Firestore 1.22.0 | Três cenários passaram, além do teste agregador do Node. Uma revisão intermediária atingiu o limite de expressões das regras com 12 etapas, e a validação simplificada passou no limite de 12 etapas e sete dias. Cobrem CRUD do proprietário, histórico após excluir o plano, consultas ordenadas, recusa de visitante e outra conta, caminhos fora do esquema, campos indevidos e limites. |
| Firebase real | Execução `etapa04-e6888b36-b6e` no banco padrão de `si700-workout`. O SDK cliente confirmou CRUD de planos, registro, consulta e atualização de sessões, preservação do histórico após editar e excluir o plano, e recusa de acessos anônimos, cruzados e documentos inválidos. |
| Android | ADB sem dispositivo conectado. O AVD local apresentou falha sem KVM na Etapa 03. A validação de Auth pelo APK e o fluxo com Firestore continuam pendentes. |

O teste remoto usou duas contas comuns criadas pelo SDK cliente do Firebase Authentication e uma sessão de visitante. As tentativas negadas retornaram `permission-denied`. Os UIDs temporários tiveram as duas coleções verificadas vazias antes da exclusão das contas, e o Firebase Authentication confirmou ambas as exclusões. A comparação do ruleset e a inspeção de faturamento e de índices foram consultas administrativas de configuração. Os dados do teste passaram pelas regras do cliente.

Os testes Flutter de modelos, BLoCs e widgets usam fakes. A verificação do isolamento e da validade das regras no servidor foi feita com o emulador oficial e identidades de teste. Para repetir a suíte de regras, use Node, Java e Firebase CLI e execute a partir de `si700a/`:

```bash
npm install --prefix /tmp/si700-rules @firebase/rules-unit-testing@6.0.0 firebase@13.4.0
NODE_PATH=/tmp/si700-rules/node_modules firebase emulators:exec --only firestore \
  --project demo-si700 "node --test test/firestore/rules.test.cjs"
```

### Demonstração no Firebase Console

1. Com o banco e as regras publicados, entre pelo APK com uma conta de teste. Confirme o UID da conta em **Authentication → Usuários**.
2. Crie um plano com nome identificável, selecione-o em **Início** e conclua o treino. Em **Firestore Database → Dados**, abra `users/{uid}/workoutPlans` e `users/{uid}/workoutSessions`. Mostre os IDs, a categoria, os horários e o vínculo `planId`. Aguarde confirmação do servidor para mostrar os documentos efetivamente gravados.
3. Reabra o app e confira o plano e o histórico. Edite e exclua o plano. Mostre que a sessão conserva o título, a categoria e a referência originais no Console.
4. Filtre o histórico pelo dia e mostre a imagem de categoria. Altere a conclusão e confira o documento e o total do Perfil. Use a confirmação de exclusão para remover a sessão de teste.
5. Entre com a segunda conta. Mostre que as listas correspondem ao UID dela. Na apresentação, explique que o Console é uma visão administrativa e que o aplicativo é restringido pelas regras. Use somente documentos e contas de teste para as operações de demonstração.

## Validação da Etapa 05

A revisão encontrou cache persistente por padrão no Android, listeners únicos por coleção e UID, leitura dos metadados nativos, indicadores reativos, acompanhamento de escritas e espera de até quatro segundos na saída. As telas de edição e treino ainda ficavam esperando o Future remoto mesmo depois da atualização local.

A Etapa 05 libera essas interações ao observar a alteração no listener do SDK e mantém o Future para acompanhar a resposta remota. A interface diferencia cache vazio de resultado confirmado, comunica alterações pendentes e exibe uma rejeição observada após a aceitação local. Na saída interrompida por pendência, o app explica que a conta permanece aberta e que as alterações foram mantidas. A fila e o cache permanecem nativos do Firestore. A [arquitetura](architecture.md#offline-transições-de-conta-e-confirmação) registra os limites após reinício, a política de isolamento e o comportamento de conflitos.

| Verificação | Resultado |
| --- | --- |
| `flutter pub get --enforce-lockfile` | Sucesso, com lockfile preservado. |
| `flutter analyze --no-pub` | Sem diagnósticos. |
| `flutter test --no-pub` | 20 passaram, incluindo os 18 existentes. Os dois novos testes com fakes cobrem cache vazio versus confirmado, conclusão pendente, bloqueio de logout e reversão reativa após rejeição. Os existentes cobrem troca de conta, descarte do Provider e histórico após excluir plano. |
| Emulator Suite Firestore 1.22.0 | Três cenários de segurança passaram, além do teste agregador. Regras e índices permanecem iguais aos da Etapa 04. |
| `flutter build apk --debug --no-pub` | Sucesso. APK em `si700a/build/app/outputs/flutter-apk/app-debug.apk`. |
| Android | O ADB listou zero dispositivos. O ambiente continua sem `/dev/kvm`, e o AVD que apresentou falha de segmentação na Etapa 03 não foi reiniciado. |
| Serviço remoto | A validação remota das regras e CRUD pertence à Etapa 04. A Etapa 05 verificou o comportamento de interface com fakes e repetiu a suíte de segurança no emulador. |

A persistência em disco, a restauração da sessão sem rede, a entrega de e-mail pelo fluxo do app, a reconexão e a troca real de contas ainda precisam ser verificadas no APK. O [roteiro integrado das Etapas 03 a 05](android-validation.md) especifica passos, resultados esperados e evidências.
