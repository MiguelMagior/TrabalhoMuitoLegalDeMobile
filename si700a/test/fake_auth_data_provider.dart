import 'dart:async';

import 'package:si700a/model/auth_user.dart';
import 'package:si700a/provider/auth_data_provider.dart';

class FakeAuthDataProvider implements AuthDataProvider {
  FakeAuthDataProvider({this.currentUser, this.emitInitial = true});

  final bool emitInitial;
  late final StreamController<AuthUser?> _changes =
      StreamController<AuthUser?>.broadcast(
        onListen: () {
          if (emitInitial) _changes.add(currentUser);
        },
        onCancel: () => cancellations++,
      );

  @override
  AuthUser? currentUser;
  AuthFailure? failure;
  Completer<void>? pending;
  int cancellations = 0;
  final calls = <(String, String?)>[];

  @override
  Stream<AuthUser?> get changes => _changes.stream;

  void emit(AuthUser? user) {
    currentUser = user;
    _changes.add(user);
  }

  void failSession() => _changes.addError(const AuthFailure('Erro de sessão.'));

  Future<void> close() => _changes.close();

  @override
  Future<void> signIn({required String email, required String password}) async {
    await _record('login', email);
    emit(AuthUser(uid: email, email: email));
  }

  @override
  Future<void> register({
    required String email,
    required String password,
  }) async {
    await _record('cadastro', email);
    emit(AuthUser(uid: email, email: email));
  }

  @override
  Future<void> resetPassword(String email) => _record('reset', email);

  @override
  Future<void> signOut() async {
    await _record('logout', null);
    emit(null);
  }

  Future<void> _record(String operation, String? email) async {
    calls.add((operation, email));
    await pending?.future;
    final currentFailure = failure;
    if (currentFailure != null) throw currentFailure;
  }
}
