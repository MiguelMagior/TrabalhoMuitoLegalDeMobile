import 'dart:async';

import 'package:flutter/material.dart';

import 'bloc/auth_bloc.dart';
import 'bloc/history_bloc.dart';
import 'bloc/overview_bloc.dart';
import 'bloc/plan_bloc.dart';
import 'config/app_theme.dart';
import 'model/auth_user.dart';
import 'model/workout_profile.dart';
import 'provider/auth_data_provider.dart';
import 'provider/workout_data_provider.dart';
import 'provider/workout_examples.dart';
import 'view/login_screen.dart';
import 'view/navigation_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.initializeAuth = FirebaseAuthDataProvider.initialize,
  });

  final Future<AuthDataProvider> Function() initializeAuth;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late var _initialization = Future.sync(widget.initializeAuth);

  void _retry() {
    setState(() {
      _initialization = Future.sync(widget.initializeAuth);
    });
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<AuthDataProvider>(
    future: _initialization,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return _app(home: const _AuthStatusScreen('Inicializando o Firebase…'));
      }
      if (snapshot.hasError) {
        return _app(
          home: _AuthStatusScreen(
            'Não foi possível inicializar o Firebase. Confira a configuração do aplicativo.',
            onRetry: _retry,
          ),
        );
      }
      return _AuthGate(
        key: ObjectKey(_initialization),
        provider: snapshot.requireData,
        onRetry: _retry,
      );
    },
  );
}

MaterialApp _app({Key? key, required Widget home}) => MaterialApp(
  key: key,
  title: 'Meu App',
  debugShowCheckedModeBanner: false,
  theme: AppTheme.data,
  home: home,
);

class _AuthGate extends StatefulWidget {
  const _AuthGate({super.key, required this.provider, required this.onRetry});

  final AuthDataProvider provider;
  final VoidCallback onRetry;

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  late final _bloc = AuthBloc(widget.provider);

  @override
  void dispose() {
    unawaited(_bloc.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<AuthState>(
    stream: _bloc.changes,
    initialData: _bloc.state,
    builder: (context, snapshot) {
      final state = snapshot.requireData;
      // Cada sessão tem seu próprio Navigator, inclusive quando há treino aberto.
      return _app(
        key: ValueKey(state.sessionRevision),
        home: switch (state.session) {
          AuthSession.checking => const _AuthStatusScreen(
            'Verificando a sessão…',
          ),
          AuthSession.signedOut => LoginScreen(bloc: _bloc, auth: state),
          AuthSession.signedIn => _WorkoutArea(
            user: state.user!,
            bloc: _bloc,
            busy: state.busy,
          ),
          AuthSession.failed => _AuthStatusScreen(
            state.error!,
            onRetry: widget.onRetry,
          ),
        },
      );
    },
  );
}

class _AuthStatusScreen extends StatelessWidget {
  const _AuthStatusScreen(this.message, {this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: AppTheme.pagePadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onRetry == null) const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                child: const Text('Tentar novamente'),
              ),
          ],
        ),
      ),
    ),
  );
}

class _WorkoutArea extends StatefulWidget {
  const _WorkoutArea({
    required this.user,
    required this.bloc,
    required this.busy,
  });

  final AuthUser user;
  final AuthBloc bloc;
  final bool busy;

  @override
  State<_WorkoutArea> createState() => _WorkoutAreaState();
}

class _WorkoutAreaState extends State<_WorkoutArea> {
  late final _provider = InMemoryWorkoutDataProvider(
    profile: WorkoutProfile(
      name: widget.user.displayName ?? 'Nome do Usuário',
      email: widget.user.email ?? '',
      weightKg: exampleProfile.weightKg,
      heightM: exampleProfile.heightM,
    ),
    sessions: exampleHistory(),
  );
  late final _history = HistoryBloc(_provider);
  late final _plans = PlanBloc(_provider);
  late final _overview = OverviewBloc(_provider, examplePlan);

  @override
  void dispose() {
    _history.dispose();
    _plans.dispose();
    _overview.dispose();
    _provider.dispose();
    super.dispose();
  }

  Future<void> _signOut() async {
    if (widget.bloc.state.busy) return;
    await widget.bloc.signOut();
    if (!mounted) return;
    final error = widget.bloc.state.error;
    if (error != null && widget.bloc.state.user?.uid == widget.user.uid) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) => MainNavigationScreen(
    history: _history,
    plans: _plans,
    overview: _overview,
    onSignOut: widget.busy ? null : _signOut,
  );
}
