import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:si700a/bloc/auth_bloc.dart';
import 'package:si700a/model/auth_user.dart';
import 'package:si700a/provider/auth_data_provider.dart';

import 'fake_auth_data_provider.dart';

void main() {
  late FakeAuthDataProvider provider;
  late AuthBloc bloc;

  setUp(() {
    provider = FakeAuthDataProvider(emitInitial: false);
    bloc = AuthBloc(provider);
  });

  tearDown(() async {
    await bloc.dispose();
    await provider.close();
  });

  Future<void> emit(AuthUser? user) async {
    provider.emit(user);
    await pumpEventQueue();
  }

  test('requires valid login fields and trims the email', () async {
    await emit(null);
    await bloc.signIn('errado', 'senha');
    expect(bloc.state.error, 'Informe um e-mail válido.');
    await bloc.signIn('nome@example.com', '');
    expect(bloc.state.error, 'Informe a senha.');
    expect(provider.calls, isEmpty);

    await bloc.signIn(' nome@example.com ', 'senha');
    await pumpEventQueue();
    expect(provider.calls, [('login', 'nome@example.com')]);
    expect(bloc.state.user?.uid, 'nome@example.com');
  });

  test('validates registration fields and forwards policy failures', () async {
    await emit(null);
    await bloc.register('', '123456', '123456');
    expect(bloc.state.error, 'Informe um e-mail válido.');
    await bloc.register('nome@example.com', '', '');
    expect(bloc.state.error, 'Informe a senha.');
    await bloc.register('nome@example.com', '123456', '');
    expect(bloc.state.error, 'As senhas precisam ser iguais.');
    await bloc.register('nome@example.com', '12345', '12345');
    expect(bloc.state.error, 'Use uma senha com pelo menos 6 caracteres.');
    expect(provider.calls, isEmpty);

    provider.failure = const AuthFailure('Senha fora da política.');
    await bloc.register('nome@example.com', '123456', '123456');
    expect(bloc.state.error, 'Senha fora da política.');
    expect(bloc.state.session, AuthSession.signedOut);

    provider.failure = null;
    await bloc.register('nome@example.com', '123456', '123456');
    await pumpEventQueue();
    expect(bloc.state.session, AuthSession.signedIn);
  });

  test('blocks duplicate requests and reports operation failures', () async {
    await emit(null);
    provider.pending = Completer<void>();
    provider.failure = const AuthFailure('Confira sua conexão.');
    final request = bloc.signIn('nome@example.com', 'senha');
    expect(bloc.state.busy, isTrue);
    await bloc.signIn('nome@example.com', 'senha');
    await bloc.resetPassword('nome@example.com');
    expect(provider.calls, hasLength(1));
    provider.pending!.complete();
    await request;
    expect(bloc.state.busy, isFalse);
    expect(bloc.state.error, 'Confira sua conexão.');
    expect(bloc.state.session, AuthSession.signedOut);
  });

  test('reports reset with a neutral acknowledgement', () async {
    await emit(null);
    await bloc.resetPassword('invalido');
    expect(provider.calls, isEmpty);
    await bloc.resetPassword('nome@example.com');
    expect(provider.calls, [('reset', 'nome@example.com')]);
    expect(bloc.state.notice, AuthBloc.resetNotice);
    expect(bloc.state.session, AuthSession.signedOut);
  });

  test(
    'waits for session, handles restoration, logout and stream failure',
    () async {
      expect(bloc.state.session, AuthSession.checking);
      await bloc.signIn('nome@example.com', 'senha');
      expect(provider.calls, isEmpty);
      await emit(const AuthUser(uid: 'restored'));
      expect(bloc.state.user?.uid, 'restored');
      expect(bloc.state.session, AuthSession.signedIn);
      provider.failure = const AuthFailure('Falha ao sair.');
      await bloc.signOut();
      expect(bloc.state.session, AuthSession.signedIn);
      expect(bloc.state.error, 'Falha ao sair.');
      provider.failure = null;
      await bloc.signOut();
      await pumpEventQueue();
      expect(bloc.state.session, AuthSession.signedOut);
      expect(bloc.state.user, isNull);
      provider.failSession();
      await pumpEventQueue();
      expect(bloc.state.session, AuthSession.failed);
    },
  );

  test(
    'cancels subscription and ignores operations finishing after disposal',
    () async {
      await emit(null);
      provider.pending = Completer<void>();
      final request = bloc.signIn('nome@example.com', 'senha');
      await bloc.dispose();
      expect(provider.cancellations, 1);
      expect(bloc.changes, emitsDone);
      provider.pending!.complete();
      await request;
      expect(bloc.state.user, isNull);
    },
  );
}
