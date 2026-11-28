import '../model/workout_plan.dart';
import '../model/workout_profile.dart';
import '../model/workout_session.dart';

const exampleProfile = WorkoutProfile(
  name: 'Nome do Usuário',
  email: 'usuario@email.com',
  weightKg: 75,
  heightM: 1.78,
);

final examplePlan = WorkoutPlan(
  id: 'example-plan',
  name: 'TÍTULO DO PLANO',
  category: WorkoutCategory.strength,
  weekdays: List.generate(7, (index) => index + 1),
  steps: const [
    WorkoutStep('Corrida de Aquecimento', '5 min'),
    WorkoutStep('Agachamento com Barra', '4x12'),
    WorkoutStep('Leg Press 45°', '3x10'),
    WorkoutStep('Cadeira Extensora', '4x15'),
  ],
);

List<WorkoutSession> exampleHistory() => [
  _example(30, 'Descanso', WorkoutCategory.strength, false, isRest: true),
  _example(31, 'Força - Inferior', WorkoutCategory.strength, true),
  _example(32, 'Força - Superior', WorkoutCategory.strength, true),
  _example(33, 'Corrida - 2km', WorkoutCategory.cardio, true),
  _example(34, 'Cardio - 30min', WorkoutCategory.cardio, true),
  _example(35, 'Flexibilidade', WorkoutCategory.flexibility, false),
];

WorkoutSession _example(
  int day,
  String title,
  WorkoutCategory category,
  bool completed, {
  bool isRest = false,
}) {
  final date = DateTime(2026, 8, day);
  return WorkoutSession(
    id: 'example-$day',
    planId: examplePlan.id,
    title: title,
    category: category,
    startedAt: date,
    endedAt: date,
    durationSeconds: 0,
    completed: completed,
    isRest: isRest,
  );
}
