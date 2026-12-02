import 'package:flutter/material.dart';

import '../bloc/goals_bloc.dart';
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
    required this.goals,
    required this.onSignOut,
  });

  final HistoryBloc history;
  final PlanBloc plans;
  final OverviewBloc overview;
  final GoalsBloc goals;
  final Future<void> Function()? onSignOut;

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  Widget _syncNotice() {
    final states = {
      widget.overview.planSync,
      widget.overview.sessionSync,
      widget.overview.goalSync,
    };
    final String message;
    final IconData icon;
    final Color foreground;
    final Color background;
    final Color borderColor;

    if (widget.overview.writeRejected) {
      message =
          'Uma alteração pendente foi recusada. Confira os dados atualizados.';
      icon = Icons.error_outline_rounded;
      foreground = AppTheme.accent;
      background = AppTheme.accentSoft;
      borderColor = AppTheme.accentBorder;
    } else if (states.contains(WorkoutSync.failed)) {
      message = 'Não foi possível carregar todos os dados.';
      icon = Icons.cloud_off_rounded;
      foreground = AppTheme.accent;
      background = AppTheme.accentSoft;
      borderColor = AppTheme.accentBorder;
    } else if (states.contains(WorkoutSync.loading)) {
      message = 'Carregando dados de treino…';
      icon = Icons.hourglass_top_rounded;
      foreground = AppTheme.textSecondary;
      background = AppTheme.surfaceMuted;
      borderColor = AppTheme.borderSubtle;
    } else if (widget.overview.hasPendingWrites) {
      message = 'Alterações aguardando sincronização.';
      icon = Icons.sync_rounded;
      foreground = AppTheme.textSecondary;
      background = AppTheme.surfaceMuted;
      borderColor = AppTheme.borderSubtle;
    } else if (states.contains(WorkoutSync.cached)) {
      message = 'Dados do cache. Confirmação do servidor pendente.';
      icon = Icons.offline_bolt_outlined;
      foreground = AppTheme.textSecondary;
      background = AppTheme.surfaceMuted;
      borderColor = AppTheme.borderSubtle;
    } else {
      message = 'Dados confirmados pelo servidor.';
      icon = Icons.cloud_done_outlined;
      foreground = const Color(0xFF15803D);
      background = const Color(0xFFF0FDF4);
      borderColor = const Color(0xFFBBF7D0);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 16, color: foreground),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: foreground,
                    ),
                  ),
                ),
              ],
            ),
            if (states.contains(WorkoutSync.loading))
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: LinearProgressIndicator(
                  minHeight: 2,
                  color: AppTheme.textSecondary,
                  backgroundColor: AppTheme.borderSubtle,
                ),
              ),
            if (widget.overview.writeRejected)
              TextButton(
                onPressed: widget.overview.dismissWriteRejection,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text('Dispensar'),
              ),
            if (states.contains(WorkoutSync.failed))
              TextButton(
                onPressed: widget.overview.retryReads,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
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
      backgroundColor: AppTheme.background,
      body: SafeArea(
        bottom: false,
        child: Column(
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
                    plans: widget.plans,
                    goals: widget.goals,
                    onSignOut: widget.onSignOut,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: Colors.white,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppTheme.accent,
          unselectedItemColor: AppTheme.textSecondary,
          selectedLabelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Início',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_outline),
              activeIcon: Icon(Icons.add_circle_rounded),
              label: 'Inserir',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              activeIcon: Icon(Icons.receipt_long_rounded),
              label: 'Registros',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}