import 'dart:async';

import '../model/workout_plan.dart';
import '../model/workout_profile.dart';
import '../model/workout_session.dart';

enum WorkoutSync { loading, cached, pending, confirmed, failed }

abstract interface class WorkoutDataProvider {
  WorkoutSync get planSync;
  WorkoutSync get sessionSync;
  bool get hasPendingWrites;
  Future<void> retryReads();
  Future<void> prepareLogout();
  void resumeWrites();
  void dispose();
  Future<void> deletePlan(String id);
  Future<void> deleteSession(String id);
  WorkoutProfile? get profile;
  List<WorkoutPlan> get plans;
  List<WorkoutSession> get sessions;
  Stream<List<WorkoutPlan>> get planChanges;
  Stream<List<WorkoutSession>> get sessionChanges;

  Future<WorkoutPlan> savePlan({
    String? id,
    required String name,
    required WorkoutCategory category,
    required Iterable<int> weekdays,
    required Iterable<WorkoutStep> steps,
    required bool alarmEnabled,
  });

  String newSessionId();
  Future<void> saveSession(WorkoutSession session);
  Future<void> setCompleted(String id, bool completed);
}

class InMemoryWorkoutDataProvider implements WorkoutDataProvider {
  InMemoryWorkoutDataProvider({
    this.profile,
    Iterable<WorkoutPlan> plans = const [],
    Iterable<WorkoutSession> sessions = const [],
  }) : _plans = {for (final plan in plans) plan.id: plan},
       _sessions = {for (final session in sessions) session.id: session};

  @override
  final WorkoutProfile? profile;

  final Map<String, WorkoutPlan> _plans;
  final Map<String, WorkoutSession> _sessions;
  final _planChanges = StreamController<List<WorkoutPlan>>.broadcast();
  final _sessionChanges = StreamController<List<WorkoutSession>>.broadcast();
  @override
  WorkoutSync get planSync => WorkoutSync.confirmed;

  @override
  WorkoutSync get sessionSync => WorkoutSync.confirmed;

  @override
  bool get hasPendingWrites => false;

  @override
  Future<void> retryReads() async {}

  @override
  Future<void> prepareLogout() async {}

  @override
  void resumeWrites() {}

  int _nextPlan = 0;
  int _nextSession = 0;

  @override
  List<WorkoutPlan> get plans => List.unmodifiable(_plans.values);

  @override
  List<WorkoutSession> get sessions => List.unmodifiable(_sessions.values);

  @override
  Stream<List<WorkoutPlan>> get planChanges => _planChanges.stream;

  @override
  Stream<List<WorkoutSession>> get sessionChanges => _sessionChanges.stream;

  @override
  Future<WorkoutPlan> savePlan({
    String? id,
    required String name,
    required WorkoutCategory category,
    required Iterable<int> weekdays,
    required Iterable<WorkoutStep> steps,
    required bool alarmEnabled,
  }) async {
    if (id == null) {
      do {
        id = 'plan-${++_nextPlan}';
      } while (_plans.containsKey(id));
    } else if (!_plans.containsKey(id)) {
      throw StateError('Plano indisponível');
    }

    final plan = WorkoutPlan(
      id: id,
      name: name,
      category: category,
      weekdays: weekdays,
      steps: steps,
      alarmEnabled: alarmEnabled,
    );
    _plans[id] = plan;
    _planChanges.add(plans);
    return plan;
  }

  @override
  String newSessionId() {
    String id;
    do {
      id = 'session-${++_nextSession}';
    } while (_sessions.containsKey(id));
    return id;
  }

  @override
  Future<void> saveSession(WorkoutSession session) async {
    _sessions[session.id] = session;
    _sessionChanges.add(sessions);
  }

  @override
  Future<void> setCompleted(String id, bool completed) async {
    final session = _sessions[id];
    if (session == null) {
      throw StateError('Registro indisponível');
    }
    _sessions[id] = session.withCompletion(completed);
    _sessionChanges.add(sessions);
  }

  @override
  Future<void> deletePlan(String id) async {
    _plans.remove(id);
    _planChanges.add(plans);
  }

  @override
  Future<void> deleteSession(String id) async {
    _sessions.remove(id);
    _sessionChanges.add(sessions);
  }

  @override
  void dispose() {
    unawaited(_planChanges.close());
    unawaited(_sessionChanges.close());
  }
}
