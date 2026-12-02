import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../bloc/history_bloc.dart';
import '../model/workout_session.dart';
import 'workout_labels.dart';
import '../provider/workout_data_provider.dart' show WorkoutSync;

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
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppTheme.accent),
          ),
          child: child!,
        );
      },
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
            : AppTheme.primaryAction,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
                        const Text('HISTÓRICO', style: AppTheme.title),
                        Container(
                          decoration: AppTheme.innerTile,
                          child: IconButton(
                            onPressed: () => _selectDate(context),
                            icon: const Icon(
                              Icons.calendar_month_rounded,
                              size: 24,
                              color: AppTheme.primaryAction,
                            ),
                            tooltip: 'Filtrar por data',
                          ),
                        ),
                      ],
                    ),
                    if (selectedDate != null) ...[
                      const SizedBox(height: 10),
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
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.accent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => widget.bloc.filter(null),
                              child: const Icon(
                                Icons.close,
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

              const SizedBox(height: 14),

              // --- LISTA ROLÁVEL COM CHECKBOX ---
              Expanded(
                child: filteredHistory.isEmpty
                    ? Center(
                        child: Text(
                          widget.bloc.sync == WorkoutSync.confirmed
                              ? (selectedDate == null
                                    ? 'Nenhum treino registrado.'
                                    : 'Nenhum registro nesta data.')
                              : 'Nenhum registro disponível nos dados locais.',
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppTheme.textSecondary,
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
                                    padding: const EdgeInsets.all(8),
                                    decoration: AppTheme.innerTile,
                                    child: Image.asset(
                                      'assets/workouts/${item.category.name}.png',
                                      width: 32,
                                      height: 32,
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
                                      Text(
                                        'Dia $formattedDate',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: AppTheme.primaryAction,
                                        ),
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
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: AppTheme.primaryAction,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),

                                Transform.scale(
                                  scale: 1.15,
                                  child: Checkbox(
                                    value: item.completed,
                                    activeColor: AppTheme.accent,
                                    checkColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(5),
                                    ),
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
                                  onPressed: widget.bloc.writing(item.id)
                                      ? null
                                      : () => _confirmDelete(item),
                                  icon: const Icon(
                                    Icons.delete_outline,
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