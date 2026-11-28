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

O botão **Entrar** abre o modo de demonstração sem validar credenciais. Planos e registros criados ficam em memória até sair da demonstração ou encerrar o aplicativo.

## Tecnologias e arquitetura

O projeto usa **Flutter**, **Dart**, **Material 3** e **Streams do Dart** para propagar mudanças de estado. A suíte usa `flutter_test`. Android é a plataforma de referência.

```mermaid
flowchart LR
    V["View<br/>Telas e interações"] --> B["BLoC<br/>Estado e regras do fluxo"]
    B --> P["Data Provider<br/>Acesso aos dados em memória"]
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

A branch `dev` reúne o fluxo refatorado descrito aqui.

```bash
git clone --branch dev https://github.com/MiguelMagior/TrabalhoMuitoLegalDeMobile.git
cd TrabalhoMuitoLegalDeMobile/si700a
flutter doctor -v
flutter pub get --enforce-lockfile
flutter devices
flutter run
```

Se houver mais de um dispositivo, use `flutter run -d <id-do-dispositivo>`. Na tela inicial, toque em **Entrar** para abrir a demonstração.

### Análise, testes e APK

Execute os comandos a partir de `si700a/`, após instalar as dependências.

```bash
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --debug --no-pub
```

Na raiz do repositório, o caminho do APK gerado é `si700a/build/app/outputs/flutter-apk/app-debug.apk`.

## Firebase

A versão atual usa apenas os Providers locais e pode ser executada sem projeto Firebase ou credenciais. O [roadmap](docs/roadmap.md) prevê Firebase Authentication para acesso por conta, Cloud Firestore para persistência e Firestore Security Rules para isolar os dados por usuário. A [proposta de modelagem](docs/firestore-design.md) registra as coleções, consultas e regras planejadas.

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
