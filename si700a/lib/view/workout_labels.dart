import '../model/workout_plan.dart';

const workoutWeekdayLabels = ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sab'];

String workoutCategoryLabel(WorkoutCategory category) => switch (category) {
  WorkoutCategory.strength => 'Força',
  WorkoutCategory.cardio => 'Cardio',
  WorkoutCategory.flexibility => 'Flexibilidade',
};
