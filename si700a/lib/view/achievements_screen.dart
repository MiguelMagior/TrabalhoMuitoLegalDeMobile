import 'package:flutter/material.dart';

import '../bloc/overview_bloc.dart';
import '../config/app_theme.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key, required this.bloc});

  final OverviewBloc bloc;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<void>(
      stream: bloc.changes,
      builder: (context, _) {
        final list = bloc.achievements;
        final unlockedCount = list.where((a) => a.unlocked).length;

        return Scaffold(
          backgroundColor: AppTheme.background,
          appBar: AppBar(
            title: const Text(
              'Conquistas',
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
                children: [
                  Container(
                    width: double.infinity,
                    padding: AppTheme.cardPadding,
                    decoration: AppTheme.card,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.accentSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.military_tech_rounded,
                            size: 28,
                            color: AppTheme.accent,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'PROGRESSO GERAL',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$unlockedCount de ${list.length} desbloqueadas',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryAction,
                              ),
                            ),
                          ],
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
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: item.unlocked
                              ? AppTheme.accentBorder
                              : AppTheme.borderSubtle,
                          width: item.unlocked ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: item.unlocked
                                  ? AppTheme.accentSoft
                                  : AppTheme.surfaceMuted,
                              borderRadius: BorderRadius.circular(14),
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
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.primaryAction,
                                      ),
                                    ),
                                    Text(
                                      '${item.current.clamp(0, item.target)}/${item.target}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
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
                                  style: const TextStyle(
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