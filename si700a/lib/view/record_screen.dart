import 'package:flutter/material.dart';

import '../bloc/history_bloc.dart';
import '../config/app_theme.dart';
import '../model/workout_session.dart';
import '../provider/workout_data_provider.dart' show WorkoutSync;
import 'workout_labels.dart';

class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key, required this.bloc});

  final HistoryBloc bloc;

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> {
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: widget.bloc.date ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (mounted && picked != null) widget.bloc.filter(picked);
  }

  void _showStatusMessage(String title, bool isCompleted) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isCompleted
              ? 'Treino "$title" marcado como concluído!'
              : 'Treino "$title" desmarcado.',
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: isCompleted
            ? AppTheme.accentDark
            : (AppTheme.isDark
                  ? AppTheme.surfaceMuted
                  : AppTheme.primaryAction),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showUpdateError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Não foi possível atualizar o registro.')),
    );
  }

  Future<void> _confirmDelete(WorkoutSession item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir registro?'),
        content: Text(
          'O treino “${item.title}” será removido do histórico e dos indicadores.',
        ),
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
    if (!mounted || confirmed != true || widget.bloc.writing(item.id)) return;
    try {
      await widget.bloc.deleteSession(item.id);
    } on Exception {
      if (mounted) _showDeleteError();
    } on StateError {
      if (mounted) _showDeleteError();
    }
  }

  void _showDeleteError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Não foi possível excluir o registro.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return StreamBuilder<List<WorkoutSession>>(
      stream: widget.bloc.changes,
      initialData: widget.bloc.records,
      builder: (context, snapshot) => _buildHistory(snapshot.requireData),
    );
  }

  Widget _buildHistory(List<WorkoutSession> filteredHistory) {
    final selectedDate = widget.bloc.date;
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Padding(
          padding: AppTheme.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- CARD DE CABEÇALHO ---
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
                        Row(
                          children: [
                            Text('HISTÓRICO', style: AppTheme.title),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceMuted,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppTheme.borderSubtle,
                                ),
                              ),
                              child: Text(
                                '${filteredHistory.length}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          decoration: AppTheme.innerTile,
                          child: IconButton(
                            onPressed: () => _selectDate(context),
                            icon: Icon(
                              Icons.calendar_month_rounded,
                              size: 22,
                              color: AppTheme.primaryAction,
                            ),
                            tooltip: 'Filtrar por data',
                          ),
                        ),
                      ],
                    ),
                    if (selectedDate != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.accentSoft,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.accentBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Filtro: ${selectedDate.day.toString().padLeft(2, '0')}/${selectedDate.month.toString().padLeft(2, '0')}/${selectedDate.year}',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.accent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => widget.bloc.filter(null),
                              child: Icon(
                                Icons.close_rounded,
                                size: 17,
                                color: AppTheme.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: AppTheme.sectionSpacing),

              // --- LISTA ROLÁVEL COM CHECKBOX ---
              Expanded(
                child: filteredHistory.isEmpty
                    ? Center(
                        child: Container(
                          width: double.infinity,
                          padding: AppTheme.cardPadding,
                          decoration: AppTheme.card,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppTheme.surfaceMuted,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.receipt_long_outlined,
                                  size: 28,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                widget.bloc.sync == WorkoutSync.confirmed
                                    ? (selectedDate == null
                                          ? 'Nenhum treino registrado.'
                                          : 'Nenhum registro nesta data.')
                                    : 'Nenhum registro disponível nos dados locais.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemCount: filteredHistory.length,
                        itemBuilder: (context, index) {
                          final item = filteredHistory[index];
                          final date = item.startedAt.toLocal();
                          final formattedDate =
                              '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12.0),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 14.0,
                            ),
                            decoration: AppTheme.card,
                            child: Row(
                              children: [
                                if (!item.isRest) ...[
                                  Container(
                                    padding: const EdgeInsets.all(9),
                                    decoration: BoxDecoration(
                                      color: AppTheme.isDark
                                          ? const Color(0xFFE2E8F0)
                                          : (item.completed
                                                ? AppTheme.accentSoft
                                                : AppTheme.surfaceMuted),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppTheme.isDark
                                            ? AppTheme.borderSubtle
                                            : (item.completed
                                                  ? AppTheme.accentBorder
                                                  : AppTheme.borderSubtle),
                                      ),
                                    ),
                                    child: Image.asset(
                                      'assets/workouts/${item.category.name}.png',
                                      width: 30,
                                      height: 30,
                                      semanticLabel: workoutCategoryLabel(
                                        item.category,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            'Dia $formattedDate',
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppTheme.textSecondary,
                                            ),
                                          ),
                                          if (!item.isRest) ...[
                                            const SizedBox(width: 6),
                                            Text(
                                              '• ${workoutCategoryLabel(item.category)}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: AppTheme.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.surfaceMuted,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: AppTheme.borderSubtle,
                                          ),
                                        ),
                                        child: Text(
                                          item.title,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: item.completed
                                                ? AppTheme.primaryAction
                                                : AppTheme.textSecondary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Transform.scale(
                                  scale: 1.12,
                                  child: Checkbox(
                                    value: item.completed,
                                    onChanged: widget.bloc.writing(item.id)
                                        ? null
                                        : (value) async {
                                            if (value == null ||
                                                widget.bloc.writing(item.id)) {
                                              return;
                                            }
                                            try {
                                              final confirmed = await widget
                                                  .bloc
                                                  .setCompleted(item.id, value);
                                              if (mounted && confirmed) {
                                                _showStatusMessage(
                                                  item.title,
                                                  value,
                                                );
                                              }
                                            } on Exception catch (_) {
                                              if (mounted) _showUpdateError();
                                            } on StateError catch (_) {
                                              if (mounted) _showUpdateError();
                                            }
                                          },
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Excluir registro',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: widget.bloc.writing(item.id)
                                      ? null
                                      : () => _confirmDelete(item),
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
