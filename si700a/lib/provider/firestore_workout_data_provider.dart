import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/auth_user.dart';
import '../model/workout_goal.dart';
import '../model/workout_plan.dart';
import '../model/workout_profile.dart';
import '../model/workout_session.dart';
import 'workout_data_provider.dart';

class FirestoreWorkoutDataProvider implements WorkoutDataProvider {
  FirestoreWorkoutDataProvider(AuthUser user, {FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _uid = user.uid,
      _profile = _buildProfile(user) {
    _startProfileFeed();
    _plans.start();
    _sessions.start();
    _goals.start();
  }

  final FirebaseFirestore _firestore;
  final String _uid;
  WorkoutProfile _profile;
  String? _storedName;
  final _profileChanges = StreamController<WorkoutProfile?>.broadcast();
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profileSub;

  late final _user = _firestore.collection('users').doc(_uid);
  late final _planDocs = _user.collection('workoutPlans');
  late final _sessionDocs = _user.collection('workoutSessions');
  late final _goalDocs = _user.collection('goals');
  late final _plans = _WorkoutFeed(
    _planDocs.orderBy('name'),
    (doc) => WorkoutPlan.fromMap(doc.id, doc.data()),
  );
  late final _sessions = _WorkoutFeed(
    _sessionDocs.orderBy('startedAt', descending: true),
    (doc) => FirestoreWorkoutCodec.readSession(doc.id, doc.data()),
  );
  late final _goals = _WorkoutFeed(
    _goalDocs.orderBy('title'),
    (doc) => WorkoutGoal.fromMap(doc.id, doc.data()),
  );
  final _writes = <Future<void>>{};
  bool _closing = false;
  @override
  bool writeRejected = false;

  @override
  void dismissWriteRejection() {
    writeRejected = false;
    _plans.publish();
    _goals.publish();
  }

  bool _disposed = false;

  static WorkoutProfile _buildProfile(
    AuthUser user, {
    String? storedName,
    double? weightKg,
    double? heightM,
  }) {
    final displayName = user.displayName?.trim();
    final email = user.email?.trim() ?? '';
    final fallbackName = email.contains('@')
        ? email.split('@').first
        : 'Nome do Usuário';
    final resolvedName = (storedName != null && storedName.isNotEmpty)
        ? storedName
        : (displayName != null && displayName.isNotEmpty)
        ? displayName
        : fallbackName;
    return WorkoutProfile(
      name: resolvedName,
      email: email,
      weightKg: weightKg,
      heightM: heightM,
    );
  }

  void _startProfileFeed() {
    _profileSub = _user.snapshots(includeMetadataChanges: true).listen(
      (snapshot) {
        final data = snapshot.data();
        if (data == null) return;
        final rawName = data['name'];
        final rawWeight = data['weightKg'];
        final rawHeight = data['heightM'];
        final snapshotName = rawName is String && rawName.trim().isNotEmpty
            ? rawName.trim()
            : null;
        if (snapshotName != null) _storedName = snapshotName;
        final nextName = _storedName ?? _profile.name;
        final weightKg = rawWeight is num ? rawWeight.toDouble() : null;
        final heightM = rawHeight is num ? rawHeight.toDouble() : null;
        if (nextName == _profile.name &&
            weightKg == _profile.weightKg &&
            heightM == _profile.heightM) {
          return;
        }
        _profile = WorkoutProfile(
          name: nextName,
          email: _profile.email,
          weightKg: weightKg ?? _profile.weightKg,
          heightM: heightM ?? _profile.heightM,
        );
        if (!_profileChanges.isClosed) _profileChanges.add(_profile);
      },
      onError: (_) {},
    );
  }

  void updateUser(AuthUser user) {
    final next = _buildProfile(
      user,
      storedName: _storedName,
      weightKg: _profile.weightKg,
      heightM: _profile.heightM,
    );
    if (next.name == _profile.name && next.email == _profile.email) return;
    _profile = next;
    if (!_profileChanges.isClosed) _profileChanges.add(_profile);
    _plans.publish();
  }

  @override
  WorkoutProfile get profile => _profile;
  @override
  Stream<WorkoutProfile?> get profileChanges => _profileChanges.stream;
  @override
  List<WorkoutPlan> get plans => _plans.values;
  @override
  List<WorkoutSession> get sessions => _sessions.values;
  @override
  List<WorkoutGoal> get goals => _goals.values;
  @override
  Stream<List<WorkoutPlan>> get planChanges => _plans.changes;
  @override
  Stream<List<WorkoutSession>> get sessionChanges => _sessions.changes;
  @override
  Stream<List<WorkoutGoal>> get goalChanges => _goals.changes;
  @override
  WorkoutSync get planSync => _plans.sync;
  @override
  WorkoutSync get sessionSync => _sessions.sync;
  @override
  WorkoutSync get goalSync => _goals.sync;

  @override
  bool get hasPendingWrites =>
      _writes.isNotEmpty ||
      planSync == WorkoutSync.pending ||
      sessionSync == WorkoutSync.pending ||
      goalSync == WorkoutSync.pending;

  @override
  Future<void> retryReads() async {
    if (_disposed) return;
    await Future.wait([_plans.retry(), _sessions.retry(), _goals.retry()]);
  }

  @override
  Future<bool> saveProfileName(String name) async {
    _checkWrites();
    final normalized = name.trim();
    if (normalized.isEmpty) return false;

    _storedName = normalized;
    _profile = _profile.copyWith(name: normalized);
    if (!_profileChanges.isClosed) _profileChanges.add(_profile);

    final payload = <String, Object?>{
      'name': normalized,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    final write = _user.set(payload, SetOptions(merge: true));
    _writes.add(write);
    _plans.publish();
    try {
      await write;
      return true;
    } finally {
      _writes.remove(write);
      _plans.publish();
    }
  }

  @override
  Future<bool> saveBodyMetrics({double? weightKg, double? heightM}) async {
    _checkWrites();
    final normalizedWeight = weightKg == null
        ? null
        : (weightKg.clamp(20.0, 350.0) * 10).round() / 10;
    final normalizedHeight = heightM == null
        ? null
        : (heightM.clamp(0.8, 2.5) * 100).round() / 100;
    if (normalizedWeight == null && normalizedHeight == null) return false;

    _profile = _profile.copyWith(
      weightKg: normalizedWeight,
      heightM: normalizedHeight,
    );
    if (!_profileChanges.isClosed) _profileChanges.add(_profile);

    final payload = <String, Object?>{
      if (normalizedWeight != null) 'weightKg': normalizedWeight,
      if (normalizedHeight != null) 'heightM': normalizedHeight,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    final write = _user.set(payload, SetOptions(merge: true));
    _writes.add(write);
    _plans.publish();
    try {
      await write;
      return true;
    } finally {
      _writes.remove(write);
      _plans.publish();
    }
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
    _checkWrites();
    final doc = id == null ? _planDocs.doc() : _planDocs.doc(id);
    final plan = WorkoutPlan(
      id: doc.id,
      name: name,
      category: category,
      weekdays: weekdays,
      steps: steps,
      alarmEnabled: alarmEnabled,
    );
    final data = {
      ...plan.toMap(),
      'alarmEnabled': alarmEnabled,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    final planValue = jsonEncode(plan.toMap());
    final confirmed = await _write(
      _plans,
      () => id == null
          ? doc.set({...data, 'createdAt': FieldValue.serverTimestamp()})
          : doc.update(data),
      (plans) => plans.any(
        (entry) => entry.id == doc.id && jsonEncode(entry.toMap()) == planValue,
      ),
    );
    return (plan: plan, confirmed: confirmed);
  }

  @override
  Future<({WorkoutGoal goal, bool confirmed})> saveGoal({
    String? id,
    required String title,
    required GoalMetric metric,
    required int target,
  }) async {
    _checkWrites();
    final doc = id == null ? _goalDocs.doc() : _goalDocs.doc(id);
    final goal = WorkoutGoal(
      id: doc.id,
      title: title,
      metric: metric,
      target: target,
    );
    final data = {
      ...goal.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    final goalValue = jsonEncode(goal.toMap());
    final confirmed = await _write(
      _goals,
      () => id == null
          ? doc.set({...data, 'createdAt': FieldValue.serverTimestamp()})
          : doc.update(data),
      (goals) => goals.any(
        (entry) => entry.id == doc.id && jsonEncode(entry.toMap()) == goalValue,
      ),
    );
    return (goal: goal, confirmed: confirmed);
  }

  @override
  String newSessionId() => _sessionDocs.doc().id;

  @override
  Future<bool> saveSession(WorkoutSession session) => _write(
    _sessions,
    () => _sessionDocs.doc(session.id).set({
      ...FirestoreWorkoutCodec.writeSession(session),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }),
    (sessions) => sessions.any((entry) => entry.id == session.id),
  );

  @override
  Future<bool> setCompleted(String id, bool completed) => _write(
    _sessions,
    () => _sessionDocs.doc(id).update({
      'completed': completed,
      'updatedAt': FieldValue.serverTimestamp(),
    }),
    (sessions) =>
        sessions.any((entry) => entry.id == id && entry.completed == completed),
  );

  @override
  Future<bool> deletePlan(String id) => _write(
    _plans,
    () => _planDocs.doc(id).delete(),
    (plans) => plans.every((entry) => entry.id != id),
  );

  @override
  Future<bool> deleteSession(String id) => _write(
    _sessions,
    () => _sessionDocs.doc(id).delete(),
    (sessions) => sessions.every((entry) => entry.id != id),
  );

  @override
  Future<bool> deleteGoal(String id) => _write(
    _goals,
    () => _goalDocs.doc(id).delete(),
    (goals) => goals.every((entry) => entry.id != id),
  );

  // The SDK owns the write queue. A matching native snapshot can release the UI
  // while the original Future still tracks acknowledgement and rejection.
  Future<bool> _write<T>(
    _WorkoutFeed<T> feed,
    Future<void> Function() operation,
    bool Function(List<T>) applied,
  ) async {
    _checkWrites();
    final local = Completer<bool>();
    final revision = feed.revision;
    var locallyVisible = false;
    final subscription = feed.changes.listen(
      (values) {
        if (!local.isCompleted &&
            feed.revision != revision &&
            feed.sync != WorkoutSync.failed &&
            applied(values)) {
          locallyVisible = true;
          local.complete(false);
        }
      },
      onDone: () {
        if (!local.isCompleted) {
          local.completeError(StateError('Sessão indisponível.'));
        }
      },
    );
    try {
      final write = operation();
      _writes.add(write);
      _plans.publish();
      if (!identical(feed, _plans)) feed.publish();
      final server = write
          .then<bool>(
            (_) => true,
            onError: (Object error, StackTrace stack) {
              if (locallyVisible) writeRejected = true;
              Error.throwWithStackTrace(error, stack);
            },
          )
          .whenComplete(() {
            _writes.remove(write);
            _plans.publish();
            if (!identical(feed, _plans)) feed.publish();
          });
      return await Future.any([server, local.future]);
    } finally {
      await subscription.cancel();
    }
  }

  void _checkWrites() {
    if (_closing || _disposed) throw StateError('Sessão indisponível.');
  }

  @override
  Future<void> prepareLogout() async {
    _checkWrites();
    _closing = true;
    await _flushWrites().timeout(const Duration(seconds: 4));
  }

  Future<void> _flushWrites() async {
    // Individual write failures are reported by the initiating BLoC.
    await Future.wait([
      for (final write in _writes)
        write.then<void>((_) {}, onError: (Object _) {}),
    ]);
    if (!_disposed && _closing) await _firestore.waitForPendingWrites();
  }

  @override
  void resumeWrites() => _closing = false;

  @override
  void dispose() {
    _disposed = true;
    unawaited(_profileSub?.cancel());
    unawaited(_profileChanges.close());
    _plans.dispose();
    _sessions.dispose();
    _goals.dispose();
  }
}

abstract final class FirestoreWorkoutCodec {
  static Map<String, Object?> writeSession(WorkoutSession session) => {
    ...session.toMap(),
    'startedAt': Timestamp.fromDate(session.startedAt),
    'endedAt': Timestamp.fromDate(session.endedAt),
  };

  static WorkoutSession readSession(String id, Map<String, dynamic> data) =>
      WorkoutSession.fromMap(id, {
        ...data,
        'startedAt': (data['startedAt'] as Timestamp).toDate(),
        'endedAt': (data['endedAt'] as Timestamp).toDate(),
      });
}

class _WorkoutFeed<T> {
  _WorkoutFeed(this.query, this.decode);

  final Query<Map<String, dynamic>> query;
  final T Function(QueryDocumentSnapshot<Map<String, dynamic>>) decode;
  final _changes = StreamController<List<T>>.broadcast();
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  WorkoutSync sync = WorkoutSync.loading;
  int revision = 0;
  List<T> _values = List<T>.empty();
  List<T> get values => _values;
  Stream<List<T>> get changes => _changes.stream;

  void start() {
    _subscription = query.snapshots(includeMetadataChanges: true).listen((
      snapshot,
    ) {
      try {
        _values = List.unmodifiable(snapshot.docs.map(decode));
        sync = snapshot.metadata.hasPendingWrites
            ? WorkoutSync.pending
            : snapshot.metadata.isFromCache
            ? WorkoutSync.cached
            : WorkoutSync.confirmed;
        revision++;
        _changes.add(values);
      } on Object catch (error) {
        _fail(error);
      }
    }, onError: _fail);
  }

  void publish() {
    if (!_changes.isClosed) _changes.add(values);
  }

  void _fail(Object error) {
    if (error is FirebaseException &&
        (error.code == 'permission-denied' ||
            error.code == 'unauthenticated')) {
      _values = List<T>.empty();
    }
    sync = WorkoutSync.failed;
    if (!_changes.isClosed) _changes.add(values);
  }

  Future<void> retry() async {
    if (_changes.isClosed || sync != WorkoutSync.failed) return;
    sync = WorkoutSync.loading;
    _changes.add(values);
    await _subscription?.cancel();
    if (!_changes.isClosed) start();
  }

  void dispose() {
    unawaited(_subscription?.cancel());
    unawaited(_changes.close());
  }
}
