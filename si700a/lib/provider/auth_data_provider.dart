import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';
import '../model/auth_user.dart';

abstract interface class AuthDataProvider {
  AuthUser? get currentUser;
  Stream<AuthUser?> get changes;
  Future<void> signIn({required String email, required String password});
  Future<void> register({required String email, required String password});
  Future<void> resetPassword(String email);
  Future<void> signOut();
}

class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;
}

class FirebaseAuthDataProvider implements AuthDataProvider {
  FirebaseAuthDataProvider._(this._auth);

  final FirebaseAuth _auth;

  static Future<AuthDataProvider> initialize() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return FirebaseAuthDataProvider._(FirebaseAuth.instance);
  }

  static AuthUser? _toAuthUser(User? user) => user == null
      ? null
      : AuthUser(
          uid: user.uid,
          email: user.email,
          displayName: user.displayName,
        );

  @override
  AuthUser? get currentUser => _toAuthUser(_auth.currentUser);

  @override
  Stream<AuthUser?> get changes =>
      _auth.authStateChanges().map(_toAuthUser).handleError((Object error) {
        throw _translate(error);
      });

  @override
  Future<void> signIn({required String email, required String password}) =>
      _run(
        () =>
            _auth.signInWithEmailAndPassword(email: email, password: password),
      );

  @override
  Future<void> register({required String email, required String password}) =>
      _run(
        () => _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        ),
      );

  @override
  Future<void> resetPassword(String email) => _run(() async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (error) {
      if (error.code != 'user-not-found') rethrow;
    }
  });

  @override
  Future<void> signOut() => _run(_auth.signOut);

  Future<void> _run(Future<void> Function() operation) async {
    try {
      await operation();
    } catch (error) {
      throw _translate(error);
    }
  }

  static AuthFailure _translate(Object error) {
    final code = error is FirebaseAuthException ? error.code : null;
    return AuthFailure(switch (code) {
      'invalid-email' => 'Informe um e-mail válido.',
      'invalid-credential' ||
      'INVALID_LOGIN_CREDENTIALS' ||
      'wrong-password' ||
      'user-not-found' ||
      'user-disabled' => 'E-mail ou senha inválidos.',
      'weak-password' || 'password-does-not-meet-requirements' =>
        'A senha não atende à política de segurança. Escolha outra senha.',
      'email-already-in-use' => 'Não foi possível cadastrar com esse e-mail.',
      'network-request-failed' => 'Confira sua conexão e tente novamente.',
      'too-many-requests' || 'quota-exceeded' =>
        'Muitas solicitações. Aguarde antes de tentar novamente.',
      'operation-not-allowed' => 'O acesso por e-mail está indisponível.',
      'cancelled' ||
      'canceled' => 'A operação foi interrompida. Tente novamente.',
      _ => 'Não foi possível concluir a operação. Tente novamente.',
    });
  }
}
