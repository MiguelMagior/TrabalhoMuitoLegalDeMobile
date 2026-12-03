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

  Future<void> _openNameEditor(
    BuildContext context,
    String? currentName,
  ) async {
    final newName = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _EditNameSheet(initialName: currentName ?? ''),
    );

    if (newName == null || !context.mounted) return;
    final ok = await bloc.updateName(newName);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Nome atualizado!' : 'Não foi possível atualizar o nome.',
        ),
        backgroundColor: ok ? AppTheme.accentDark : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _openWeightPicker(
    BuildContext context,
    double? currentWeight,
  ) async {
    final existingGoal = goals.weightGoal;
    final result =
        await showModalBottomSheet<({double weight, bool setGoal, int targetKg})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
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
      backgroundColor: AppTheme.surface,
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
    Theme.of(context);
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
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: AppTheme.accentSoft,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppTheme.accentBorder,
                                  width: 1.5,
                                ),
                              ),
                              child: CircleAvatar(
                                radius: 42,
                                backgroundColor: AppTheme.accent,
                                child: const Icon(
                                  Icons.person_rounded,
                                  size: 46,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () =>
                                    _openNameEditor(context, profile?.name),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 4,
                                  ),
                                  child: Text(
                                    profile?.name ?? 'Nome do Usuário',
                                    textAlign: TextAlign.center,
                                    style: AppTheme.title,
                                  ),
                                ),
                              ),
                            ),
                            if ((profile?.email ?? '').isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                profile!.email,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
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
                                icon: Icons.notifications_none_rounded,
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
                              const _ThemeSelectorTile(),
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
                                  child: Icon(
                                    Icons.logout_rounded,
                                    size: 20,
                                    color: AppTheme.accent,
                                  ),
                                ),
                                title: Text(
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

class _ThemeSelectorTile extends StatelessWidget {
  const _ThemeSelectorTile();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppTheme.mode,
      builder: (context, currentMode, _) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.accentSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      AppTheme.isDark
                          ? Icons.dark_mode_outlined
                          : Icons.light_mode_outlined,
                      size: 20,
                      color: AppTheme.accent,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'Aparência',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryAction,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('Sistema'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Claro'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Escuro'),
                    ),
                  ],
                  selected: {currentMode},
                  onSelectionChanged: (selection) {
                    AppTheme.setMode(selection.first);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EditNameSheet extends StatefulWidget {
  const _EditNameSheet({required this.initialName});

  final String initialName;

  @override
  State<_EditNameSheet> createState() => _EditNameSheetState();
}

class _EditNameSheetState extends State<_EditNameSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) return;
    Navigator.pop(context, trimmed);
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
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
              Text(
                'Atualizar Nome',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primaryAction,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Digite como você quer ser chamado',
                style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryAction,
                ),
                decoration: AppTheme.formField('Seu nome'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: AppTheme.saveButton,
                  child: const Text('Salvar'),
                ),
              ),
            ],
          ),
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
    Theme.of(context);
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
            Text(
              'Atualizar Peso',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryAction,
              ),
            ),
            const SizedBox(height: 4),
            Text(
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
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 90,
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
                  SizedBox(
                    width: 70,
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
                              ',$d',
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
                  const SizedBox(width: 6),
                  Text(
                    'kg',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textSecondary,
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
                    title: Text(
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
                      style: TextStyle(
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
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 90,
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
                                        '$kg',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.accent,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'kg',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.accent,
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
                child: const Text('Salvar'),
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
    Theme.of(context);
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
            Text(
              'Atualizar Altura',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryAction,
              ),
            ),
            const SizedBox(height: 4),
            Text(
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
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 70,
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
                      children: [
                        Center(
                          child: Text(
                            '1',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primaryAction,
                            ),
                          ),
                        ),
                        Center(
                          child: Text(
                            '2',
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
                  Text(
                    'm',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 75,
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
                              cm.toString().padLeft(2, '0'),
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
                  Text(
                    'cm',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textSecondary,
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
                child: const Text('Salvar'),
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
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: AppTheme.primaryAction,
        ),
      ),
      trailing: Icon(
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
  final VoidCallback? onTap;

  const _StatItem({
    required this.title,
    required this.value,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: AppTheme.innerTile,
      child: Column(
        children: [
          Text(title, style: AppTheme.sectionLabel),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryAction,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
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
        borderRadius: BorderRadius.circular(14),
        child: content,
      ),
    );
  }
}
