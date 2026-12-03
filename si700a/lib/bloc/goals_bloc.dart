import 'dart:async';

import '../model/workout_goal.dart';
import '../provider/workout_data_provider.dart';
import 'overview_bloc.dart';

enum GoalSaveResult {
  saved,
  pending,
  missingTitle,
  titleTooLong,
  invalidTarget,
  failed,
  busy,
}

class GoalProgress {
  const GoalProgress({
    required this.goal,
    required this.current,
    double? ratio,
    bool? completed,
    String? progressText,
  }) : _ratio = ratio,
       _completed = completed,
       _progressText = progressText;

  final WorkoutGoal goal;
  final int current;
  final double? _ratio;
  final bool? _completed;
  final String? _progressText;

  bool get completed => _completed ?? (current >= goal.target);
  double get ratio =>
      _ratio ??
      (goal.target <= 0 ? 1.0 : (current / goal.target).clamp(0.0, 1.0));
  String? get progressText => _progressText;
}

class GoalsBloc {
  GoalsBloc(this._provider, this._overview) {
    _goalSub = _provider.goalChanges.listen((_) => _publish());
    _overviewSub = _overview.changes.listen((_) => _publish());
  }

  final WorkoutDataProvider _provider;
  final OverviewBloc _overview;
  final _changes = StreamController<void>.broadcast();
  late final StreamSubscription<List<WorkoutGoal>> _goalSub;
  late final StreamSubscription<void> _overviewSub;

  String? _editingId;
  GoalMetric _metric = GoalMetric.weeklySessions;
  bool _saving = false;

  Stream<void> get changes => _changes.stream;
  WorkoutSync get sync => _provider.goalSync;
  String? get editingId => _editingId;
  GoalMetric get metric => _metric;
  bool get saving => _saving;

  WorkoutGoal? get weightGoal {
    for (final goal in _provider.goals) {
      if (goal.metric == GoalMetric.targetWeight) return goal;
    }
    return null;
  }

  List<GoalProgress> get items {
    final summary = _overview.summary;
    final weightKg = _overview.profile?.weightKg;
    return _provider.goals
        .map((goal) {
          if (goal.metric == GoalMetric.targetWeight) {
            if (weightKg == null) {
              return GoalProgress(
                goal: goal,
                current: 0,
                ratio: 0.0,
                completed: false,
                progressText:
                    'Peso alvo: — / ${goal.target} kg (registre seu peso no Perfil)',
              );
            }
            final target = goal.target.toDouble();
            final ratio = target <= 0
                ? 1.0
                : (weightKg <= target ? weightKg / target : target / weightKg)
                      .clamp(0.0, 1.0);
            final completed = (weightKg - target).abs() <= 0.5;
            return GoalProgress(
              goal: goal,
              current: weightKg.round(),
              ratio: ratio,
              completed: completed,
              progressText:
                  'Peso atual: ${weightKg.toStringAsFixed(1)} kg • Alvo: ${goal.target} kg',
            );
          }
          final current = switch (goal.metric) {
            GoalMetric.weeklySessions => summary.weekTotal,
            GoalMetric.weeklyMinutes => summary.weekDuration.inMinutes,
            GoalMetric.streakDays => summary.streak,
            GoalMetric.totalSessions => summary.total,
            GoalMetric.targetWeight => 0,
          };
          return GoalProgress(goal: goal, current: current);
        })
        .toList(growable: false);
  }

  void edit(WorkoutGoal? goal) {
    if (_saving) return;
    _editingId = goal?.id;
    _metric = goal?.metric ?? GoalMetric.weeklySessions;
    _publish();
  }

  void selectMetric(GoalMetric value) {
    _metric = value;
    _publish();
  }

  Future<GoalSaveResult> saveWeightGoal(int targetKg) async {
    if (_saving) return GoalSaveResult.busy;
    if (targetKg < 20 || targetKg > 350) return GoalSaveResult.invalidTarget;
    _saving = true;
    _publish();
    try {
      final existing = weightGoal;
      final result = await _provider.saveGoal(
        id: existing?.id,
        title: existing?.title ?? 'Meta de peso',
        metric: GoalMetric.targetWeight,
        target: targetKg,
      );
      return result.confirmed ? GoalSaveResult.saved : GoalSaveResult.pending;
    } on Exception {
      return GoalSaveResult.failed;
    } on StateError {
      return GoalSaveResult.failed;
    } finally {
      _saving = false;
      _publish();
    }
  }

  Future<GoalSaveResult> save(String rawTitle, String rawTarget) async {
    if (_saving) return GoalSaveResult.busy;
    final title = rawTitle.trim();
    if (title.isEmpty) return GoalSaveResult.missingTitle;
    if (title.length > 80) return GoalSaveResult.titleTooLong;
    final target = int.tryParse(rawTarget.trim());
    if (target == null || target < 1 || target > 10000) {
      return GoalSaveResult.invalidTarget;
    }

    _saving = true;
    _publish();
    try {
      final result = await _provider.saveGoal(
        id: _editingId,
        title: title,
        metric: _metric,
        target: target,
      );
      _editingId = null;
      return result.confirmed ? GoalSaveResult.saved : GoalSaveResult.pending;
    } on Exception {
      return GoalSaveResult.failed;
    } on StateError {
      return GoalSaveResult.failed;
    } finally {
      _saving = false;
      _publish();
    }
  }

  Future<bool> deleteGoal(String id) async {
    if (_saving) return false;
    _saving = true;
    _publish();
    try {
      await _provider.deleteGoal(id);
      if (_editingId == id) _editingId = null;
      return true;
    } on Exception {
      return false;
    } on StateError {
      return false;
    } finally {
      _saving = false;
      _publish();
    }
  }

  void _publish() {
    if (!_changes.isClosed) _changes.add(null);
  }

  void dispose() {
    unawaited(_goalSub.cancel());
    unawaited(_overviewSub.cancel());
    unawaited(_changes.close());
  }
}
