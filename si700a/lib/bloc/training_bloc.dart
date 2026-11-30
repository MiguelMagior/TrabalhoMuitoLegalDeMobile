import 'dart:async';

import '../model/workout_plan.dart';
import '../model/workout_session.dart';
import '../provider/workout_data_provider.dart';

enum TrainingResult { saved, pending, failed, busy }

class TrainingBloc {
  TrainingBloc(
    this._provider,
    this.plan, {
    DateTime Function()? now,
    Stopwatch? stopwatch,
  }) : _now = now ?? DateTime.now,
       _stopwatch = stopwatch ?? Stopwatch(),
       _sessionId = _provider.newSessionId() {
    startedAt = _now();
    _start();
  }

  final WorkoutDataProvider _provider;
  final WorkoutPlan plan;
  final DateTime Function() _now;
  final Stopwatch _stopwatch;
  final String _sessionId;
  final _changes = StreamController<void>.broadcast();
  final _checkedSteps = <int>{};
  Timer? _timer;
  late final DateTime startedAt;
  bool _saving = false;
  WorkoutSession? _session;
  bool _saved = false;

  Stream<void> get changes => _changes.stream;
  bool get isRunning => _stopwatch.isRunning;
  bool get saving => _saving;
  Duration get elapsed => _stopwatch.elapsed;
  bool isChecked(int index) => _checkedSteps.contains(index);

  void toggleTimer() {
    if (_session != null) return;
    if (isRunning) {
      _pause();
    } else {
      _start();
    }
    _publish();
  }

  void setStepChecked(int index, bool checked) {
    if (_session != null || index < 0 || index >= plan.steps.length) return;
    if (checked) {
      _checkedSteps.add(index);
    } else {
      _checkedSteps.remove(index);
    }
    _publish();
  }

  Future<TrainingResult> finish() async {
    if (_saving || _saved) return TrainingResult.busy;
    _pause();
    final currentTime = _now();
    final minimumEnd = startedAt.add(elapsed);
    _session ??= WorkoutSession(
      id: _sessionId,
      planId: plan.id,
      title: plan.name,
      category: plan.category,
      startedAt: startedAt,
      endedAt: currentTime.isBefore(minimumEnd) ? minimumEnd : currentTime,
      durationSeconds: elapsed.inSeconds,
      completed: true,
    );
    _saving = true;
    _publish();
    try {
      final confirmed = await _provider.saveSession(_session!);
      _saved = true;
      return confirmed ? TrainingResult.saved : TrainingResult.pending;
    } on Exception {
      return TrainingResult.failed;
    } on StateError {
      return TrainingResult.failed;
    } finally {
      _saving = false;
      _publish();
    }
  }

  void _start() {
    _stopwatch.start();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _publish());
  }

  void _pause() {
    _timer?.cancel();
    _stopwatch.stop();
  }

  void _publish() {
    if (!_changes.isClosed) _changes.add(null);
  }

  void dispose() {
    _pause();
    unawaited(_changes.close());
  }
}
