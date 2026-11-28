import '../provider/auth_data_provider.dart';

class AuthBloc {
  AuthBloc(this._provider);

  final AuthDataProvider _provider;

  bool get canOpenPrivateArea => _provider.status == AccessStatus.preview;
  Stream<bool> get accessChanges =>
      _provider.changes.map((status) => status == AccessStatus.preview);

  Future<void> signIn(String email, String password) =>
      _provider.signIn(email: email.trim(), password: password);

  Future<void> signOut() => _provider.signOut();
}
