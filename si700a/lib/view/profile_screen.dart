import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../bloc/goals_bloc.dart';
import '../bloc/overview_bloc.dart';
import '../bloc/plan_bloc.dart';
import '../config/app_theme.dart';
import 'achievements_screen.dart';
import 'goals_screen.dart';
import 'reminders_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.bloc,
    required this.plans,
    required this.goals,
    required this.onSignOut,
  });

  final OverviewBloc bloc;
  final PlanBloc plans;
  final GoalsBloc goals;
  final Future<void> Function()? onSignOut;

  Future<void> _openWeightPicker(
    BuildContext context,
    double? currentWeight,
  ) async {
    final existingGoal = goals.weightGoal;
    final result = await showModalBottomSheet<({double weight, bool setGoal, int targetKg})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _WeightPickerSheet(
        initialWeight: currentWeight ?? 70.0,
        initialSetGoal: existingGoal != null,
        initialTargetKg: existingGoal?.target,
      ),
    );

    if (result == null || !context.mounted) return;
    final savedWeight = await bloc.updateBodyMetrics(weightKg: result.weight);
    GoalSaveResult? goalResult;
    if (result.setGoal) {
      goalResult = await goals.saveWeightGoal(result.targetKg);
    }
    if (!context.mounted) return;
    final ok =
        savedWeight &&
        (goalResult == null ||
            goalResult == GoalSaveResult.saved ||
            goalResult == GoalSaveResult.pending);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? (result.setGoal
                    ? 'Peso e meta atualizados!'
                    : 'Peso atualizado!')
              : 'Não foi possível salvar os dados.',
        ),
        backgroundColor: ok ? AppTheme.accentDark : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _openHeightPicker(
    BuildContext context,
    double? currentHeight,
  ) async {
    final selectedHeight = await showModalBottomSheet<double>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _HeightPickerSheet(initialHeight: currentHeight ?? 1.70),
    );

    if (selectedHeight == null || !context.mounted) return;
    final ok = await bloc.updateBodyMetrics(heightM: selectedHeight);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Altura atualizada!' : 'Não foi possível salvar a altura.',
        ),
        backgroundColor: ok ? AppTheme.accentDark : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: StreamBuilder<void>(
          stream: bloc.changes,
          builder: (context, _) {
            return StreamBuilder<void>(
              stream: goals.changes,
              builder: (context, _) {
                final profile = bloc.profile;
                final weight = profile?.weightKg;
                final height = profile?.heightM;
                final weightGoal = goals.weightGoal;

                return SingleChildScrollView(
                  padding: AppTheme.pagePadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // --- CARD 1: INFORMAÇÕES DO USUÁRIO ---
                      Container(
                        width: double.infinity,
                        padding: AppTheme.cardPadding,
                        decoration: AppTheme.card,
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppTheme.accentSoft,
                                shape: BoxShape.circle,
                              ),
                              child: const CircleAvatar(
                                radius: 44,
                                backgroundColor: AppTheme.accent,
                                child: Icon(
                                  Icons.person_rounded,
                                  size: 50,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              profile?.name ?? 'Nome do Usuário',
                              style: AppTheme.title,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              profile?.email ?? '',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppTheme.sectionSpacing),

                      // --- CARD 2: MÉTRICAS / ESTATÍSTICAS DO ATLETA ---
                      Container(
                        width: double.infinity,
                        padding: AppTheme.cardPadding,
                        decoration: AppTheme.card,
                        child: Row(
                          children: [
                            Expanded(
                              child: _StatItem(
                                title: 'PESO',
                                value: weight == null
                                    ? '—'
                                    : '${weight.toStringAsFixed(1)} kg',
                                subtitle: weightGoal != null
                                    ? 'Meta: ${weightGoal.target} kg'
                                    : null,
                                editable: true,
                                onTap: () => _openWeightPicker(context, weight),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StatItem(
                                title: 'ALTURA',
                                value: height == null
                                    ? '—'
                                    : '${height.toStringAsFixed(2)} m',
                                editable: true,
                                onTap: () => _openHeightPicker(context, height),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StatItem(
                                title: 'TREINOS',
                                value: '${bloc.summary.total}',
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppTheme.sectionSpacing),

                      // --- CARD 3: OPÇÕES E CONFIGURAÇÕES ---
                      Container(
                        width: double.infinity,
                        decoration: AppTheme.card,
                        clipBehavior: Clip.antiAlias,
                        child: Material(
                          color: Colors.transparent,
                          child: Column(
                            children: [
                              _ProfileOptionTile(
                                icon: Icons.flag_outlined,
                                title: 'Minhas Metas',
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => GoalsScreen(bloc: goals),
                                    ),
                                  );
                                },
                              ),
                              const Divider(
                                height: 1,
                                indent: 16,
                                endIndent: 16,
                              ),
                              _ProfileOptionTile(
                                icon: Icons.notifications_none,
                                title: 'Lembretes de Treino',
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => RemindersScreen(
                                        plansBloc: plans,
                                        overviewBloc: bloc,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const Divider(
                                height: 1,
                                indent: 16,
                                endIndent: 16,
                              ),
                              _ProfileOptionTile(
                                icon: Icons.military_tech_outlined,
                                title: 'Conquistas',
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          AchievementsScreen(bloc: bloc),
                                    ),
                                  );
                                },
                              ),
                              const Divider(
                                height: 1,
                                indent: 16,
                                endIndent: 16,
                              ),
                              ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppTheme.accentSoft,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.logout,
                                    size: 20,
                                    color: AppTheme.accent,
                                  ),
                                ),
                                title: const Text(
                                  'Sair da Conta',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.accent,
                                  ),
                                ),
                                trailing: onSignOut == null
                                    ? const SizedBox.square(
                                        dimension: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          semanticsLabel: 'Encerrando sessão',
                                        ),
                                      )
                                    : null,
                                onTap: onSignOut,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _WeightPickerSheet extends StatefulWidget {
  const _WeightPickerSheet({
    required this.initialWeight,
    required this.initialSetGoal,
    this.initialTargetKg,
  });

  final double initialWeight;
  final bool initialSetGoal;
  final int? initialTargetKg;

  @override
  State<_WeightPickerSheet> createState() => _WeightPickerSheetState();
}

class _WeightPickerSheetState extends State<_WeightPickerSheet> {
  late int _wholeKg;
  late int _tenths;
  late bool _setAsGoal;
  late int _targetKg;
  late final FixedExtentScrollController _wholeController;
  late final FixedExtentScrollController _tenthsController;
  late final FixedExtentScrollController _targetController;

  @override
  void initState() {
    super.initState();
    final clamped = widget.initialWeight.clamp(30.0, 250.0);
    _wholeKg = clamped.floor();
    _tenths = ((clamped - _wholeKg) * 10).round().clamp(0, 9);
    _setAsGoal = widget.initialSetGoal;
    _targetKg = (widget.initialTargetKg ?? _wholeKg).clamp(30, 250);

    _wholeController = FixedExtentScrollController(initialItem: _wholeKg - 30);
    _tenthsController = FixedExtentScrollController(initialItem: _tenths);
    _targetController = FixedExtentScrollController(initialItem: _targetKg - 30);
  }

  @override
  void dispose() {
    _wholeController.dispose();
    _tenthsController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.borderSubtle,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Atualizar Peso',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryAction,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Deslize para selecionar seu peso atual',
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 160,
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: CupertinoPicker(
                      scrollController: _wholeController,
                      itemExtent: 40,
                      useMagnifier: true,
                      magnification: 1.12,
                      onSelectedItemChanged: (index) {
                        setState(() => _wholeKg = 30 + index);
                      },
                      children: [
                        for (var kg = 30; kg <= 250; kg++)
                          Center(
                            child: Text(
                              '$kg',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryAction,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: CupertinoPicker(
                      scrollController: _tenthsController,
                      itemExtent: 40,
                      useMagnifier: true,
                      magnification: 1.12,
                      onSelectedItemChanged: (index) {
                        setState(() => _tenths = index);
                      },
                      children: [
                        for (var d = 0; d <= 9; d++)
                          Center(
                            child: Text(
                              ',$d kg',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryAction,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: AppTheme.innerTile,
              child: Column(
                children: [
                  SwitchListTile(
                    value: _setAsGoal,
                    activeColor: AppTheme.accent,
                    title: const Text(
                      'Definir meta de peso',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryAction,
                      ),
                    ),
                    subtitle: Text(
                      _setAsGoal
                          ? 'Alvo: $_targetKg kg'
                          : 'Acompanhe seu peso em Minhas Metas',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() => _setAsGoal = value);
                    },
                  ),
                  if (_setAsGoal)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: SizedBox(
                        height: 110,
                        child: CupertinoPicker(
                          scrollController: _targetController,
                          itemExtent: 36,
                          useMagnifier: true,
                          magnification: 1.1,
                          onSelectedItemChanged: (index) {
                            setState(() => _targetKg = 30 + index);
                          },
                          children: [
                            for (var kg = 30; kg <= 250; kg++)
                              Center(
                                child: Text(
                                  'Meta: $kg kg',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.accent,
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
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, (
                    weight: _wholeKg + (_tenths / 10.0),
                    setGoal: _setAsGoal,
                    targetKg: _targetKg,
                  ));
                },
                style: AppTheme.saveButton,
                child: const Text(
                  'Salvar',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeightPickerSheet extends StatefulWidget {
  const _HeightPickerSheet({required this.initialHeight});

  final double initialHeight;

  @override
  State<_HeightPickerSheet> createState() => _HeightPickerSheetState();
}

class _HeightPickerSheetState extends State<_HeightPickerSheet> {
  late int _meters;
  late int _centimeters;
  late final FixedExtentScrollController _metersController;
  late final FixedExtentScrollController _cmController;

  @override
  void initState() {
    super.initState();
    final clamped = widget.initialHeight.clamp(1.00, 2.30);
    _meters = clamped.floor().clamp(1, 2);
    _centimeters = ((clamped - _meters) * 100).round().clamp(0, 99);
    if (_meters == 2 && _centimeters > 30) _centimeters = 30;

    _metersController = FixedExtentScrollController(initialItem: _meters - 1);
    _cmController = FixedExtentScrollController(initialItem: _centimeters);
  }

  @override
  void dispose() {
    _metersController.dispose();
    _cmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxCm = _meters == 2 ? 30 : 99;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.borderSubtle,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Atualizar Altura',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryAction,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Deslize para selecionar sua altura',
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 160,
              child: Row(
                children: [
                  Expanded(
                    child: CupertinoPicker(
                      scrollController: _metersController,
                      itemExtent: 40,
                      useMagnifier: true,
                      magnification: 1.12,
                      onSelectedItemChanged: (index) {
                        final nextMeters = 1 + index;
                        final nextMaxCm = nextMeters == 2 ? 30 : 99;
                        if (_centimeters > nextMaxCm) {
                          _centimeters = nextMaxCm;
                          _cmController.jumpToItem(nextMaxCm);
                        }
                        setState(() => _meters = nextMeters);
                      },
                      children: const [
                        Center(
                          child: Text(
                            '1 m',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primaryAction,
                            ),
                          ),
                        ),
                        Center(
                          child: Text(
                            '2 m',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primaryAction,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: CupertinoPicker(
                      scrollController: _cmController,
                      itemExtent: 40,
                      useMagnifier: true,
                      magnification: 1.12,
                      onSelectedItemChanged: (index) {
                        setState(() => _centimeters = index);
                      },
                      children: [
                        for (var cm = 0; cm <= maxCm; cm++)
                          Center(
                            child: Text(
                              '${cm.toString().padLeft(2, '0')} cm',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryAction,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, _meters + (_centimeters / 100.0));
                },
                style: AppTheme.saveButton,
                child: const Text(
                  'Salvar',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileOptionTile extends StatelessWidget {
  const _ProfileOptionTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.accentSoft,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: AppTheme.accent),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: AppTheme.primaryAction,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 15,
        color: AppTheme.textSecondary,
      ),
      onTap: onTap,
    );
  }
}

class _StatItem extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final bool editable;
  final VoidCallback? onTap;

  const _StatItem({
    required this.title,
    required this.value,
    this.subtitle,
    this.editable = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: AppTheme.innerTile,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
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
              if (editable) ...[
                const SizedBox(width: 4),
                const Icon(
                  Icons.edit_outlined,
                  size: 11,
                  color: AppTheme.accent,
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryAction,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.accent,
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: content,
      ),
    );
  }
}