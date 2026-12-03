import 'package:flutter/material.dart';

import '../bloc/plan_bloc.dart';
import '../config/app_theme.dart';
import '../model/workout_plan.dart';
import 'workout_labels.dart';

class InsertScreen extends StatefulWidget {
  const InsertScreen({super.key, required this.bloc});

  final PlanBloc bloc;

  @override
  State<InsertScreen> createState() => _InsertScreenState();
}

class _InsertScreenState extends State<InsertScreen> {
  final _nomeController = TextEditingController();
  final List<_StepFields> _etapas = [_StepFields()];

  @override
  void dispose() {
    _nomeController.dispose();
    for (final fields in _etapas) {
      fields.dispose();
    }
    super.dispose();
  }

  void _edit(WorkoutPlan? plan) {
    widget.bloc.edit(plan);
    _nomeController.text = plan?.name ?? '';
    setState(() {
      for (final fields in _etapas) {
        fields.dispose();
      }
      _etapas
        ..clear()
        ..addAll(plan?.steps.map(_StepFields.new) ?? [_StepFields()]);
    });
  }

  Future<void> _salvarTreino() async {
    FocusScope.of(context).unfocus();
    final name = _nomeController.text;
    final result = await widget.bloc.save(name, [
      for (final fields in _etapas)
        WorkoutStep(fields.name.text, fields.detail.text),
    ]);
    if (!mounted || result == PlanSaveResult.busy) return;

    final message = switch (result) {
      PlanSaveResult.pending =>
        'Plano salvo no dispositivo. Sincronização pendente.',
      PlanSaveResult.saved => 'Treino "${name.trim()}" cadastrado!',
      PlanSaveResult.missingName => 'Informe o nome do treino.',
      PlanSaveResult.missingStepName => 'Informe o nome de cada exercício.',
      PlanSaveResult.tooManySteps => 'Insira até 12 etapas.',
      PlanSaveResult.fieldsTooLong =>
        'Use até 80 caracteres nos nomes e 500 nos detalhes.',
      _ => 'Não foi possível salvar o treino.',
    };
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: result == PlanSaveResult.saved
            ? AppTheme.accentDark
            : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _confirmDelete(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir plano?'),
        content: const Text(
          'Os registros dos treinos já realizados serão preservados.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final saved = await widget.bloc.deletePlan(id);
    if (!mounted) return;
    if (saved && widget.bloc.editingId == id) _edit(null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved ? 'Exclusão solicitada.' : 'Não foi possível excluir o plano.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return StreamBuilder<void>(
      stream: widget.bloc.changes,
      builder: (context, snapshot) => _buildForm(),
    );
  }

  Widget _buildForm() {
    final bloc = widget.bloc;
    final savedPlans = bloc.editablePlans;
    final editingId = bloc.editingId;
    final exists = savedPlans.any((plan) => plan.id == editingId);
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppTheme.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- CARD 1: FORMULÁRIO PRINCIPAL ---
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
                        Text(
                          exists ? 'EDITAR TREINO' : 'CADASTRAR TREINO',
                          style: AppTheme.title,
                        ),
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
                            exists ? 'EDIÇÃO' : 'NOVO',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: AppTheme.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (savedPlans.isNotEmpty) ...[
                      Text('SELECIONAR PLANO', style: AppTheme.sectionLabel),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: AppTheme.innerTile,
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: exists ? editingId : '',
                            dropdownColor: AppTheme.surface,
                            icon: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppTheme.primaryAction,
                            ),
                            onChanged: bloc.saving
                                ? null
                                : (id) {
                                    _edit(
                                      savedPlans
                                          .where((plan) => plan.id == id)
                                          .firstOrNull,
                                    );
                                  },
                            items: [
                              DropdownMenuItem(
                                value: '',
                                child: Text(
                                  'Novo treino',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.primaryAction,
                                  ),
                                ),
                              ),
                              for (final plan in savedPlans)
                                DropdownMenuItem(
                                  value: plan.id,
                                  child: Text(
                                    plan.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.primaryAction,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],

                    if (editingId != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TextButton.icon(
                          onPressed: bloc.saving
                              ? null
                              : () {
                                  if (exists) {
                                    _confirmDelete(editingId);
                                  } else {
                                    _edit(null);
                                  }
                                },
                          icon: Icon(
                            exists ? Icons.delete_outline : Icons.add_rounded,
                            size: 18,
                          ),
                          label: Text(
                            exists ? 'Excluir plano' : 'Novo formulário',
                          ),
                        ),
                      ),

                    // Campo NOME
                    Text('NOME DO TREINO', style: AppTheme.sectionLabel),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _nomeController,
                      textCapitalization: TextCapitalization.sentences,
                      style: TextStyle(color: AppTheme.primaryAction),
                      decoration: AppTheme.formField('Ex: Treino A — Superiores'),
                    ),
                    const SizedBox(height: 14),

                    // Campo CATEGORIA
                    Text('CATEGORIA', style: AppTheme.sectionLabel),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: AppTheme.innerTile,
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<WorkoutCategory>(
                          value: bloc.category,
                          isExpanded: true,
                          dropdownColor: AppTheme.surface,
                          icon: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppTheme.primaryAction,
                          ),
                          items: [
                            for (final category in WorkoutCategory.values)
                              DropdownMenuItem(
                                value: category,
                                child: Text(
                                  workoutCategoryLabel(category),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.primaryAction,
                                  ),
                                ),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) bloc.selectCategory(value);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // AGENDAR - DIA DA SEMANA
                    Text(
                      'AGENDAR — DIAS DA SEMANA',
                      style: AppTheme.sectionLabel,
                    ),
                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(7, (index) {
                        final day = index == 0 ? DateTime.sunday : index;
                        final isSelected = bloc.weekdays.contains(day);
                        return GestureDetector(
                          onTap: () => bloc.toggleDay(day),
                          child: Column(
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppTheme.accent
                                      : AppTheme.surfaceMuted,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? AppTheme.accent
                                        : AppTheme.borderSubtle,
                                    width: 1.8,
                                  ),
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check_rounded,
                                        size: 18,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                workoutWeekdayLabels[index],
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? AppTheme.accent
                                      : AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 18),

                    // ALARME
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      decoration: AppTheme.innerTile,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.notifications_active_outlined,
                                size: 20,
                                color: AppTheme.accent,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Lembrete no dia agendado',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primaryAction,
                                ),
                              ),
                            ],
                          ),
                          Switch(
                            value: bloc.alarmEnabled,
                            onChanged: bloc.setAlarm,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppTheme.sectionSpacing),

              // --- CARD 2: ETAPAS DO TREINO ---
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
                            '${_etapas.length}/12',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _etapas.length,
                      itemBuilder: (context, index) {
                        final fields = _etapas[index];
                        return Padding(
                          key: ObjectKey(fields),
                          padding: const EdgeInsets.only(bottom: 10.0),
                          child: Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AppTheme.isDark
                                      ? AppTheme.surfaceMuted
                                      : AppTheme.primaryAction,
                                  shape: BoxShape.circle,
                                  border: AppTheme.isDark
                                      ? Border.all(color: AppTheme.borderSubtle)
                                      : null,
                                ),
                                child: Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.isDark
                                        ? AppTheme.primaryAction
                                        : Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 3,
                                child: TextField(
                                  controller: fields.name,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  style: TextStyle(
                                    color: AppTheme.primaryAction,
                                  ),
                                  decoration: AppTheme.formField(
                                    'Exercício',
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 11,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: TextField(
                                  controller: fields.detail,
                                  style: TextStyle(
                                    color: AppTheme.primaryAction,
                                  ),
                                  decoration: AppTheme.formField(
                                    'Qtd/Tempo',
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 11,
                                    ),
                                  ),
                                ),
                              ),
                              if (_etapas.length > 1)
                                IconButton(
                                  tooltip: 'Remover etapa',
                                  visualDensity: VisualDensity.compact,
                                  icon: Icon(
                                    Icons.remove_circle_outline_rounded,
                                    color: AppTheme.accent,
                                  ),
                                  onPressed: () => setState(
                                    () => _etapas.removeAt(index).dispose(),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 6),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _etapas.length >= 12
                            ? null
                            : () => setState(() => _etapas.add(_StepFields())),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.accent,
                          side: BorderSide(color: AppTheme.accentBorder),
                          backgroundColor: AppTheme.accentSoft,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(
                          Icons.add_circle_outline_rounded,
                          size: 20,
                        ),
                        label: const Text(
                          'Adicionar etapa',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppTheme.sectionSpacing),

              // --- BOTÃO DE CADASTRAR ---
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: bloc.saving ? null : _salvarTreino,
                  style: AppTheme.saveButton,
                  child: Text(
                    bloc.saving ? 'Aguardando confirmação…' : 'Salvar Treino',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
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

class _StepFields {
  _StepFields([WorkoutStep? step])
    : name = TextEditingController(text: step?.name),
      detail = TextEditingController(text: step?.detail);

  final TextEditingController name;
  final TextEditingController detail;

  void dispose() {
    name.dispose();
    detail.dispose();
  }
}
