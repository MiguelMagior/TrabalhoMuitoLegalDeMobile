# Pacote Flutter si700a

Este diretório contém o código do aplicativo e os projetos de plataforma. O ponto de entrada é [`lib/main.dart`](lib/main.dart), e os testes de autenticação e dos fluxos de treino ficam em [`test/`](test/).

Execute os comandos Flutter neste diretório, onde estão `pubspec.yaml` e `pubspec.lock`.

```bash
flutter pub get --enforce-lockfile
flutter run
```

O app Android usa o Firebase Authentication do projeto `si700-workout`. Use **Criar conta** ou entre com uma conta existente. Os dados de treino permanecem em memória. Consulte o [README principal](../README.md) para ver os pré-requisitos do Android, os comandos de análise, teste e compilação e o estado da integração com Firebase.
