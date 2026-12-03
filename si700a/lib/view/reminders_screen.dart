import 'package:flutter/material.dart';

import '../bloc/overview_bloc.dart';
import '../bloc/plan_bloc.dart';
import '../config/app_theme.dart';
import 'workout_labels.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({
    super.key,
    required this.plansBloc,
    required this.overviewBloc,
  });

  final PlanBloc plansBloc;
  final OverviewBloc overviewBloc;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return StreamBuilder<void>(
      stream: plansBloc.changes,
      builder: (context, _) {
        final plans = plansBloc.editablePlans;
        final activeToday = overviewBloc.todayReminders;

        return Scaffold(
          backgroundColor: AppTheme.background,
          appBar: AppBar(
            title: const Text('Lembretes de Treino'),
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: AppTheme.pagePadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: AppTheme.cardPadding,
                    decoration: AppTheme.card,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: AppTheme.accentSoft,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.accentBorder),
                          ),
                          child: Icon(
                            Icons.notifications_active_outlined,
                            color: AppTheme.accent,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('HOJE', style: AppTheme.sectionLabel),
                              const SizedBox(height: 3),
                              Text(
                                activeToday.isEmpty
                                    ? 'Nenhum lembrete ativo para hoje.'
                                    : '${activeToday.length} treino(s) com lembrete hoje: ${activeToday.map((p) => p.name).join(', ')}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primaryAction,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTheme.sectionSpacing),
                  if (plans.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: AppTheme.cardPadding,
                      decoration: AppTheme.card,
                      child: Text(
                        'Cadastre um plano na aba Inserir para configurar dias e lembretes.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    )
                  else
                    for (final plan in plans)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: AppTheme.cardPadding,
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: plan.alarmEnabled
                                ? AppTheme.accentBorder
                                : AppTheme.borderSubtle,
                          ),
                          boxShadow: AppTheme.isDark
                              ? const []
                              : const [
                                  BoxShadow(
                                    color: Color(0x0809090B),
                                    blurRadius: 12,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    plan.name,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.primaryAction,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    plan.weekdays.isEmpty
                                        ? 'Sem dias agendados'
                                        : plan.weekdays
                                              .map(
                                                (d) => workoutWeekdayLabels[
                                                  d == DateTime.sunday ? 0 : d
                                                ],
                                              )
                                              .join(' • '),
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: plan.alarmEnabled,
                              onChanged: plansBloc.saving
                                  ? null
                                  : (value) async {
                                      final res = await plansBloc
                                          .togglePlanAlarm(plan, value);
                                      if (!context.mounted) return;
                                      if (res == PlanSaveResult.failed) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Não foi possível atualizar o lembrete.',
                                            ),
                                          ),
                                        );
                                      }
                                    },
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
