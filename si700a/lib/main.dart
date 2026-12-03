import 'dart:async';

import 'package:flutter/material.dart';

import 'bloc/auth_bloc.dart';
import 'bloc/goals_bloc.dart';
import 'bloc/history_bloc.dart';
import 'bloc/overview_bloc.dart';
import 'bloc/plan_bloc.dart';
import 'config/app_theme.dart';
import 'model/auth_user.dart';
import 'provider/auth_data_provider.dart';
import 'provider/firestore_workout_data_provider.dart';
import 'provider/workout_data_provider.dart';
import 'view/login_screen.dart';
import 'view/navigation_screen.dart';

void main() => runApp(const MyApp());

WorkoutDataProvider _createWorkoutProvider(AuthUser user) =>
    FirestoreWorkoutDataProvider(user);

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.initializeAuth = FirebaseAuthDataProvider.initialize,
    this.createWorkoutProvider = _createWorkoutProvider,
  });

  final Future<AuthDataProvider> Function() initializeAuth;
  final WorkoutDataProvider Function(AuthUser) createWorkoutProvider;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  late var _initialization = Future.sync(widget.initializeAuth);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    if (AppTheme.mode.value == ThemeMode.system && mounted) {
      setState(() {});
    }
  }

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
        createWorkoutProvider: widget.createWorkoutProvider,
        onRetry: _retry,
      );
    },
  );
}

Widget _app({Key? key, required Widget home}) => ValueListenableBuilder<ThemeMode>(
  key: key,
  valueListenable: AppTheme.mode,
  builder: (context, mode, _) => MaterialApp(
    title: 'Meu App',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.lightData,
    darkTheme: AppTheme.darkData,
    themeMode: mode,
    home: home,
  ),
);

class _AuthGate extends StatefulWidget {
  const _AuthGate({
    super.key,
    required this.provider,
    required this.onRetry,
    required this.createWorkoutProvider,
  });

  final AuthDataProvider provider;
  final WorkoutDataProvider Function(AuthUser) createWorkoutProvider;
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
            createProvider: widget.createWorkoutProvider,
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
  Widget build(BuildContext context) {
    Theme.of(context);
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Center(
        child: Padding(
          padding: AppTheme.pagePadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onRetry == null) const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.primaryAction),
              ),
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
}

class _WorkoutArea extends StatefulWidget {
  const _WorkoutArea({
    required this.user,
    required this.bloc,
    required this.busy,
    required this.createProvider,
  });

  final AuthUser user;
  final AuthBloc bloc;
  final bool busy;
  final WorkoutDataProvider Function(AuthUser) createProvider;

  @override
  State<_WorkoutArea> createState() => _WorkoutAreaState();
}

class _WorkoutAreaState extends State<_WorkoutArea> {
  late final _provider = widget.createProvider(widget.user);
  bool _waitingToSignOut = false;
  late final _history = HistoryBloc(_provider);
  late final _plans = PlanBloc(_provider);
  late final _overview = OverviewBloc(_provider, null);
  late final _goals = GoalsBloc(_provider, _overview);

  @override
  void didUpdateWidget(covariant _WorkoutArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.user.uid != oldWidget.user.uid ||
        widget.user.displayName != oldWidget.user.displayName ||
        widget.user.email != oldWidget.user.email) {
      final provider = _provider;
      if (provider is FirestoreWorkoutDataProvider) {
        provider.updateUser(widget.user);
      }
    }
  }

  @override
  void dispose() {
    _goals.dispose();
    _history.dispose();
    _plans.dispose();
    _overview.dispose();
    _provider.dispose();
    super.dispose();
  }

  Future<void> _signOut() async {
    if (_waitingToSignOut || widget.bloc.state.busy) return;
    setState(() => _waitingToSignOut = true);
    var leaving = false;
    try {
      await _overview.prepareLogout();
      if (!mounted || widget.bloc.state.user?.uid != widget.user.uid) return;
      await widget.bloc.signOut();
      leaving = widget.bloc.state.error == null;
      if (!mounted || widget.bloc.state.user?.uid != widget.user.uid) return;
      final error = widget.bloc.state.error;
      if (error != null) _showLogoutError(error);
    } on Exception {
      if (mounted) {
        _showLogoutError(
          'A conta continua conectada e as alterações foram mantidas. Aguarde a sincronização e tente sair novamente.',
        );
      }
    } finally {
      if (mounted && !leaving) {
        _overview.resumeWrites();
        setState(() => _waitingToSignOut = false);
      }
    }
  }

  void _showLogoutError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => MainNavigationScreen(
    history: _history,
    plans: _plans,
    overview: _overview,
    goals: _goals,
    onSignOut: widget.busy || _waitingToSignOut ? null : _signOut,
  );
}
