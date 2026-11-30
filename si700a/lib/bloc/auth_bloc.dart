import 'dart:async';

import '../model/auth_user.dart';
import '../provider/auth_data_provider.dart';

enum AuthSession { checking, signedOut, signedIn, failed }

class AuthState {
  const AuthState({
    required this.session,
    this.user,
    this.sessionRevision = 0,
    this.busy = false,
    this.error,
    this.notice,
  });

  final AuthSession session;
  final AuthUser? user;
  final int sessionRevision;
  final bool busy;
  final String? error;
  final String? notice;
}

class AuthBloc {
  AuthBloc(this._provider) {
    _subscription = _provider.changes.listen(
      (user) => _updateSession(
        user == null ? AuthSession.signedOut : AuthSession.signedIn,
        user: user,
      ),
      onError: (Object _) => _sessionFailed(),
      onDone: _sessionFailed,
    );
  }

  final AuthDataProvider _provider;
  final _changes = StreamController<AuthState>.broadcast();
  late final StreamSubscription<AuthUser?> _subscription;
  AuthState _state = const AuthState(session: AuthSession.checking);
  int _sessionRevision = 0;
  bool _disposed = false;

  AuthState get state => _state;
  Stream<AuthState> get changes => _changes.stream;

  static final _emailFormat = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static const resetNotice =
      'Se houver uma conta para esse e-mail, você receberá instruções para redefinir a senha.';

  String? _validateEmail(String email) =>
      _emailFormat.hasMatch(email) ? null : 'Informe um e-mail válido.';

  Future<void> signIn(String email, String password) {
    email = email.trim();
    return _run(
      AuthSession.signedOut,
      () => _provider.signIn(email: email, password: password),
      validation:
          _validateEmail(email) ??
          (password.isEmpty ? 'Informe a senha.' : null),
    );
  }

  Future<void> register(String email, String password, String confirmation) {
    email = email.trim();
    return _run(
      AuthSession.signedOut,
      () => _provider.register(email: email, password: password),
      validation:
          _validateEmail(email) ??
          switch (password) {
            '' => 'Informe a senha.',
            _ when confirmation != password => 'As senhas precisam ser iguais.',
            _ when password.length < 6 =>
              'Use uma senha com pelo menos 6 caracteres.',
            _ => null,
          },
    );
  }

  Future<void> resetPassword(String email) {
    email = email.trim();
    return _run(
      AuthSession.signedOut,
      () => _provider.resetPassword(email),
      validation: _validateEmail(email),
      notice: resetNotice,
    );
  }

  Future<void> signOut() => _run(AuthSession.signedIn, _provider.signOut);

  void clearFeedback() {
    if (!_disposed && !_state.busy) _updateOperation();
  }

  void _sessionFailed() => _updateSession(
    AuthSession.failed,
    error: 'Não foi possível verificar a sessão.',
  );

  void _updateSession(AuthSession session, {AuthUser? user, String? error}) {
    if (_disposed) return;
    if (_state.user?.uid != user?.uid || _state.session != session) {
      _sessionRevision++;
    }
    _publish(
      AuthState(
        session: session,
        user: user,
        busy: _state.busy,
        error: error,
        sessionRevision: _sessionRevision,
      ),
    );
  }

  Future<void> _run(
    AuthSession session,
    Future<void> Function() operation, {
    String? validation,
    String? notice,
  }) async {
    if (_disposed || _state.busy || _state.session != session) return;
    if (validation != null) {
      _updateOperation(error: validation);
      return;
    }

    final revision = _sessionRevision;
    _updateOperation(busy: true);
    String? error;
    try {
      await operation();
    } on AuthFailure catch (failure) {
      error = failure.message;
    } catch (_) {
      error = 'Não foi possível concluir a operação. Tente novamente.';
    }
    if (_disposed) return;
    final sameSession = _sessionRevision == revision;
    _updateOperation(
      error: sameSession ? error : _state.error,
      notice: sameSession && error == null ? notice : null,
    );
  }

  void _updateOperation({bool busy = false, String? error, String? notice}) =>
      _publish(
        AuthState(
          session: _state.session,
          user: _state.user,
          busy: busy,
          sessionRevision: _sessionRevision,
          error: error,
          notice: notice,
        ),
      );

  void _publish(AuthState state) {
    _state = state;
    _changes.add(state);
  }

  Future<void> dispose() async {
    _disposed = true;
    await _subscription.cancel();
    await _changes.close();
  }
}
