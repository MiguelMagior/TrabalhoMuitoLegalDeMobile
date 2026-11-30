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
        backgroundColor: confirmed ? AppTheme.positive : AppTheme.primaryAction,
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
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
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
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Dia $todayFormatted',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Tempo decorrido (Cronómetro)
                    Text(
                      _formatDuration(_bloc.elapsed.inSeconds),
                      style: const TextStyle(
                        fontSize: 38,
                        letterSpacing: 2.0,
                        color: AppTheme.primaryAction,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Botão Pausar / Retomar
                    ElevatedButton.icon(
                      onPressed: _bloc.toggleTimer,
                      icon: Icon(
                        _bloc.isRunning ? Icons.pause : Icons.play_arrow,
                      ),
                      label: Text(_bloc.isRunning ? 'Pausar' : 'Retomar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _bloc.isRunning
                            ? Colors.deepOrange
                            : AppTheme.positive,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Divider(height: 1),
                    const SizedBox(height: 12),

                    // Horário de Início
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 18,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Hora de Início: ${_formatTime(startTime)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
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
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _bloc.plan.steps.length,
                      itemBuilder: (context, index) {
                        final etapa = _bloc.plan.steps[index];
                        final checked = _bloc.isChecked(index);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12.0),
                          padding: const EdgeInsets.all(12.0),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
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
                                        fontWeight: FontWeight.bold,
                                        decoration: checked
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                    Text(
                                      etapa.detail,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Checkbox
                              Transform.scale(
                                scale: 1.2,
                                child: Checkbox(
                                  value: checked,
                                  activeColor: AppTheme.primaryAction,
                                  checkColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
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

              const SizedBox(height: 24),

              // --- BOTÃO CONCLUIR ---
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _bloc.saving ? null : _concluirTreino,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.positive,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 2,
                  ),
                  child: Text(
                    _bloc.saving ? 'AGUARDANDO CONFIRMAÇÃO…' : 'CONCLUIR',
                    style: const TextStyle(fontSize: 18, letterSpacing: 1.0),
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
