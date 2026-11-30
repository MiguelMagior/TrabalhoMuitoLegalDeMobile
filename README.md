# si700a — Planejamento e acompanhamento de treinos

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-2E7D32?style=flat-square&logo=android&logoColor=white)

Aplicativo desenvolvido na disciplina **SI700 — Programação para Dispositivos Móveis**, da Faculdade de Tecnologia da UNICAMP. O objetivo é reunir o planejamento de treinos, a execução dos exercícios e o acompanhamento do histórico em um só lugar.

## Funcionalidades disponíveis

- Criar e editar planos de força, cardio ou flexibilidade, com dias da semana e etapas de exercício.
- Selecionar um plano e executá-lo com checklist e cronômetro que pode ser pausado e retomado.
- Registrar treinos concluídos, filtrar o histórico por data e atualizar a marcação de conclusão.
- Acompanhar o resumo semanal, a sequência de dias com treino e a distribuição por categoria.

O acesso às telas de treino usa Firebase Authentication por e-mail e senha. O app oferece cadastro, recuperação de senha e saída pelo Perfil. Planos e registros criados ficam em memória durante a sessão de uso.

## Tecnologias e arquitetura

O projeto usa **Flutter**, **Dart**, **Material 3** e **Streams do Dart** para propagar mudanças de estado. A suíte usa `flutter_test`. Android é a plataforma de referência.

```mermaid
flowchart LR
    V["View<br/>Telas e interações"] --> B["BLoC<br/>Estado e regras do fluxo"]
    B --> P["Data Provider<br/>Autenticação e dados em memória"]
    P --> A["Firebase Authentication"]
```

As telas encaminham ações aos BLoCs e exibem os estados que eles publicam. Os BLoCs coordenam os fluxos e delegam o acesso aos dados aos Providers. Os modelos Dart representam planos, sessões e dados de perfil.

```text
.
├── AGENTS.md
├── docs/          # Documentação técnica
└── si700a/        # Pacote Flutter
    ├── android/
    ├── lib/
    │   ├── bloc/
    │   ├── config/
    │   ├── model/
    │   ├── provider/
    │   └── view/
    └── test/
```

## Executar no Android

Instale o Git, o SDK do Flutter com Dart compatível com a restrição `^3.13.5` do projeto e a ferramenta de desenvolvimento Android, com JDK e Android SDK configurados. O ambiente de referência foi validado com Flutter **3.47.9** e Dart **3.13.7**. Use um emulador Android ou conecte um dispositivo com depuração USB.

Use uma cópia que contenha os arquivos de configuração do Firebase descritos abaixo. A partir da raiz do repositório, execute:

```bash
cd si700a
flutter doctor -v
flutter pub get --enforce-lockfile
flutter devices
flutter run
```

Se houver mais de um dispositivo, use `flutter run -d <id-do-dispositivo>`. Na tela inicial, use **Criar conta** ou entre com uma conta existente do projeto. O SDK pode restaurar uma sessão ativa ao reabrir o app.

### Análise, testes e APK

Execute os comandos a partir de `si700a/`, após instalar as dependências.

```bash
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --debug --no-pub
```

Na raiz do repositório, o caminho do APK gerado é `si700a/build/app/outputs/flutter-apk/app-debug.apk`.

## Firebase

O Android está configurado para **SI700 Workout** (`si700-workout`), no Spark, com applicationId `com.si700a.si700a`. O app lê `si700a/lib/firebase_options.dart`, gerado pelo FlutterFire CLI. O Gradle processa `si700a/android/app/google-services.json`. Esses arquivos contêm a configuração pública do SDK cliente. Com eles presentes, a execução do app dispensa login no Firebase CLI.

A configuração remota de e-mail e senha foi conferida. Consulte o [registro de validação](docs/project-status.md#validação-da-etapa-03) e o [roteiro manual para Android](docs/project-status.md#roteiro-de-validação-manual-em-android). Os treinos continuam em memória. A persistência e as regras de autorização por UID são previstas para o Firestore. [Modelagem Firestore](docs/firestore-design.md)

## Branches

O fluxo de contribuição proposto segue esta organização.

- `main` é a branch padrão do repositório, destinada às versões consolidadas.
- `dev` é a branch de integração do trabalho em andamento.
- Branches individuais, como `samuel`, são usadas para trabalhar em mudanças antes de integrá-las à `dev`. Abra o pull request com destino à `dev` e reserve a integração com `main` para versões revisadas.

## Documentação técnica

- [Arquitetura](docs/architecture.md) e [decisões técnicas](docs/decisions/README.md)
- [Requisitos e aderência acadêmica](docs/requirements.md)
- [Estado do projeto e validações](docs/project-status.md)
- [Plano de desenvolvimento](docs/roadmap.md)
- [Orientações para agentes](AGENTS.md)
