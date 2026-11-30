import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../bloc/overview_bloc.dart';
import '../config/app_theme.dart';
import '../model/workout_plan.dart';
import 'training_screen.dart';
import 'workout_labels.dart';
import '../provider/workout_data_provider.dart' show WorkoutSync;

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.bloc});

  final OverviewBloc bloc;

  @override
  Widget build(BuildContext context) => StreamBuilder<void>(
    stream: bloc.changes,
    builder: (context, snapshot) => _buildOverview(context),
  );

  Widget _buildOverview(BuildContext context) {
    final summary = bloc.summary;
    final plan = bloc.selectedPlan;
    final plans = bloc.plans;
    final strength = summary.categories[WorkoutCategory.strength] ?? 0;
    final cardio = summary.categories[WorkoutCategory.cardio] ?? 0;
    final flexibility = summary.categories[WorkoutCategory.flexibility] ?? 0;
    return Scaffold(
      backgroundColor: AppTheme.background, // Mesmo fundo do ProfileScreen
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppTheme.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // --- CARD 1: TREINO DE HOJE ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(7.0),
                decoration: AppTheme.card,
                child: Column(
                  children: [
                    const Text('TREINO DE HOJE', style: AppTheme.title),
                    const SizedBox(height: 4),
                    if (plans.length > 1)
                      DropdownButton<String>(
                        value: plan?.id,
                        isExpanded: true,
                        onChanged: (id) {
                          if (id != null) bloc.selectPlan(id);
                        },
                        items: [
                          for (final available in plans)
                            DropdownMenuItem(
                              value: available.id,
                              child: Text(
                                available.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                      )
                    else
                      Text(
                        plan?.name ??
                            (bloc.planSync == WorkoutSync.confirmed
                                ? 'Nenhum plano. Cadastre um em Inserir.'
                                : 'Nenhum plano disponível nos dados locais.'),
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    const SizedBox(height: AppTheme.sectionSpacing),

                    GestureDetector(
                      onTap: plan == null
                          ? null
                          : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TrainingScreen(
                                    createBloc: () => bloc.startTraining(plan),
                                  ),
                                ),
                              );
                            },
                      child: Container(
                        width: 130,
                        height: 130,
                        decoration: BoxDecoration(
                          color: plan == null ? Colors.grey : AppTheme.positive,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 3,
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            'INICIAR',
                            style: TextStyle(
                              fontSize: 22,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTheme.sectionSpacing),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Ofensiva de ',
                          style: TextStyle(fontSize: 16),
                        ),
                        Text(
                          '${summary.streak}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(' dias', style: TextStyle(fontSize: 16)),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppTheme.sectionSpacing),

              // --- CARD 2: RESUMO SEMANAL ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(7.0),
                decoration: AppTheme.card,
                child: Column(
                  children: [
                    const Text(
                      'RESUMO SEMANAL',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Dias da semana
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (
                          var index = 0;
                          index < workoutWeekdayLabels.length;
                          index++
                        )
                          _DayCircle(
                            day: workoutWeekdayLabels[index],
                            isCompleted: summary.completedDays.contains(
                              index == 0 ? DateTime.sunday : index,
                            ),
                            isCurrent:
                                summary.today ==
                                (index == 0 ? DateTime.sunday : index),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.sectionSpacing),

                    const Divider(height: 1, color: Color(0xFFEEEEEE)),
                    const SizedBox(height: 16),

                    // Estatísticas idênticas às do ProfileScreen
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _HomeStatItem(
                          title: 'QUANTIDADE',
                          value: '${summary.weekTotal} treinos',
                        ),
                        _HomeStatItem(
                          title: 'TEMPO',
                          value:
                              '${summary.weekDuration.inHours}h ${summary.weekDuration.inMinutes % 60}min',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppTheme.sectionSpacing),

              // --- CARD 3: GRÁFICO DE CATEGORIAS ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(7.0),
                decoration: AppTheme.card,
                child: SizedBox(
                  height: 180,
                  width: double.infinity,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 130,
                        height: 130,
                        child: CustomPaint(
                          painter: DonutChartPainter(
                            flexibilidade: flexibility,
                            cardio: cardio,
                            forca: strength,
                          ),
                        ),
                      ),

                      Positioned(
                        left: 8,
                        child: Text(
                          'Força ($strength)',
                          style: TextStyle(
                            color: Colors.deepOrange,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      Positioned(
                        right: 8,
                        child: Text(
                          'Flexibilidade ($flexibility)',
                          style: TextStyle(
                            color: Colors.deepPurple,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      Positioned(
                        bottom: 0,
                        child: Text(
                          'Cardio ($cardio)',
                          style: TextStyle(
                            color: Colors.blue,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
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

// Sub-widget de estatística no estilo da ProfileScreen
class _HomeStatItem extends StatelessWidget {
  final String title;
  final String value;

  const _HomeStatItem({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _DayCircle extends StatelessWidget {
  final String day;
  final bool isCompleted;
  final bool isCurrent;

  const _DayCircle({
    required this.day,
    required this.isCompleted,
    required this.isCurrent,
  });

  @override
  Widget build(BuildContext context) {
    Color fillColor;
    Border? border;

    if (isCompleted) {
      fillColor = AppTheme.positive;
      border = null;
    } else if (isCurrent) {
      fillColor = Colors.transparent;
      border = Border.all(color: Colors.grey.shade600, width: 2.5);
    } else {
      fillColor = Colors.grey.shade400;
      border = null;
    }

    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: fillColor,
            shape: BoxShape.circle,
            border: border,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          day,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

class DonutChartPainter extends CustomPainter {
  final int flexibilidade;
  final int cardio;
  final int forca;

  DonutChartPainter({
    required this.flexibilidade,
    required this.cardio,
    required this.forca,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 10;
    const strokeWidth = 18.0;

    final total = flexibilidade + cardio + forca;

    if (total == 0) return;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    final rect = Rect.fromCircle(center: center, radius: radius);

    double startAngle = -math.pi / 2;

    if (flexibilidade > 0) {
      final flexSweep = (flexibilidade / total) * 2 * math.pi;
      paint.color = Colors.deepPurple;
      canvas.drawArc(rect, startAngle, flexSweep, false, paint);
      startAngle += flexSweep;
    }

    if (cardio > 0) {
      final cardioSweep = (cardio / total) * 2 * math.pi;
      paint.color = Colors.blue;
      canvas.drawArc(rect, startAngle, cardioSweep, false, paint);
      startAngle += cardioSweep;
    }

    if (forca > 0) {
      final forcaSweep = (forca / total) * 2 * math.pi;
      paint.color = Colors.deepOrange;
      canvas.drawArc(rect, startAngle, forcaSweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant DonutChartPainter oldDelegate) {
    return oldDelegate.flexibilidade != flexibilidade ||
        oldDelegate.cardio != cardio ||
        oldDelegate.forca != forca;
  }
}
