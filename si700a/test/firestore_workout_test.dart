import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:si700a/bloc/history_bloc.dart';
import 'package:si700a/bloc/overview_bloc.dart';
import 'package:si700a/bloc/plan_bloc.dart';
import 'package:si700a/model/workout_plan.dart';
import 'package:si700a/model/workout_session.dart';
import 'package:si700a/provider/firestore_workout_data_provider.dart';
import 'package:si700a/provider/workout_data_provider.dart';

void main() {
  test('converte datas do Firestore e preserva título, categoria e IDs', () {
    final startedAt = DateTime.utc(2026, 11, 20, 9, 0, 0, 123);
    final session = WorkoutSession(
      id: 'session-1',
      planId: 'plan-1',
      title: 'Alongamento',
      category: WorkoutCategory.flexibility,
      startedAt: startedAt,
      endedAt: startedAt.add(const Duration(seconds: 3)),
      completed: true,
      durationSeconds: 3,
    );
    final data = FirestoreWorkoutCodec.writeSession(session);
    expect(data['startedAt'], isA<Timestamp>());
    expect(data['endedAt'], isA<Timestamp>());
    final restored = FirestoreWorkoutCodec.readSession(session.id, data);
    expect(restored.id, session.id);
    expect(restored.startedAt.isAtSameMomentAs(session.startedAt), isTrue);
    expect(restored.endedAt.isAtSameMomentAs(session.endedAt), isTrue);
    expect(FirestoreWorkoutCodec.writeSession(restored), data);
  });

  test(
    'exclusão de plano preserva a sessão e sua exclusão altera o resumo',
    () async {
      final provider = InMemoryWorkoutDataProvider();
      addTearDown(provider.dispose);
      final plans = PlanBloc(provider);
      final history = HistoryBloc(provider);
      final overview = OverviewBloc(provider, null);
      addTearDown(plans.dispose);
      addTearDown(history.dispose);
      addTearDown(overview.dispose);
      expect(
        await plans.save('Força', const [WorkoutStep('Flexão', '')]),
        PlanSaveResult.saved,
      );
      final plan = overview.selectedPlan!;
      final training = overview.startTraining(plan);
      addTearDown(training.dispose);
      await training.finish();
      final session = history.records.single;

      expect(await plans.deletePlan(plan.id), isTrue);
      expect(overview.selectedPlan, isNull);
      expect(history.records.single.title, 'Força');
      expect(history.records.single.planId, plan.id);
      expect(overview.summary.total, 1);

      await history.deleteSession(session.id);
      expect(history.records, isEmpty);
      expect(overview.summary.total, 0);
    },
  );

  test(
    'falha de edição de registro libera o controle para nova tentativa',
    () async {
      final provider = InMemoryWorkoutDataProvider();
      final history = HistoryBloc(provider);
      addTearDown(provider.dispose);
      addTearDown(history.dispose);
      final failed = history.setCompleted('indisponível', true);
      expect(history.writing('indisponível'), isTrue);
      await expectLater(failed, throwsStateError);
      expect(history.writing('indisponível'), isFalse);
    },
  );
}
