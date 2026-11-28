import 'package:flutter/material.dart';

import 'bloc/auth_bloc.dart';
import 'bloc/history_bloc.dart';
import 'bloc/overview_bloc.dart';
import 'bloc/plan_bloc.dart';
import 'config/app_theme.dart';
import 'provider/auth_data_provider.dart';
import 'provider/workout_data_provider.dart';
import 'provider/workout_examples.dart';
import 'view/login_screen.dart';
import 'view/navigation_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _authProvider = PreviewAuthDataProvider();
  late final _authBloc = AuthBloc(_authProvider);
  late final _accessChanges = _authBloc.accessChanges;

  @override
  void dispose() {
    _authProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Meu App',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.data,
    home: StreamBuilder<bool>(
      stream: _accessChanges,
      initialData: _authBloc.canOpenPrivateArea,
      builder: (context, snapshot) {
        return snapshot.requireData
            ? _WorkoutArea(onSignOut: _authBloc.signOut)
            : LoginScreen(bloc: _authBloc);
      },
    ),
  );
}

class _WorkoutArea extends StatefulWidget {
  const _WorkoutArea({required this.onSignOut});

  final Future<void> Function() onSignOut;

  @override
  State<_WorkoutArea> createState() => _WorkoutAreaState();
}

class _WorkoutAreaState extends State<_WorkoutArea> {
  late final _provider = InMemoryWorkoutDataProvider(
    profile: exampleProfile,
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

  @override
  Widget build(BuildContext context) => MainNavigationScreen(
    history: _history,
    plans: _plans,
    overview: _overview,
    onSignOut: widget.onSignOut,
  );
}
