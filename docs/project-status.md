# Estado do projeto SI700

A Etapa 01 foi aprovada. A Etapa 02 conectou os fluxos do protótipo usando memória, com Android como alvo inicial. A conferência detalhada está na [matriz do enunciado](requirements.md). O [PDF](../enunciado_2.pdf) tem três páginas, lidas integralmente. O vídeo da primeira entrega continua indisponível.

## Estrutura resultante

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

## Fluxos e limites atuais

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
