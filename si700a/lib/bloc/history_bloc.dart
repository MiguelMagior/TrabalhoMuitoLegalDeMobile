import 'dart:async';

import '../model/workout_session.dart';
import '../provider/workout_data_provider.dart';

class HistoryBloc {
  HistoryBloc(this._provider) {
    _subscription = _provider.sessionChanges.listen((_) => _publish());
  }

  final WorkoutDataProvider _provider;
  final _changes = StreamController<List<WorkoutSession>>.broadcast();
  late final StreamSubscription<List<WorkoutSession>> _subscription;
  DateTime? _date;

  DateTime? get date => _date;
  Stream<List<WorkoutSession>> get changes => _changes.stream;

  List<WorkoutSession> get records {
    final date = _date;
    if (date == null) return _provider.sessions;
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day + 1);
    return _provider.sessions
        .where((session) {
          final time = session.startedAt;
          return !time.isBefore(start) && time.isBefore(end);
        })
        .toList(growable: false);
  }

  void filter(DateTime? date) {
    _date = date;
    _publish();
  }

  void _publish() => _changes.add(records);

  Future<void> setCompleted(String id, bool value) =>
      _provider.setCompleted(id, value);

  void dispose() {
    unawaited(_subscription.cancel());
    unawaited(_changes.close());
  }
}
