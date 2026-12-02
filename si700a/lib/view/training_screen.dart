import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../bloc/training_bloc.dart';

class TrainingScreen extends StatefulWidget {
  const TrainingScreen({super.key, required this.createBloc});

  final TrainingBloc Function() createBloc;

  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends State<TrainingScreen> {
  late final _bloc = widget.createBloc();

  @override
  void dispose() {
    _bloc.dispose();
    super.dispose();
  }

  String _formatDuration(int totalSeconds) {
    final hours = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _concluirTreino() async {
    final result = await _bloc.finish();
    if (!mounted || result == TrainingResult.busy) return;
    if (result == TrainingResult.failed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível registrar o treino.')),
      );
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    final confirmed = result == TrainingResult.saved;
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              confirmed ? Icons.check_circle : Icons.schedule,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                confirmed
                    ? 'TREINO REGISTRADO!'
                    : 'Treino salvo no dispositivo. Sincronização pendente.',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: confirmed
            ? AppTheme.accentDark
            : AppTheme.primaryAction,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<void>(
    stream: _bloc.changes,
    builder: (context, snapshot) => _buildTraining(),
  );

  Widget _buildTraining() {
    final startTime = _bloc.startedAt;
    final todayFormatted =
        '${startTime.day.toString().padLeft(2, '0')}/${startTime.month.toString().padLeft(2, '0')}/${startTime.year}';

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text(
          'Treino em Andamento',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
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
              // --- CARD 1: PAINEL DO CRONÓMETRO E HORÁRIOS ---
              Container(
                width: double.infinity,
                padding: AppTheme.cardPadding,
                decoration: AppTheme.card,
                child: Column(
                  children: [
                    const Text(
                      'FINALIZAR TREINO',
                      style: AppTheme.title,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Dia $todayFormatted',
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: AppTheme.innerTile,
                      child: Center(
                        child: Text(
                          _formatDuration(_bloc.elapsed.inSeconds),
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2.0,
                            color: AppTheme.primaryAction,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    ElevatedButton.icon(
                      onPressed: _bloc.toggleTimer,
                      icon: Icon(
                        _bloc.isRunning ? Icons.pause : Icons.play_arrow,
                      ),
                      label: Text(_bloc.isRunning ? 'Pausar' : 'Retomar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _bloc.isRunning
                            ? AppTheme.primaryAction
                            : AppTheme.accent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Divider(height: 1),
                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 18,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Hora de Início: ${_formatTime(startTime)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryAction,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppTheme.sectionSpacing),

              // --- CARD 2: ETAPAS DO TREINO COM CHECKBOX ---
              Container(
                width: double.infinity,
                padding: AppTheme.cardPadding,
                decoration: AppTheme.card,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ETAPAS',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                        color: AppTheme.primaryAction,
                      ),
                    ),
                    const SizedBox(height: 14),

                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _bloc.plan.steps.length,
                      itemBuilder: (context, index) {
                        final etapa = _bloc.plan.steps[index];
                        final checked = _bloc.isChecked(index);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10.0),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: checked
                                ? AppTheme.accentSoft
                                : AppTheme.surfaceMuted,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: checked
                                  ? AppTheme.accentBorder
                                  : AppTheme.borderSubtle,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: checked
                                      ? AppTheme.accent
                                      : AppTheme.primaryAction,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      etapa.name,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: checked
                                            ? AppTheme.textSecondary
                                            : AppTheme.primaryAction,
                                        decoration: checked
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                    if (etapa.detail.isNotEmpty)
                                      Text(
                                        etapa.detail,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Transform.scale(
                                scale: 1.15,
                                child: Checkbox(
                                  value: checked,
                                  activeColor: AppTheme.accent,
                                  checkColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  onChanged: (value) {
                                    if (value != null) {
                                      _bloc.setStepChecked(index, value);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // --- BOTÃO CONCLUIR ---
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _bloc.saving ? null : _concluirTreino,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    _bloc.saving ? 'AGUARDANDO CONFIRMAÇÃO…' : 'CONCLUIR',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}