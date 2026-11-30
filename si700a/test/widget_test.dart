import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:si700a/main.dart';
import 'package:si700a/model/auth_user.dart';
import 'package:si700a/provider/auth_data_provider.dart';

import 'package:si700a/model/workout_profile.dart';
import 'package:si700a/model/workout_plan.dart';
import 'package:si700a/model/workout_session.dart';
import 'package:si700a/provider/workout_data_provider.dart';
import 'package:si700a/provider/workout_examples.dart';

import 'fake_auth_data_provider.dart';

WorkoutDataProvider _workoutFake(AuthUser user) => InMemoryWorkoutDataProvider(
  profile: WorkoutProfile(name: 'Teste', email: user.email ?? ''),
  sessions: exampleHistory(),
);

Future<void> _login(WidgetTester tester, String email) async {
  await tester.enterText(find.byType(TextField).at(0), email);
  await tester.enterText(find.byType(TextField).at(1), 'senha-de-teste');
  await tester.tap(find.text('ENTRAR'));
  await tester.pumpAndSettle();
}

class _TrackingProvider extends InMemoryWorkoutDataProvider {
  _TrackingProvider() : super(plans: [examplePlan]);
  bool disposed = false;
  final logout = Completer<void>();

  @override
  Future<void> prepareLogout() => logout.future;

  @override
  void dispose() {
    disposed = true;
    super.dispose();
  }
}

class _OfflineProvider extends InMemoryWorkoutDataProvider {
  _OfflineProvider({super.plans});

  WorkoutSync _sync = WorkoutSync.cached;
  bool _pending = false;
  bool _rejected = false;
  int sessionSaves = 0;
  final _notifications = StreamController<List<WorkoutPlan>>.broadcast();

  @override
  Stream<List<WorkoutPlan>> get planChanges => Stream.multi((listener) {
    final plans = super.planChanges.listen(listener.add);
    final changes = _notifications.stream.listen(listener.add);
    listener.onCancel = () async {
      await plans.cancel();
      await changes.cancel();
    };
  }, isBroadcast: true);

  @override
  WorkoutSync get planSync => _sync;
  @override
  WorkoutSync get sessionSync => _sync;
  @override
  bool get hasPendingWrites => _pending;
  @override
  bool get writeRejected => _rejected;

  void _notify() => _notifications.add(plans);

  @override
  Future<bool> saveSession(WorkoutSession session) async {
    sessionSaves++;
    _pending = true;
    await super.saveSession(session);
    _notify();
    return false;
  }

  @override
  Future<void> prepareLogout() async {
    if (_pending) throw TimeoutException('Pendência simulada');
  }

  Future<void> rejectSession() async {
    await deleteSession(sessions.single.id);
    _pending = false;
    _rejected = true;
    _sync = WorkoutSync.confirmed;
    _notify();
  }

  @override
  void dismissWriteRejection() {
    _rejected = false;
    _notify();
  }

  @override
  void dispose() {
    unawaited(_notifications.close());
    super.dispose();
  }
}

