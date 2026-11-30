import 'package:flutter/material.dart';

import '../bloc/history_bloc.dart';
import '../bloc/overview_bloc.dart';
import '../bloc/plan_bloc.dart';
import '../config/app_theme.dart';
import '../provider/workout_data_provider.dart' show WorkoutSync;
import 'home_screen.dart';
import 'insert_screen.dart';
import 'record_screen.dart';
import 'profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({
    super.key,
    required this.history,
    required this.plans,
    required this.overview,
    required this.onSignOut,
  });

  final HistoryBloc history;
  final PlanBloc plans;
  final OverviewBloc overview;
  final Future<void> Function()? onSignOut;

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  Widget _syncNotice() {
    final states = {widget.overview.planSync, widget.overview.sessionSync};
    final String message;
    if (widget.overview.writeRejected) {
      message =
          'Uma alteração pendente foi recusada. Confira os dados atualizados.';
    } else if (states.contains(WorkoutSync.failed)) {
      message = 'Não foi possível carregar todos os dados.';
    } else if (widget.overview.hasPendingWrites) {
      message = 'Alterações aguardando sincronização.';
    } else if (states.contains(WorkoutSync.loading)) {
      message = 'Carregando dados de treino…';
    } else if (states.contains(WorkoutSync.cached)) {
      message = 'Dados do cache. Confirmação do servidor pendente.';
    } else {
      message = 'Dados confirmados pelo servidor.';
    }

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          children: [
            Text(message, textAlign: TextAlign.center),
            if (states.contains(WorkoutSync.loading))
              const LinearProgressIndicator(),
            if (widget.overview.writeRejected)
              TextButton(
                onPressed: widget.overview.dismissWriteRejection,
                child: const Text('Dispensar'),
              ),
            if (states.contains(WorkoutSync.failed))
              TextButton(
                onPressed: widget.overview.retryReads,
                child: const Text('Tentar novamente'),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          StreamBuilder<void>(
            stream: widget.overview.changes,
            builder: (context, _) => _syncNotice(),
          ),
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: [
                HomeScreen(bloc: widget.overview),
                InsertScreen(bloc: widget.plans),
                RecordScreen(bloc: widget.history),
                ProfileScreen(
                  bloc: widget.overview,
                  onSignOut: widget.onSignOut,
                ),
              ],
            ),
          ),
        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.accent,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Início',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            activeIcon: Icon(Icons.add_circle),
            label: 'Inserir',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'Registros',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
