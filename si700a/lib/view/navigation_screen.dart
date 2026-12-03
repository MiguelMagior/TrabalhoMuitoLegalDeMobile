import 'package:flutter/material.dart';

import '../bloc/goals_bloc.dart';
import '../bloc/history_bloc.dart';
import '../bloc/overview_bloc.dart';
import '../bloc/plan_bloc.dart';
import '../config/app_theme.dart';
import '../provider/workout_data_provider.dart' show WorkoutSync;
import 'home_screen.dart';
import 'insert_screen.dart';
import 'profile_screen.dart';
import 'record_screen.dart';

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
      foreground = AppTheme.positiveDark;
      background = AppTheme.positiveSoft;
      borderColor = AppTheme.positiveBorder;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: foreground,
                    ),
                  ),
                ),
                if (widget.overview.writeRejected) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: widget.overview.dismissWriteRejection,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Dispensar', style: TextStyle(fontSize: 12)),
                  ),
                ],
                if (states.contains(WorkoutSync.failed)) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: widget.overview.retryReads,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Tentar novamente',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ],
            ),
            if (states.contains(WorkoutSync.loading))
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: ClipRRect(
                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                  child: LinearProgressIndicator(
                    minHeight: 2,
                    color: AppTheme.accent,
                    backgroundColor: AppTheme.borderSubtle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _navIcon(IconData icon, {required bool active}) {
    if (!active) return Icon(icon);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.accentSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Icon(icon, color: AppTheme.accent),
    );
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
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
        decoration: BoxDecoration(
          color: AppTheme.surface,
          border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
          boxShadow: AppTheme.isDark
              ? const []
              : const [
                  BoxShadow(
                    color: Color(0x0809090B),
                    blurRadius: 12,
                    offset: Offset(0, -2),
                  ),
                ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: AppTheme.surface,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppTheme.accent,
          unselectedItemColor: AppTheme.textSecondary,
          selectedLabelStyle: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
          items: [
            BottomNavigationBarItem(
              icon: _navIcon(Icons.home_outlined, active: false),
              activeIcon: _navIcon(Icons.home_rounded, active: true),
              label: 'Início',
            ),
            BottomNavigationBarItem(
              icon: _navIcon(Icons.add_circle_outline, active: false),
              activeIcon: _navIcon(Icons.add_circle_rounded, active: true),
              label: 'Inserir',
            ),
            BottomNavigationBarItem(
              icon: _navIcon(Icons.receipt_long_outlined, active: false),
              activeIcon: _navIcon(Icons.receipt_long_rounded, active: true),
              label: 'Registros',
            ),
            BottomNavigationBarItem(
              icon: _navIcon(Icons.person_outline, active: false),
              activeIcon: _navIcon(Icons.person_rounded, active: true),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}
