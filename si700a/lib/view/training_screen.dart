import 'package:flutter/material.dart';

import '../bloc/training_bloc.dart';
import '../config/app_theme.dart';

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
              confirmed ? Icons.check_circle_rounded : Icons.schedule_rounded,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                confirmed
                    ? 'TREINO REGISTRADO!'
                    : 'Treino salvo no dispositivo. Sincronização pendente.',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: confirmed
            ? AppTheme.accentDark
            : (AppTheme.isDark
                  ? AppTheme.surfaceMuted
                  : AppTheme.primaryAction),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return StreamBuilder<void>(
      stream: _bloc.changes,
      builder: (context, snapshot) => _buildTraining(),
    );
  }

  Widget _buildTraining() {
    final startTime = _bloc.startedAt;
    final todayFormatted =
        '${startTime.day.toString().padLeft(2, '0')}/${startTime.month.toString().padLeft(2, '0')}/${startTime.year}';
    final totalSteps = _bloc.plan.steps.length;
    var completedSteps = 0;
    for (var i = 0; i < totalSteps; i++) {
      if (_bloc.isChecked(i)) completedSteps++;
    }
    final stepProgress = totalSteps == 0 ? 0.0 : completedSteps / totalSteps;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(
          _bloc.plan.name.isEmpty ? 'Treino em Andamento' : _bloc.plan.name,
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
              // --- CARD 1: PAINEL DO CRONÔMETRO E HORÁRIOS ---
              Container(
                width: double.infinity,
                padding: AppTheme.cardPadding,
                decoration: AppTheme.card,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Dia $todayFormatted',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _bloc.isRunning
                                ? AppTheme.accentSoft
                                : AppTheme.surfaceMuted,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _bloc.isRunning
                                  ? AppTheme.accentBorder
                                  : AppTheme.borderSubtle,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: _bloc.isRunning
                                      ? AppTheme.accent
                                      : AppTheme.textSecondary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _bloc.isRunning ? 'EM ANDAMENTO' : 'PAUSADO',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                  color: _bloc.isRunning
                                      ? AppTheme.accent
                                      : AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: AppTheme.innerTile,
                      child: Center(
                        child: Text(
                          _formatDuration(_bloc.elapsed.inSeconds),
                          style: TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2.0,
                            color: AppTheme.primaryAction,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: _bloc.toggleTimer,
                        icon: Icon(
                          _bloc.isRunning
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                        label: Text(
                          _bloc.isRunning
                              ? 'Pausar Cronômetro'
                              : 'Retomar Cronômetro',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _bloc.isRunning
                              ? (AppTheme.isDark
                                    ? AppTheme.surfaceMuted
                                    : AppTheme.primaryAction)
                              : AppTheme.accent,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          side: _bloc.isRunning && AppTheme.isDark
                              ? BorderSide(color: AppTheme.borderSubtle)
                              : null,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Divider(height: 1),
                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 17,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Hora de Início: ${_formatTime(startTime)}',
                          style: TextStyle(
                            fontSize: 13.5,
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('ETAPAS', style: AppTheme.title),
                        Text(
                          '$completedSteps/$totalSteps concluídas',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: completedSteps == totalSteps && totalSteps > 0
                                ? AppTheme.accent
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: stepProgress,
                        minHeight: 6,
                        backgroundColor: AppTheme.surfaceMuted,
                        valueColor: AlwaysStoppedAnimation(
                          AppTheme.accent,
                        ),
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

                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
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
                                width: 28,
                                height: 28,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: checked
                                      ? AppTheme.accent
                                      : (AppTheme.isDark
                                            ? AppTheme.surface
                                            : AppTheme.primaryAction),
                                  shape: BoxShape.circle,
                                  border: !checked && AppTheme.isDark
                                      ? Border.all(color: AppTheme.borderSubtle)
                                      : null,
                                ),
                                child: Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: !checked && AppTheme.isDark
                                        ? AppTheme.primaryAction
                                        : Colors.white,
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
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Transform.scale(
                                scale: 1.12,
                                child: Checkbox(
                                  value: checked,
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

              const SizedBox(height: 18),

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
                      fontSize: 16,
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
