# Pacote Flutter si700a

Este diretório contém o código do aplicativo e os projetos de plataforma. O ponto de entrada é [`lib/main.dart`](lib/main.dart), e os testes de autenticação e dos fluxos de treino ficam em [`test/`](test/).

Execute os comandos Flutter neste diretório, onde estão `pubspec.yaml` e `pubspec.lock`.

```bash
flutter pub get --enforce-lockfile
flutter run
```

O app Android usa o Firebase Authentication do projeto `si700-workout`. Use **Criar conta** ou entre com uma conta existente. Os dados de treino usam o banco padrão de `si700-workout`, em São Paulo, com regras publicadas e verificadas no serviço remoto. Os fluxos pelo APK ainda aguardam validação Android. A configuração das regras e o procedimento de teste local estão no [relatório da Etapa 04](../docs/project-status.md#validação-da-etapa-04). Consulte o [README principal](../README.md) para ver os pré-requisitos do Android, os comandos de análise, teste e compilação e o estado da integração com Firebase.

No Android, o SDK mantém o cache e a fila de escritas entre execuções. Consulte os [resultados da Etapa 05](../docs/project-status.md#validação-da-etapa-05) e o [roteiro de validação Android](../docs/android-validation.md).