void main() {
  testWidgets('passes a saved plan through execution, history and profile', (
    tester,
  ) async {
    final provider = FakeAuthDataProvider();
    addTearDown(provider.close);
    await tester.pumpWidget(
      MyApp(
        initializeAuth: () async => provider,
        createWorkoutProvider: _workoutFake,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('LOGIN'), findsOneWidget);
    await _login(tester, 'a@example.com');

    await tester.tap(find.text('Inserir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Meu treino');
    await tester.enterText(find.byType(TextField).at(1), 'Corrida leve');
    await tester.enterText(find.byType(TextField).at(2), '10 min');
    await tester.ensureVisible(find.text('Salvar Treino'));
    await tester.tap(find.text('Salvar Treino'));
    await tester.pumpAndSettle();

    ScaffoldMessenger.of(tester.element(find.text('Salvar Treino')))
        .clearSnackBars();
    await tester.pumpAndSettle();
    final planSelector = find.byType(DropdownButton<String>);
    await tester.ensureVisible(planSelector);
    await tester.tap(planSelector);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Novo treino').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      isEmpty,
    );

    await tester.tap(planSelector);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Meu treino').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).controller!.text,
      'Corrida leve',
    );
    await tester.enterText(find.byType(TextField).at(2), '12 min');
    await tester.ensureVisible(find.text('Salvar Treino'));
    await tester.tap(find.text('Salvar Treino'));
    await tester.pumpAndSettle();
    ScaffoldMessenger.of(tester.element(find.text('Salvar Treino')))
        .clearSnackBars();
    await tester.pumpAndSettle();

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Início'));
    await tester.pumpAndSettle();
    expect(find.text('Meu treino'), findsOneWidget);
    await tester.tap(find.text('INICIAR'));
    await tester.pumpAndSettle();
    expect(find.text('Corrida leve'), findsOneWidget);
    expect(find.text('12 min'), findsOneWidget);
    await tester.tap(find.text('Pausar'));
    await tester.pumpAndSettle();
    expect(find.text('Retomar'), findsOneWidget);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    await tester.ensureVisible(find.text('CONCLUIR'));
    await tester.tap(find.text('CONCLUIR'));
    await tester.pumpAndSettle();
    expect(find.text('TREINO REGISTRADO!'), findsOneWidget);

    await tester.tap(find.text('Registros'));
    await tester.pumpAndSettle();
    final history = find.byType(ListView);
    await tester.scrollUntilVisible(
      find.text('Meu treino'),
      180,
      scrollable: find.descendant(
        of: history,
        matching: find.byType(Scrollable),
      ),
    );
    final row = find
        .ancestor(
          of: find.text('Meu treino'),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Row &&
                widget.children.any((child) => child is Transform),
          ),
        )
        .first;
    final checkbox = find.descendant(of: row, matching: find.byType(Checkbox));
    expect(tester.widget<Checkbox>(checkbox).value, isTrue);

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('5'), findsOneWidget);
    await tester.tap(find.text('Registros'));
    await tester.pumpAndSettle();
    await tester.tap(checkbox);
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(checkbox).value, isFalse);

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('4'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sair da Conta'));
    await tester.tap(find.text('Sair da Conta'));
    await tester.pumpAndSettle();
    expect(find.text('LOGIN'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Início'), findsNothing);

    await _login(tester, 'b@example.com');
    expect(find.text('Meu treino'), findsNothing);
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('b@example.com'), findsOneWidget);
    expect(find.text('a@example.com'), findsNothing);
  });

  testWidgets(
    'restores a session and removes an active private route on account change',
    (tester) async {
      final provider = FakeAuthDataProvider(
        currentUser: const AuthUser(uid: 'a', email: 'a@example.com'),
        emitInitial: false,
      );
      addTearDown(provider.close);
      final instances = <_TrackingProvider>[];
      await tester.pumpWidget(
        MyApp(
          initializeAuth: () async => provider,
          createWorkoutProvider: (_) {
            final instance = _TrackingProvider();
            instances.add(instance);
            return instance;
          },
        ),
      );
      await tester.pump();
      expect(find.text('Verificando a sessão…'), findsOneWidget);
      expect(find.text('Início'), findsNothing);

      provider.emit(provider.currentUser);
      await tester.pumpAndSettle();
      await tester.tap(find.text('INICIAR'));
      await tester.pumpAndSettle();
      expect(find.text('CONCLUIR'), findsOneWidget);

      provider.emit(const AuthUser(uid: 'b', email: 'b@example.com'));
      await tester.pumpAndSettle();
      expect(find.text('CONCLUIR'), findsNothing);
      expect(instances, hasLength(2));
      expect(instances.first.disposed, isTrue);
      expect(instances.last.disposed, isFalse);
      expect(find.text('Início'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(provider.cancellations, 1);
      expect(instances.last.disposed, isTrue);
    },
  );

  testWidgets('logout espera a fila e descarta o provider da conta', (
    tester,
  ) async {
    final auth = FakeAuthDataProvider(
      currentUser: const AuthUser(uid: 'a', email: 'a@example.com'),
    );
    final workouts = _TrackingProvider();
    addTearDown(auth.close);
    await tester.pumpWidget(
      MyApp(
        initializeAuth: () async => auth,
        createWorkoutProvider: (_) => workouts,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sair da Conta'));
    await tester.tap(find.text('Sair da Conta'));
    await tester.pump();
    expect(auth.currentUser?.uid, 'a');
    expect(workouts.disposed, isFalse);
    workouts.logout.complete();
    await tester.pumpAndSettle();
    expect(auth.currentUser, isNull);
    expect(find.text('LOGIN'), findsOneWidget);
    expect(workouts.disposed, isTrue);
  });

  testWidgets('cache vazio tem mensagem diferente de vazio confirmado', (
    tester,
  ) async {
    final auth = FakeAuthDataProvider(
      currentUser: const AuthUser(uid: 'a', email: 'a@example.com'),
    );
    final workouts = _OfflineProvider();
    addTearDown(auth.close);
    await tester.pumpWidget(
      MyApp(
        initializeAuth: () async => auth,
        createWorkoutProvider: (_) => workouts,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Dados do cache. Confirmação do servidor pendente.'),
      findsOneWidget,
    );
    expect(
      find.text('Nenhum plano disponível nos dados locais.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Registros'));
    await tester.pumpAndSettle();
    expect(
      find.text('Nenhum registro disponível nos dados locais.'),
      findsOneWidget,
    );
    workouts._sync = WorkoutSync.confirmed;
    workouts._notify();
    // A mudança do snapshot de sessões também atualiza o estado vazio.
    await workouts.deleteSession('inexistente');
    await tester.pumpAndSettle();
    expect(find.text('Dados confirmados pelo servidor.'), findsOneWidget);
    expect(find.text('Nenhum treino registrado.'), findsOneWidget);
  });

  testWidgets(
    'treino pendente libera a rota, bloqueia logout e reverte o indicador',
    (tester) async {
      final auth = FakeAuthDataProvider(
        currentUser: const AuthUser(uid: 'a', email: 'a@example.com'),
      );
      final workouts = _OfflineProvider(plans: [examplePlan]);
      addTearDown(auth.close);
      await tester.pumpWidget(
        MyApp(
          initializeAuth: () async => auth,
          createWorkoutProvider: (_) => workouts,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('INICIAR'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('CONCLUIR'));
      await tester.tap(find.text('CONCLUIR'));
      await tester.pumpAndSettle();
      expect(find.text('CONCLUIR'), findsNothing);
      expect(find.text('TREINO REGISTRADO!'), findsNothing);
      expect(workouts.sessionSaves, 1);
      expect(find.text('Alterações aguardando sincronização.'), findsOneWidget);
      ScaffoldMessenger.of(tester.element(find.text('Início'))).clearSnackBars();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);
      await tester.ensureVisible(find.text('Sair da Conta'));
      await tester.tap(find.text('Sair da Conta'));
      await tester.pumpAndSettle();
      expect(auth.currentUser?.uid, 'a');
      expect(find.textContaining('alterações foram mantidas'), findsOneWidget);
      expect(workouts.sessions, hasLength(1));

      await workouts.rejectSession();
      await tester.pumpAndSettle();
      expect(find.text('0'), findsOneWidget);
      expect(
        find.textContaining('alteração pendente foi recusada'),
        findsOneWidget,
      );
      await tester.tap(find.text('Dispensar'));
      await tester.pumpAndSettle();
      expect(find.text('Dados confirmados pelo servidor.'), findsOneWidget);
    },
  );

  testWidgets('recovers from initialization failure and exposes public forms', (
    tester,
  ) async {
    final provider = FakeAuthDataProvider();
    addTearDown(provider.close);
    var attempts = 0;
    await tester.pumpWidget(
      MyApp(
        createWorkoutProvider: _workoutFake,
        initializeAuth: () async {
          if (attempts++ == 0) throw StateError('Firebase indisponível');
          return provider;
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Inicializando o Firebase…'), findsNothing);
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    provider.failure = const AuthFailure('E-mail ou senha inválidos.');
    await _login(tester, 'a@example.com');
    expect(find.text('E-mail ou senha inválidos.'), findsOneWidget);
    expect(find.text('Início'), findsNothing);
    provider.failure = null;

    await tester.tap(find.text('Esqueci minha senha'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ENVIAR INSTRUÇÕES'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Se houver uma conta'), findsOneWidget);

    await tester.tap(find.text('Voltar ao login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Criar conta'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), 'senha-de-teste');
    await tester.enterText(find.byType(TextField).at(2), 'senha-de-teste');
    await tester.tap(find.text('CADASTRAR'));
    await tester.pumpAndSettle();
    expect(find.text('Início'), findsOneWidget);
  });
}
