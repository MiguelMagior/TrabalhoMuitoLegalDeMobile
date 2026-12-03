import 'dart:async';

import '../model/workout_plan.dart';
import '../provider/workout_data_provider.dart';

enum PlanSaveResult {
  saved,
  pending,
  missingName,
  missingStepName,
  tooManySteps,
  fieldsTooLong,
  failed,
  busy,
}

class PlanBloc {
  PlanBloc(this._provider) {
    _subscription = _provider.planChanges.listen((plans) {
      if (_unconfirmedCreation != null &&
          _provider.planSync != WorkoutSync.failed &&
          plans.every((plan) => plan.id != _unconfirmedCreation)) {
        if (_editingId == _unconfirmedCreation) _editingId = null;
        _unconfirmedCreation = null;
      }
      _publish();
    });
  }

  final WorkoutDataProvider _provider;
  final _changes = StreamController<void>.broadcast();
  late final StreamSubscription<List<WorkoutPlan>> _subscription;
  String? _editingId;
  String? _unconfirmedCreation;
  WorkoutCategory _category = WorkoutCategory.strength;
  final Set<int> _weekdays = {DateTime.monday, DateTime.friday};
  bool _alarmEnabled = false;
  bool _saving = false;

  Stream<void> get changes => _changes.stream;
  List<WorkoutPlan> get editablePlans => _provider.plans;
  String? get editingId => _editingId;
  WorkoutCategory get category => _category;
  Set<int> get weekdays => Set.unmodifiable(_weekdays);
  bool get alarmEnabled => _alarmEnabled;
  bool get saving => _saving;

  void edit(WorkoutPlan? plan) {
    if (_saving) return;
    _editingId = plan?.id;
    _category = plan?.category ?? WorkoutCategory.strength;
    _weekdays
      ..clear()
      ..addAll(plan?.weekdays ?? [DateTime.monday, DateTime.friday]);
    _alarmEnabled = plan?.alarmEnabled ?? false;
    _publish();
  }

  void selectCategory(WorkoutCategory category) {
    _category = category;
    _publish();
  }

  void toggleDay(int day) {
    if (!_weekdays.remove(day)) _weekdays.add(day);
    _publish();
  }

  void setAlarm(bool value) {
    _alarmEnabled = value;
    _publish();
  }

  Future<PlanSaveResult> togglePlanAlarm(WorkoutPlan plan, bool enabled) async {
    if (_saving) return PlanSaveResult.busy;
    _saving = true;
    _publish();
    try {
      final result = await _provider.savePlan(
        id: plan.id,
        name: plan.name,
        category: plan.category,
        weekdays: plan.weekdays,
        steps: plan.steps,
        alarmEnabled: enabled,
      );
      if (_editingId == plan.id) _alarmEnabled = enabled;
      return result.confirmed ? PlanSaveResult.saved : PlanSaveResult.pending;
    } on Exception {
      return PlanSaveResult.failed;
    } on StateError {
      return PlanSaveResult.failed;
    } finally {
      _saving = false;
      _publish();
    }
  }

  Future<PlanSaveResult> save(String name, List<WorkoutStep> steps) async {
    if (_saving) return PlanSaveResult.busy;
    final title = name.trim();
    if (title.isEmpty) return PlanSaveResult.missingName;
    if (steps.isEmpty || steps.any((step) => step.name.trim().isEmpty)) {
      return PlanSaveResult.missingStepName;
    }
    if (steps.length > 12) return PlanSaveResult.tooManySteps;

    if (title.length > 80 ||
        steps.any(
          (step) =>
              step.name.trim().length > 80 || step.detail.trim().length > 500,
        )) {
      return PlanSaveResult.fieldsTooLong;
    }

    _saving = true;
    _publish();
    try {
      final creating = _editingId == null;
      final result = await _provider.savePlan(
        id: _editingId,
        name: title,
        category: _category,
        weekdays: _weekdays.toList()..sort(),
        steps: steps
            .map((step) => WorkoutStep(step.name.trim(), step.detail.trim()))
            .toList(),
        alarmEnabled: _alarmEnabled,
      );
      _editingId = result.plan.id;
      if (creating && !result.confirmed) _unconfirmedCreation = _editingId;
      return result.confirmed ? PlanSaveResult.saved : PlanSaveResult.pending;
    } on Exception {
      return PlanSaveResult.failed;
    } on StateError {
      return PlanSaveResult.failed;
    } finally {
      _saving = false;
      _publish();
    }
  }

  Future<bool> deletePlan(String id) async {
    if (_saving) return false;
    _saving = true;
    _publish();
    try {
      await _provider.deletePlan(id);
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
    unawaited(_subscription.cancel());
    unawaited(_changes.close());
  }
}