import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/auth_user.dart';
import '../model/workout_plan.dart';
import '../model/workout_profile.dart';
import '../model/workout_session.dart';
import 'workout_data_provider.dart';

class FirestoreWorkoutDataProvider implements WorkoutDataProvider {
  FirestoreWorkoutDataProvider(AuthUser user, {FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _uid = user.uid,
      profile = WorkoutProfile(
        name: user.displayName ?? 'Nome do Usuário',
        email: user.email ?? '',
      ) {
    _plans.start();
    _sessions.start();
  }

  final FirebaseFirestore _firestore;
  final String _uid;
  late final _user = _firestore.collection('users').doc(_uid);
  late final _planDocs = _user.collection('workoutPlans');
  late final _sessionDocs = _user.collection('workoutSessions');
  late final _plans = _WorkoutFeed(
    _planDocs.orderBy('name'),
    (doc) => WorkoutPlan.fromMap(doc.id, doc.data()),
  );
  late final _sessions = _WorkoutFeed(
    _sessionDocs.orderBy('startedAt', descending: true),
    (doc) => FirestoreWorkoutCodec.readSession(doc.id, doc.data()),
  );
  final _writes = <Future<void>>{};
  bool _closing = false;
  @override
  bool writeRejected = false;

  @override
  void dismissWriteRejection() {
    writeRejected = false;
    _plans.publish();
  }

  bool _disposed = false;

  @override
  final WorkoutProfile profile;
  @override
  List<WorkoutPlan> get plans => _plans.values;
  @override
  List<WorkoutSession> get sessions => _sessions.values;
  @override
  Stream<List<WorkoutPlan>> get planChanges => _plans.changes;
  @override
  Stream<List<WorkoutSession>> get sessionChanges => _sessions.changes;
  @override
  WorkoutSync get planSync => _plans.sync;

  @override
  bool get hasPendingWrites =>
      _writes.isNotEmpty ||
      planSync == WorkoutSync.pending ||
      sessionSync == WorkoutSync.pending;
  @override
  WorkoutSync get sessionSync => _sessions.sync;

  @override
  Future<void> retryReads() async {
    if (_disposed) return;
    await Future.wait([_plans.retry(), _sessions.retry()]);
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
    _plans.dispose();
    _sessions.dispose();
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
