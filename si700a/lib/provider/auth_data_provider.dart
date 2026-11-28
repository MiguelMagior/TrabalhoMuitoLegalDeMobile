import 'dart:async';

enum AccessStatus { signedOut, preview }

abstract interface class AuthDataProvider {
  AccessStatus get status;
  Stream<AccessStatus> get changes;
  Future<void> signIn({required String email, required String password});
  Future<void> signOut();
}

class PreviewAuthDataProvider implements AuthDataProvider {
  final _changes = StreamController<AccessStatus>.broadcast();

  @override
  AccessStatus status = AccessStatus.signedOut;

  @override
  Stream<AccessStatus> get changes => _changes.stream;

  @override
  Future<void> signIn({required String email, required String password}) async {
    // This opens a demonstration session without checking or storing credentials.
    status = AccessStatus.preview;
    _changes.add(status);
  }

  @override
  Future<void> signOut() async {
    status = AccessStatus.signedOut;
    _changes.add(status);
  }

  void dispose() => unawaited(_changes.close());
}
