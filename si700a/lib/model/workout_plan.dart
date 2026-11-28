enum WorkoutCategory { strength, cardio, flexibility }

class WorkoutStep {
  const WorkoutStep(this.name, this.detail);

  final String name;
  final String detail;

  WorkoutStep.fromMap(Map<String, Object?> data)
    : this(data['name'] as String, data['detail'] as String);

  Map<String, Object?> toMap() => {'name': name, 'detail': detail};
}

class WorkoutPlan {
  WorkoutPlan({
    required this.id,
    required this.name,
    required this.category,
    required Iterable<int> weekdays,
    required Iterable<WorkoutStep> steps,
    this.alarmEnabled = false,
  }) : weekdays = List.unmodifiable(weekdays),
       steps = List.unmodifiable(steps);

  final String id;
  final String name;
  final WorkoutCategory category;
  final List<int> weekdays;
  final List<WorkoutStep> steps;
  final bool alarmEnabled;

  WorkoutPlan.fromMap(String id, Map<String, Object?> data)
    : this(
        id: id,
        name: data['name'] as String,
        category: WorkoutCategory.values.byName(data['category'] as String),
        weekdays: (data['weekdays'] as List).cast<int>(),
        steps: (data['steps'] as List).map(
          (step) => WorkoutStep.fromMap(Map<String, Object?>.from(step as Map)),
        ),
        alarmEnabled: data['alarmEnabled'] as bool? ?? false,
      );

  Map<String, Object?> toMap() => {
    'name': name,
    'category': category.name,
    'weekdays': weekdays,
    'steps': steps.map((step) => step.toMap()).toList(),
    if (alarmEnabled) 'alarmEnabled': true,
  };
}
