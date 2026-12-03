import 'package:flutter/material.dart';

import '../bloc/goals_bloc.dart';
import '../config/app_theme.dart';
import '../model/workout_goal.dart';

String _metricLabel(GoalMetric metric) => switch (metric) {
  GoalMetric.weeklySessions => 'Treinos na semana',
  GoalMetric.weeklyMinutes => 'Minutos na semana',
  GoalMetric.streakDays => 'Dias de ofensiva',
  GoalMetric.totalSessions => 'Total de treinos',
  GoalMetric.targetWeight => 'Peso alvo (kg)',
};

String _metricUnit(GoalMetric metric) => switch (metric) {
  GoalMetric.weeklySessions => 'treinos',
  GoalMetric.weeklyMinutes => 'min',
  GoalMetric.streakDays => 'dias',
  GoalMetric.totalSessions => 'treinos',
  GoalMetric.targetWeight => 'kg',
};

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key, required this.bloc});

  final GoalsBloc bloc;

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final _titleController = TextEditingController();
  final _targetController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  void _startEdit(WorkoutGoal? goal) {
    widget.bloc.edit(goal);
    _titleController.text = goal?.title ?? '';
    _targetController.text = goal == null ? '' : '${goal.target}';
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final result = await widget.bloc.save(
      _titleController.text,
      _targetController.text,
    );
    if (!mounted || result == GoalSaveResult.busy) return;

    if (result == GoalSaveResult.saved || result == GoalSaveResult.pending) {
      _titleController.clear();
      _targetController.clear();
    }

    final message = switch (result) {
      GoalSaveResult.saved => 'Meta salva com sucesso!',
      GoalSaveResult.pending =>
        'Meta salva no dispositivo. Sincronização pendente.',
      GoalSaveResult.missingTitle => 'Informe o título da meta.',
      GoalSaveResult.titleTooLong => 'Use até 80 caracteres no título.',
      GoalSaveResult.invalidTarget => 'Informe um valor alvo entre 1 e 10000.',
      _ => 'Não foi possível salvar a meta.',
    };
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: result == GoalSaveResult.saved
            ? AppTheme.accentDark
            : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _confirmDelete(WorkoutGoal goal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir meta?'),
        content: Text('A meta “${goal.title}” será removida.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final ok = await widget.bloc.deleteGoal(goal.id);
    if (!mounted) return;
    if (ok && widget.bloc.editingId == null) {
      _titleController.clear();
      _targetController.clear();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Meta excluída.' : 'Não foi possível excluir a meta.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return StreamBuilder<void>(
      stream: widget.bloc.changes,
      builder: (context, _) {
        final items = widget.bloc.items;
        final editing = widget.bloc.editingId != null;

        return Scaffold(
          backgroundColor: AppTheme.background,
          appBar: AppBar(
            title: const Text('Minhas Metas'),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              editing ? 'EDITAR META' : 'NOVA META',
                              style: AppTheme.title,
                            ),
                            if (editing)
                              TextButton(
                                onPressed: () => _startEdit(null),
                                child: const Text('Cancelar edição'),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _titleController,
                          textCapitalization: TextCapitalization.sentences,
                          style: TextStyle(color: AppTheme.primaryAction),
                          decoration: AppTheme.formField(
                            widget.bloc.metric == GoalMetric.targetWeight
                                ? 'Ex: Chegar aos 75 kg'
                                : 'Ex: Treinar 4 vezes na semana',
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                decoration: AppTheme.innerTile,
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<GoalMetric>(
                                    value: widget.bloc.metric,
                                    isExpanded: true,
                                    dropdownColor: AppTheme.surface,
                                    icon: Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: AppTheme.primaryAction,
                                    ),
                                    items: [
                                      for (final m in GoalMetric.values)
                                        DropdownMenuItem(
                                          value: m,
                                          child: Text(
                                            _metricLabel(m),
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: AppTheme.primaryAction,
                                            ),
                                          ),
                                        ),
                                    ],
                                    onChanged: (value) {
                                      if (value != null) {
                                        widget.bloc.selectMetric(value);
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: TextField(
                                controller: _targetController,
                                keyboardType: TextInputType.number,
                                style: TextStyle(color: AppTheme.primaryAction),
                                decoration: AppTheme.formField(
                                  widget.bloc.metric == GoalMetric.targetWeight
                                      ? 'Ex: 75'
                                      : 'Alvo',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: widget.bloc.saving ? null : _save,
                            style: AppTheme.saveButton,
                            child: Text(
                              editing ? 'Atualizar Meta' : 'Adicionar Meta',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTheme.sectionSpacing),
                  if (items.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: AppTheme.cardPadding,
                      decoration: AppTheme.card,
                      child: Text(
                        'Nenhuma meta cadastrada. Crie uma acima para acompanhar seu progresso.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    )
                  else
                    for (final entry in items)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: AppTheme.cardPadding,
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: entry.completed
                                ? AppTheme.accentBorder
                                : AppTheme.borderSubtle,
                            width: entry.completed ? 1.5 : 1,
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    entry.goal.title,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.primaryAction,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Editar meta',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => _startEdit(entry.goal),
                                  icon: Icon(
                                    Icons.edit_outlined,
                                    size: 20,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Excluir meta',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => _confirmDelete(entry.goal),
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    size: 20,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    entry.progressText ??
                                        '${_metricLabel(entry.goal.metric)}: ${entry.current}/${entry.goal.target} ${_metricUnit(entry.goal.metric)}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: entry.completed
                                          ? AppTheme.accent
                                          : AppTheme.textSecondary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${(entry.ratio.clamp(0.0, 1.0) * 100).round()}%',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: entry.completed
                                        ? AppTheme.accent
                                        : AppTheme.primaryAction,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: entry.ratio,
                                minHeight: 8,
                                backgroundColor: AppTheme.surfaceMuted,
                                valueColor: AlwaysStoppedAnimation(
                                  AppTheme.accent,
                                ),
                              ),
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
