import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../bloc/overview_bloc.dart';
import '../config/app_theme.dart';
import '../model/workout_plan.dart';
import '../provider/workout_data_provider.dart' show WorkoutSync;
import 'training_screen.dart';
import 'workout_labels.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.bloc});

  final OverviewBloc bloc;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return StreamBuilder<void>(
      stream: bloc.changes,
      builder: (context, snapshot) => _buildOverview(context),
    );
  }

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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('TREINO DE HOJE', style: AppTheme.title),
                        if (plan != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceMuted,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppTheme.borderSubtle),
                            ),
                            child: Text(
                              '${workoutCategoryLabel(plan.category)} • ${plan.steps.length} etapas',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (plans.length > 1)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: AppTheme.innerTile,
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: plan?.id,
                            isExpanded: true,
                            dropdownColor: AppTheme.surface,
                            icon: Icon(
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
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.primaryAction,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      )
                    else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: AppTheme.innerTile,
                        child: Text(
                          plan?.name ??
                              (bloc.planSync == WorkoutSync.confirmed
                                  ? 'Nenhum plano. Cadastre um em Inserir.'
                                  : 'Nenhum plano disponível nos dados locais.'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: plan == null
                                ? FontWeight.w500
                                : FontWeight.w700,
                            color: plan == null
                                ? AppTheme.textSecondary
                                : AppTheme.primaryAction,
                          ),
                        ),
                      ),
                    const SizedBox(height: 22),

                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: plan == null
                            ? AppTheme.surfaceMuted
                            : AppTheme.accentSoft,
                        border: Border.all(
                          color: plan == null
                              ? AppTheme.borderSubtle
                              : AppTheme.accentBorder,
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: plan == null
                              ? null
                              : () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => TrainingScreen(
                                        createBloc: () =>
                                            bloc.startTraining(plan),
                                      ),
                                    ),
                                  );
                                },
                          child: Ink(
                            width: 132,
                            height: 132,
                            decoration: BoxDecoration(
                              gradient: plan == null
                                  ? null
                                  : LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppTheme.accent,
                                        AppTheme.accentDark,
                                      ],
                                    ),
                              color: plan == null
                                  ? (AppTheme.isDark
                                        ? const Color(0xFF262F40)
                                        : const Color(0xFFD4D4D8))
                                  : null,
                              shape: BoxShape.circle,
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
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.play_arrow_rounded,
                                  size: 32,
                                  color: plan == null && AppTheme.isDark
                                      ? AppTheme.textSecondary
                                      : Colors.white,
                                ),
                                Text(
                                  'INICIAR',
                                  style: TextStyle(
                                    fontSize: 18,
                                    letterSpacing: 1.0,
                                    color: plan == null && AppTheme.isDark
                                        ? AppTheme.textSecondary
                                        : Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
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
                          Icon(
                            Icons.local_fire_department_rounded,
                            size: 18,
                            color: AppTheme.accent,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Ofensiva de ',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.primaryAction,
                            ),
                          ),
                          Text(
                            '${summary.streak}',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.accent,
                            ),
                          ),
                          Text(
                            ' dias',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('RESUMO SEMANAL', style: AppTheme.title),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.accentSoft,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppTheme.accentBorder),
                          ),
                          child: Text(
                            '${summary.completedDays.length}/7 dias',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                            icon: Icons.fitness_center_rounded,
                            title: 'QUANTIDADE',
                            value: '${summary.weekTotal} treinos',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _HomeStatItem(
                            icon: Icons.timer_outlined,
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
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'CATEGORIAS NA SEMANA',
                        style: AppTheme.title,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 142,
                      width: 142,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 134,
                            height: 134,
                            child: CustomPaint(
                              painter: DonutChartPainter(
                                flexibilidade: flexibility,
                                cardio: cardio,
                                forca: strength,
                                isDark: AppTheme.isDark,
                                emptyColor: AppTheme.borderSubtle,
                              ),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$totalCategories',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.primaryAction,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              Text(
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
                          color: DonutChartPainter.forcaColor(AppTheme.isDark),
                        ),
                        _CategoryBadge(
                          label: 'Cardio ($cardio)',
                          color: DonutChartPainter.cardioColor(AppTheme.isDark),
                        ),
                        _CategoryBadge(
                          label: 'Flexibilidade ($flexibility)',
                          color: DonutChartPainter.flexibilidadeColor(
                            AppTheme.isDark,
                          ),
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
        color: color.withValues(alpha: AppTheme.isDark ? 0.16 : 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: AppTheme.isDark ? 0.35 : 0.25),
        ),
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
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeStatItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _HomeStatItem({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: AppTheme.innerTile,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: AppTheme.accent),
              const SizedBox(width: 5),
              Text(title, style: AppTheme.sectionLabel),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryAction,
              fontFeatures: const [FontFeature.tabularFigures()],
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
      fillColor = AppTheme.surfaceMuted;
      border = Border.all(color: AppTheme.borderSubtle);
    }

    return Column(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: fillColor,
            shape: BoxShape.circle,
            border: border,
          ),
          child: isCompleted
              ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
              : null,
        ),
        const SizedBox(height: 6),
        Text(
          day,
          style: TextStyle(
            fontSize: 12.5,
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
  static Color forcaColor(bool isDark) =>
      isDark ? const Color(0xFFFB923C) : const Color(0xFFEA580C);
  static Color cardioColor(bool isDark) =>
      isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);
  static Color flexibilidadeColor(bool isDark) =>
      isDark ? const Color(0xFFA78BFA) : const Color(0xFF7C3AED);

  final int flexibilidade;
  final int cardio;
  final int forca;
  final bool isDark;
  final Color emptyColor;

  DonutChartPainter({
    required this.flexibilidade,
    required this.cardio,
    required this.forca,
    required this.isDark,
    required this.emptyColor,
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
        ..color = emptyColor;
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
      paint.color = flexibilidadeColor(isDark);
      canvas.drawArc(rect, startAngle, flexSweep, false, paint);
      startAngle += flexSweep;
    }

    if (cardio > 0) {
      final cardioSweep = (cardio / total) * 2 * math.pi;
      paint.color = cardioColor(isDark);
      canvas.drawArc(rect, startAngle, cardioSweep, false, paint);
      startAngle += cardioSweep;
    }

    if (forca > 0) {
      final forcaSweep = (forca / total) * 2 * math.pi;
      paint.color = forcaColor(isDark);
      canvas.drawArc(rect, startAngle, forcaSweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant DonutChartPainter oldDelegate) {
    return oldDelegate.flexibilidade != flexibilidade ||
        oldDelegate.cardio != cardio ||
        oldDelegate.forca != forca ||
        oldDelegate.isDark != isDark ||
        oldDelegate.emptyColor != emptyColor;
  }
}
