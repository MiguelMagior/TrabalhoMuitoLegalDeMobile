import 'dart:async';

import '../model/workout_achievement.dart';
import '../model/workout_goal.dart';
import '../model/workout_plan.dart';
import '../model/workout_profile.dart';
import '../model/workout_session.dart';
import '../provider/workout_data_provider.dart';
import 'training_bloc.dart';

class OverviewBloc {
  OverviewBloc(this._provider, this._fallback, {DateTime Function()? now})
    : _now = now ?? DateTime.now {
    _profileSub = _provider.profileChanges.listen((_) => _publish());
    _plans = _provider.planChanges.listen((_) => _publish());
    _sessions = _provider.sessionChanges.listen((_) => _publish());
    _goals = _provider.goalChanges.listen((_) => _publish());
  }

  final WorkoutDataProvider _provider;
  final DateTime Function() _now;
  final WorkoutPlan? _fallback;
  final _changes = StreamController<void>.broadcast();
  late final StreamSubscription<WorkoutProfile?> _profileSub;
  late final StreamSubscription<List<WorkoutPlan>> _plans;
  late final StreamSubscription<List<WorkoutSession>> _sessions;
  late final StreamSubscription<List<WorkoutGoal>> _goals;
  String? _selectedId;

  Stream<void> get changes => _changes.stream;
  List<WorkoutPlan> get plans => _provider.plans;

  WorkoutSync get planSync => _provider.planSync;
  WorkoutSync get sessionSync => _provider.sessionSync;
  WorkoutSync get goalSync => _provider.goalSync;
  bool get hasPendingWrites => _provider.hasPendingWrites;
  bool get writeRejected => _provider.writeRejected;
  void dismissWriteRejection() => _provider.dismissWriteRejection();
  Future<void> retryReads() => _provider.retryReads();
  Future<void> prepareLogout() => _provider.prepareLogout();
  void resumeWrites() => _provider.resumeWrites();

  WorkoutProfile? get profile => _provider.profile;

  Future<bool> updateName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return false;
    try {
      return await _provider.saveProfileName(trimmed);
    } on Exception {
      return false;
    } on StateError {
      return false;
    }
  }

  Future<bool> updateBodyMetrics({double? weightKg, double? heightM}) async {
    try {
      return await _provider.saveBodyMetrics(
        weightKg: weightKg,
        heightM: heightM,
      );
    } on Exception {
      return false;
    } on StateError {
      return false;
    }
  }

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

  List<WorkoutPlan> get todayReminders {
    final today = _now().weekday;
    return plans
        .where((plan) => plan.alarmEnabled && plan.weekdays.contains(today))
        .toList(growable: false);
  }

  List<WorkoutAchievement> get achievements {
    final stats = summary;
    final completed = _provider.sessions.where((s) => s.completed && !s.isRest);
    final hasStrength = completed.any(
      (s) => s.category == WorkoutCategory.strength,
    );
    final hasCardio = completed.any(
      (s) => s.category == WorkoutCategory.cardio,
    );
    final hasFlexibility = completed.any(
      (s) => s.category == WorkoutCategory.flexibility,
    );
    final categoriesDone =
        (hasStrength ? 1 : 0) + (hasCardio ? 1 : 0) + (hasFlexibility ? 1 : 0);

    return [
      WorkoutAchievement(
        id: 'first-workout',
        title: 'Primeiro Passo',
        description: 'Conclua seu primeiro treino.',
        current: stats.total,
        target: 1,
      ),
      WorkoutAchievement(
        id: 'streak-3',
        title: 'Ritmo Constante',
        description: 'Alcance uma ofensiva de 3 dias seguidos.',
        current: stats.streak,
        target: 3,
      ),
      WorkoutAchievement(
        id: 'streak-7',
        title: 'Semana Imbatível',
        description: 'Mantenha 7 dias consecutivos de treino.',
        current: stats.streak,
        target: 7,
      ),
      WorkoutAchievement(
        id: 'total-10',
        title: 'Dedicação',
        description: 'Complete 10 treinos registrados.',
        current: stats.total,
        target: 10,
      ),
      WorkoutAchievement(
        id: 'total-25',
        title: 'Veterano',
        description: 'Complete 25 treinos registrados.',
        current: stats.total,
        target: 25,
      ),
      WorkoutAchievement(
        id: 'all-categories',
        title: 'Atleta Completo',
        description: 'Conclua treinos de Força, Cardio e Flexibilidade.',
        current: categoriesDone,
        target: 3,
        assetPath: 'assets/workouts/strength.png',
      ),
    ];
  }

  void _publish() {
    if (!_changes.isClosed) _changes.add(null);
  }

  void dispose() {
    unawaited(_profileSub.cancel());
    unawaited(_plans.cancel());
    unawaited(_sessions.cancel());
    unawaited(_goals.cancel());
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