import 'package:flutter_test/flutter_test.dart';
import 'package:si700a/bloc/auth_bloc.dart';
import 'package:si700a/bloc/history_bloc.dart';
import 'package:si700a/bloc/overview_bloc.dart';
import 'package:si700a/bloc/plan_bloc.dart';
import 'package:si700a/bloc/training_bloc.dart';
import 'package:si700a/model/workout_plan.dart';
import 'package:si700a/model/workout_session.dart';
import 'package:si700a/provider/workout_data_provider.dart';
import 'package:si700a/provider/workout_examples.dart';

import 'fake_auth_data_provider.dart';

void main() {
  late InMemoryWorkoutDataProvider data;

  setUp(() {
    data = InMemoryWorkoutDataProvider();
    addTearDown(data.dispose);
  });

  test(
    'validates, creates and edits a plan without creating a session',
    () async {
      final bloc = PlanBloc(data);
      addTearDown(bloc.dispose);
      const steps = [WorkoutStep(' Corrida ', ' 10 min ')];

      expect(await bloc.save('', steps), PlanSaveResult.missingName);
      expect(await bloc.save('Treino', []), PlanSaveResult.missingStepName);
      expect(data.plans, isEmpty);

      bloc.selectCategory(WorkoutCategory.cardio);
      final emission = data.planChanges.first;
      expect(await bloc.save(' Treino ', steps), PlanSaveResult.saved);
      final plan = (await emission).single;
      expect(plan.id, bloc.editingId);
      expect(plan.name, 'Treino');
      expect(plan.category, WorkoutCategory.cardio);
      expect(plan.weekdays, [DateTime.monday, DateTime.friday]);
      expect(plan.steps.single.name, 'Corrida');
      expect(
        WorkoutPlan.fromMap(plan.id, plan.toMap()).toMap(),
        equals(plan.toMap()),
      );

      expect(await bloc.save('Treino editado', steps), PlanSaveResult.saved);
      expect(data.plans.single.id, plan.id);
      expect(data.plans.single.name, 'Treino editado');
      expect(data.sessions, isEmpty);
    },
  );

  test(
    'filters by local calendar day and updates overview from history',
    () async {
      final history = HistoryBloc(data);
      final day = DateTime(2026, 11, 27, 23, 59);
      final overview = OverviewBloc(data, examplePlan, now: () => day);
      addTearDown(history.dispose);
      addTearDown(overview.dispose);
      final nextDay = DateTime(2026, 11, 28);
      await data.saveSession(_session('today', day));
      await data.saveSession(_session('tomorrow', nextDay));

      history.filter(day);
      expect(history.records.map((session) => session.id), ['today']);
      expect(overview.summary.total, 2);

      final summaryChanged = overview.changes.first;
      final historyChanged = history.changes.firstWhere(
        (records) => records.length == 1 && !records.single.completed,
      );
      await history.setCompleted('today', false);
      await historyChanged;
      await summaryChanged;
      expect(overview.summary.total, 1);
      expect(overview.summary.completedDays, {DateTime.saturday});
      history.filter(null);
      expect(history.records, hasLength(2));
      await expectLater(data.setCompleted('unknown', true), throwsStateError);
    },
  );

  test(
    'finishing a selected plan creates exactly one historical session',
    () async {
      final planning = PlanBloc(data);
      final history = HistoryBloc(data);
      final overview = OverviewBloc(data, examplePlan);
      addTearDown(planning.dispose);
      addTearDown(history.dispose);
      addTearDown(overview.dispose);

      expect(overview.selectedPlan, examplePlan);
      await planning.save('Plano pessoal', const [
        WorkoutStep('Corrida', '5 min'),
      ]);
      final plan = overview.selectedPlan!;
      expect(plan.name, 'Plano pessoal');
      expect(data.sessions, isEmpty);

      final training = overview.startTraining(plan);
      addTearDown(training.dispose);
      training.setStepChecked(0, true);
      expect(training.isChecked(0), isTrue);
      final change = history.changes.first;
      final finish = training.finish();
      expect(await training.finish(), TrainingResult.busy);
      expect(await finish, TrainingResult.saved);

      final session = (await change).single;
      expect(session.planId, plan.id);
      expect(session.completed, isTrue);
      expect(session.title, 'Plano pessoal');
      expect(
        WorkoutSession.fromMap(session.id, session.toMap()).toMap(),
        session.toMap(),
      );
      expect(data.sessions, hasLength(1));
    },
  );

  testWidgets('timer emits while running and freezes during pause', (
    tester,
  ) async {
    final clock = _TestStopwatch();
    final training = TrainingBloc(data, examplePlan, stopwatch: clock);
    var emissions = 0;
    var closed = false;
    training.changes.listen((_) => emissions++, onDone: () => closed = true);

    clock.advance(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 2));
    expect(emissions, 2);
    expect(training.elapsed.inSeconds, 2);

    training.toggleTimer();
    await tester.pump();
    clock.advance(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 3));
    expect(emissions, 3);
    expect(training.isRunning, isFalse);
    expect(training.elapsed.inSeconds, 2);

    training.toggleTimer();
    clock.advance(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(training.isRunning, isTrue);
    expect(training.elapsed.inSeconds, 3);

    training.dispose();
    final before = emissions;
    await tester.pump(const Duration(seconds: 2));
    expect(emissions, before);
    expect(closed, isTrue);
  });

  test(
    'opens and closes private access from provider session events',
    () async {
      final provider = FakeAuthDataProvider();
      final auth = AuthBloc(provider);
      addTearDown(() async {
        await auth.dispose();
        await provider.close();
      });

      expect(auth.state.session, AuthSession.checking);
      await pumpEventQueue();
      expect(auth.state.session, AuthSession.signedOut);
      await auth.signIn('aluno@example.com', 'senha-de-teste');
      await pumpEventQueue();
      expect(auth.state.session, AuthSession.signedIn);
      await auth.signOut();
      await pumpEventQueue();
      expect(auth.state.session, AuthSession.signedOut);
    },
  );
}

WorkoutSession _session(String id, DateTime date) => WorkoutSession(
  id: id,
  planId: examplePlan.id,
  title: 'Corrida',
  category: WorkoutCategory.cardio,
  startedAt: date,
  endedAt: date.add(const Duration(minutes: 5)),
  durationSeconds: 300,
  completed: true,
);

class _TestStopwatch implements Stopwatch {
  Duration _elapsed = Duration.zero;

  @override
  bool isRunning = false;
  @override
  Duration get elapsed => _elapsed;
  @override
  int get elapsedTicks => elapsedMicroseconds;
  @override
  int get elapsedMilliseconds => elapsed.inMilliseconds;
  @override
  int get elapsedMicroseconds => elapsed.inMicroseconds;
  @override
  int get frequency => Duration.microsecondsPerSecond;

  @override
  void start() => isRunning = true;

  @override
  void stop() => isRunning = false;

  @override
  void reset() => _elapsed = Duration.zero;

  void advance(Duration delta) {
    if (isRunning) _elapsed += delta;
  }
}
