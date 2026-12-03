import 'package:flutter/material.dart';

import '../bloc/overview_bloc.dart';
import '../config/app_theme.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key, required this.bloc});

  final OverviewBloc bloc;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return StreamBuilder<void>(
      stream: bloc.changes,
      builder: (context, _) {
        final list = bloc.achievements;
        final unlockedCount = list.where((a) => a.unlocked).length;
        final overallRatio = list.isEmpty ? 0.0 : unlockedCount / list.length;

        return Scaffold(
          backgroundColor: AppTheme.background,
          appBar: AppBar(
            title: const Text('Conquistas'),
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: AppTheme.pagePadding,
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: AppTheme.cardPadding,
                    decoration: AppTheme.card,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.accentSoft,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppTheme.accentBorder,
                                ),
                              ),
                              child: Icon(
                                Icons.military_tech_rounded,
                                size: 28,
                                color: AppTheme.accent,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'PROGRESSO GERAL',
                                    style: AppTheme.sectionLabel,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$unlockedCount de ${list.length} desbloqueadas',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.primaryAction,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: overallRatio,
                            minHeight: 7,
                            backgroundColor: AppTheme.surfaceMuted,
                            valueColor: AlwaysStoppedAnimation(
                              AppTheme.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTheme.sectionSpacing),
                  for (final item in list)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: AppTheme.cardPadding,
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: item.unlocked
                              ? AppTheme.accentBorder
                              : AppTheme.borderSubtle,
                          width: item.unlocked ? 1.5 : 1,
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
                          Container(
                            width: 50,
                            height: 50,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: item.unlocked
                                  ? AppTheme.accentSoft
                                  : AppTheme.surfaceMuted,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: item.unlocked
                                    ? AppTheme.accentBorder
                                    : AppTheme.borderSubtle,
                              ),
                            ),
                            child: item.assetPath != null
                                ? Image.asset(item.assetPath!)
                                : Icon(
                                    item.unlocked
                                        ? Icons.emoji_events_rounded
                                        : Icons.lock_outline_rounded,
                                    color: item.unlocked
                                        ? AppTheme.accent
                                        : AppTheme.textSecondary,
                                  ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      item.title,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.primaryAction,
                                      ),
                                    ),
                                    Text(
                                      '${item.current.clamp(0, item.target)}/${item.target}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: item.unlocked
                                            ? AppTheme.accent
                                            : AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.description,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: item.progress,
                                    minHeight: 6,
                                    backgroundColor: AppTheme.surfaceMuted,
                                    valueColor: AlwaysStoppedAnimation(
                                      item.unlocked
                                          ? AppTheme.accent
                                          : AppTheme.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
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
