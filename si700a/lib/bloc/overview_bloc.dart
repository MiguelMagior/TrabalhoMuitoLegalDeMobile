import 'dart:async';

import '../model/workout_plan.dart';
import '../model/workout_profile.dart';
import '../model/workout_session.dart';
import '../provider/workout_data_provider.dart';
import 'training_bloc.dart';

class OverviewBloc {
  OverviewBloc(this._provider, this._fallback, {DateTime Function()? now})
    : _now = now ?? DateTime.now {
    _plans = _provider.planChanges.listen((_) => _publish());
    _sessions = _provider.sessionChanges.listen((_) => _publish());
  }

  final WorkoutDataProvider _provider;
  final DateTime Function() _now;
  final WorkoutPlan? _fallback;
  final _changes = StreamController<void>.broadcast();
  late final StreamSubscription<List<WorkoutPlan>> _plans;
  late final StreamSubscription<List<WorkoutSession>> _sessions;
  String? _selectedId;

  Stream<void> get changes => _changes.stream;
  List<WorkoutPlan> get plans => _provider.plans;

  WorkoutSync get planSync => _provider.planSync;
  WorkoutSync get sessionSync => _provider.sessionSync;
  bool get hasPendingWrites => _provider.hasPendingWrites;
  bool get writeRejected => _provider.writeRejected;
  void dismissWriteRejection() => _provider.dismissWriteRejection();
  Future<void> retryReads() => _provider.retryReads();
  Future<void> prepareLogout() => _provider.prepareLogout();
  void resumeWrites() => _provider.resumeWrites();

  WorkoutProfile? get profile => _provider.profile;

  WorkoutPlan? get selectedPlan {
    final day = _now().weekday;
    WorkoutPlan? scheduled;
    for (final plan in plans) {
      if (plan.id == _selectedId) return plan;
      if (scheduled == null && plan.weekdays.contains(day)) scheduled = plan;
    }
    return scheduled ?? plans.firstOrNull ?? _fallback;
  }

  void selectPlan(String id) {
    _selectedId = id;
    _publish();
  }

  TrainingBloc startTraining(WorkoutPlan plan) => TrainingBloc(_provider, plan);

  WorkoutSummary get summary {
    final today = _now();
    final sunday = DateTime(
      today.year,
      today.month,
      today.day - today.weekday % 7,
    );
    final nextSunday = DateTime(sunday.year, sunday.month, sunday.day + 7);
    final days = <DateTime>{};
    final weekDays = <int>{};
    final categories = <WorkoutCategory, int>{};
    var total = 0;
    var weekTotal = 0;
    var seconds = 0;

    for (final session in _provider.sessions) {
      if (!session.completed || session.isRest) continue;
      total++;
      final started = session.startedAt.toLocal();
      days.add(DateTime(started.year, started.month, started.day));
      if (!started.isBefore(sunday) && started.isBefore(nextSunday)) {
        weekTotal++;
        seconds += session.durationSeconds;
        weekDays.add(started.weekday);
        categories.update(
          session.category,
          (count) => count + 1,
          ifAbsent: () => 1,
        );
      }
    }

    var streak = 0;
    var day = DateTime(today.year, today.month, today.day);
    if (!days.contains(day)) day = DateTime(day.year, day.month, day.day - 1);
    while (days.contains(day)) {
      streak++;
      day = DateTime(day.year, day.month, day.day - 1);
    }

    return WorkoutSummary(
      total: total,
      weekTotal: weekTotal,
      weekDuration: Duration(seconds: seconds),
      today: today.weekday,
      completedDays: Set.unmodifiable(weekDays),
      categories: Map.unmodifiable(categories),
      streak: streak,
    );
  }

  void _publish() => _changes.add(null);

  void dispose() {
    unawaited(_plans.cancel());
    unawaited(_sessions.cancel());
    unawaited(_changes.close());
  }
}

class WorkoutSummary {
  const WorkoutSummary({
    required this.total,
    required this.weekTotal,
    required this.weekDuration,
    required this.today,
    required this.completedDays,
    required this.categories,
    required this.streak,
  });

  final int total;
  final int weekTotal;
  final Duration weekDuration;
  final int today;
  final Set<int> completedDays;
  final Map<WorkoutCategory, int> categories;
  final int streak;
}
