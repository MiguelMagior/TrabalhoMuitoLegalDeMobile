import 'dart:async';

import '../model/workout_goal.dart';
import '../model/workout_plan.dart';
import '../model/workout_profile.dart';
import '../model/workout_session.dart';

enum WorkoutSync { loading, cached, pending, confirmed, failed }

abstract interface class WorkoutDataProvider {
  WorkoutSync get planSync;
  WorkoutSync get sessionSync;
  WorkoutSync get goalSync;
  bool get hasPendingWrites;
  bool get writeRejected;
  void dismissWriteRejection();
  Future<void> retryReads();
  Future<void> prepareLogout();
  void resumeWrites();
  void dispose();
  Future<bool> deletePlan(String id);
  Future<bool> deleteSession(String id);
  Future<bool> deleteGoal(String id);
  WorkoutProfile? get profile;
  Stream<WorkoutProfile?> get profileChanges;
  List<WorkoutPlan> get plans;
  List<WorkoutSession> get sessions;
  List<WorkoutGoal> get goals;
  Stream<List<WorkoutPlan>> get planChanges;
  Stream<List<WorkoutSession>> get sessionChanges;
  Stream<List<WorkoutGoal>> get goalChanges;

  Future<bool> saveProfileName(String name);
  Future<bool> saveBodyMetrics({double? weightKg, double? heightM});

  Future<({WorkoutPlan plan, bool confirmed})> savePlan({
    String? id,
    required String name,
    required WorkoutCategory category,
    required Iterable<int> weekdays,
    required Iterable<WorkoutStep> steps,
    required bool alarmEnabled,
  });

  Future<({WorkoutGoal goal, bool confirmed})> saveGoal({
    String? id,
    required String title,
    required GoalMetric metric,
    required int target,
  });

  String newSessionId();
  Future<bool> saveSession(WorkoutSession session);
  Future<bool> setCompleted(String id, bool completed);
}

class InMemoryWorkoutDataProvider implements WorkoutDataProvider {
  InMemoryWorkoutDataProvider({
    WorkoutProfile? profile,
    Iterable<WorkoutPlan> plans = const [],
    Iterable<WorkoutSession> sessions = const [],
    Iterable<WorkoutGoal> goals = const [],
  }) : _profile = profile,
       _plans = {for (final plan in plans) plan.id: plan},
       _sessions = {for (final session in sessions) session.id: session},
       _goals = {for (final goal in goals) goal.id: goal};

  WorkoutProfile? _profile;

  @override
  WorkoutProfile? get profile => _profile;

  final Map<String, WorkoutPlan> _plans;
  final Map<String, WorkoutSession> _sessions;
  final Map<String, WorkoutGoal> _goals;
  final _profileChanges = StreamController<WorkoutProfile?>.broadcast();
  final _planChanges = StreamController<List<WorkoutPlan>>.broadcast();
  final _sessionChanges = StreamController<List<WorkoutSession>>.broadcast();
  final _goalChanges = StreamController<List<WorkoutGoal>>.broadcast();

  @override
  WorkoutSync get planSync => WorkoutSync.confirmed;
  @override
  WorkoutSync get sessionSync => WorkoutSync.confirmed;
  @override
  WorkoutSync get goalSync => WorkoutSync.confirmed;

  @override
  bool get hasPendingWrites => false;
  @override
  bool get writeRejected => false;
  @override
  void dismissWriteRejection() {}
  @override
  Future<void> retryReads() async {}
  @override
  Future<void> prepareLogout() async {}
  @override
  void resumeWrites() {}

  int _nextPlan = 0;
  int _nextSession = 0;
  int _nextGoal = 0;

  @override
  List<WorkoutPlan> get plans => List.unmodifiable(_plans.values);
  @override
  List<WorkoutSession> get sessions => List.unmodifiable(_sessions.values);
  @override
  List<WorkoutGoal> get goals => List.unmodifiable(_goals.values);

  @override
  Stream<WorkoutProfile?> get profileChanges => _profileChanges.stream;
  @override
  Stream<List<WorkoutPlan>> get planChanges => _planChanges.stream;
  @override
  Stream<List<WorkoutSession>> get sessionChanges => _sessionChanges.stream;
  @override
  Stream<List<WorkoutGoal>> get goalChanges => _goalChanges.stream;

  @override
  Future<bool> saveProfileName(String name) async {
    final current =
        _profile ?? const WorkoutProfile(name: 'Nome do Usuário', email: '');
    _profile = current.copyWith(name: name);
    _profileChanges.add(_profile);
    return true;
  }

  @override
  Future<bool> saveBodyMetrics({double? weightKg, double? heightM}) async {
    final current =
        _profile ?? const WorkoutProfile(name: 'Nome do Usuário', email: '');
    _profile = current.copyWith(weightKg: weightKg, heightM: heightM);
    _profileChanges.add(_profile);
    return true;
  }

  @override
  Future<({WorkoutPlan plan, bool confirmed})> savePlan({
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
    return (plan: plan, confirmed: true);
  }

  @override
  Future<({WorkoutGoal goal, bool confirmed})> saveGoal({
    String? id,
    required String title,
    required GoalMetric metric,
    required int target,
  }) async {
    if (id == null) {
      do {
        id = 'goal-${++_nextGoal}';
      } while (_goals.containsKey(id));
    } else if (!_goals.containsKey(id)) {
      throw StateError('Meta indisponível');
    }

    final goal = WorkoutGoal(
      id: id,
      title: title,
      metric: metric,
      target: target,
    );
    _goals[id] = goal;
    _goalChanges.add(goals);
    return (goal: goal, confirmed: true);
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
  Future<bool> saveSession(WorkoutSession session) async {
    _sessions[session.id] = session;
    _sessionChanges.add(sessions);
    return true;
  }

  @override
  Future<bool> setCompleted(String id, bool completed) async {
    final session = _sessions[id];
    if (session == null) {
      throw StateError('Registro indisponível');
    }
    _sessions[id] = session.withCompletion(completed);
    _sessionChanges.add(sessions);
    return true;
  }

  @override
  Future<bool> deletePlan(String id) async {
    _plans.remove(id);
    _planChanges.add(plans);
    return true;
  }

  @override
  Future<bool> deleteSession(String id) async {
    _sessions.remove(id);
    _sessionChanges.add(sessions);
    return true;
  }

  @override
  Future<bool> deleteGoal(String id) async {
    _goals.remove(id);
    _goalChanges.add(goals);
    return true;
  }

  @override
  void dispose() {
    unawaited(_profileChanges.close());
    unawaited(_planChanges.close());
    unawaited(_sessionChanges.close());
    unawaited(_goalChanges.close());
  }
}