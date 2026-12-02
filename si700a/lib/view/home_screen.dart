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
    final totalCategories = strength + cardio + flexibility;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppTheme.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // --- CARD 1: TREINO DE HOJE ---
              Container(
                width: double.infinity,
                padding: AppTheme.cardPadding,
                decoration: AppTheme.card,
                child: Column(
                  children: [
                    const Text('TREINO DE HOJE', style: AppTheme.title),
                    const SizedBox(height: 10),
                    if (plans.length > 1)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: AppTheme.innerTile,
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: plan?.id,
                            isExpanded: true,
                            icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppTheme.primaryAction,
                            ),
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
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.primaryAction,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      )
                    else
                      Text(
                        plan?.name ??
                            (bloc.planSync == WorkoutSync.confirmed
                                ? 'Nenhum plano. Cadastre um em Inserir.'
                                : 'Nenhum plano disponível nos dados locais.'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: plan == null
                              ? FontWeight.normal
                              : FontWeight.w600,
                          color: plan == null
                              ? AppTheme.textSecondary
                              : AppTheme.primaryAction,
                        ),
                      ),
                    const SizedBox(height: 22),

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
                        width: 136,
                        height: 136,
                        decoration: BoxDecoration(
                          gradient: plan == null
                              ? null
                              : const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppTheme.accent,
                                    AppTheme.accentDark,
                                  ],
                                ),
                          color: plan == null ? const Color(0xFFD4D4D8) : null,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: plan == null
                                ? AppTheme.borderSubtle
                                : AppTheme.accentBorder,
                            width: 5,
                          ),
                          boxShadow: plan == null
                              ? null
                              : [
                                  BoxShadow(
                                    color: AppTheme.accent.withValues(
                                      alpha: 0.28,
                                    ),
                                    blurRadius: 18,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                        ),
                        child: const Center(
                          child: Text(
                            'INICIAR',
                            style: TextStyle(
                              fontSize: 21,
                              letterSpacing: 1.0,
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.accentSoft,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.accentBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.local_fire_department_rounded,
                            size: 18,
                            color: AppTheme.accent,
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Ofensiva de ',
                            style: TextStyle(
                              fontSize: 15,
                              color: AppTheme.primaryAction,
                            ),
                          ),
                          Text(
                            '${summary.streak}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.accent,
                            ),
                          ),
                          const Text(
                            ' dias',
                            style: TextStyle(
                              fontSize: 15,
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

              // --- CARD 2: RESUMO SEMANAL ---
              Container(
                width: double.infinity,
                padding: AppTheme.cardPadding,
                decoration: AppTheme.card,
                child: Column(
                  children: [
                    const Text(
                      'RESUMO SEMANAL',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                        color: AppTheme.primaryAction,
                      ),
                    ),
                    const SizedBox(height: 16),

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
                    const SizedBox(height: 18),

                    Row(
                      children: [
                        Expanded(
                          child: _HomeStatItem(
                            title: 'QUANTIDADE',
                            value: '${summary.weekTotal} treinos',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _HomeStatItem(
                            title: 'TEMPO',
                            value:
                                '${summary.weekDuration.inHours}h ${summary.weekDuration.inMinutes % 60}min',
                          ),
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
                padding: AppTheme.cardPadding,
                decoration: AppTheme.card,
                child: Column(
                  children: [
                    const Text(
                      'CATEGORIAS NA SEMANA',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                        color: AppTheme.primaryAction,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 136,
                      width: 136,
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
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$totalCategories',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.primaryAction,
                                ),
                              ),
                              const Text(
                                'total',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        _CategoryBadge(
                          label: 'Força ($strength)',
                          color: DonutChartPainter.forcaColor,
                        ),
                        _CategoryBadge(
                          label: 'Cardio ($cardio)',
                          color: DonutChartPainter.cardioColor,
                        ),
                        _CategoryBadge(
                          label: 'Flexibilidade ($flexibility)',
                          color: DonutChartPainter.flexibilidadeColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeStatItem extends StatelessWidget {
  final String title;
  final String value;

  const _HomeStatItem({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: AppTheme.innerTile,
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryAction,
            ),
          ),
        ],
      ),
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
      fillColor = AppTheme.accent;
      border = null;
    } else if (isCurrent) {
      fillColor = AppTheme.accentSoft;
      border = Border.all(color: AppTheme.accent, width: 2);
    } else {
      fillColor = AppTheme.borderSubtle;
      border = null;
    }

    return Column(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: fillColor,
            shape: BoxShape.circle,
            border: border,
          ),
          child: isCompleted
              ? const Icon(Icons.check_rounded, size: 17, color: Colors.white)
              : null,
        ),
        const SizedBox(height: 6),
        Text(
          day,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isCurrent || isCompleted
                ? FontWeight.w700
                : FontWeight.w500,
            color: isCurrent
                ? AppTheme.accent
                : isCompleted
                ? AppTheme.primaryAction
                : AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}

class DonutChartPainter extends CustomPainter {
  static const forcaColor = Color(0xFFEA580C);
  static const cardioColor = Color(0xFF2563EB);
  static const flexibilidadeColor = Color(0xFF7C3AED);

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
    const strokeWidth = 16.0;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final total = flexibilidade + cardio + forca;

    if (total == 0) {
      final emptyPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = AppTheme.borderSubtle;
      canvas.drawArc(rect, 0, 2 * math.pi, false, emptyPaint);
      return;
    }

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    double startAngle = -math.pi / 2;

    if (flexibilidade > 0) {
      final flexSweep = (flexibilidade / total) * 2 * math.pi;
      paint.color = flexibilidadeColor;
      canvas.drawArc(rect, startAngle, flexSweep, false, paint);
      startAngle += flexSweep;
    }

    if (cardio > 0) {
      final cardioSweep = (cardio / total) * 2 * math.pi;
      paint.color = cardioColor;
      canvas.drawArc(rect, startAngle, cardioSweep, false, paint);
      startAngle += cardioSweep;
    }

    if (forca > 0) {
      final forcaSweep = (forca / total) * 2 * math.pi;
      paint.color = forcaColor;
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