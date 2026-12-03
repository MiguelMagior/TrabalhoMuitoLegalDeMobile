enum GoalMetric {
  weeklySessions,
  weeklyMinutes,
  streakDays,
  totalSessions,
  targetWeight,
}

class WorkoutGoal {
  const WorkoutGoal({
    required this.id,
    required this.title,
    required this.metric,
    required this.target,
  });

  final String id;
  final String title;
  final GoalMetric metric;
  final int target;

  WorkoutGoal.fromMap(String id, Map<String, Object?> data)
    : this(
        id: id,
        title: data['title'] as String,
        metric: GoalMetric.values.byName(data['metric'] as String),
        target: (data['target'] as num).round(),
      );

  Map<String, Object?> toMap() => {
    'title': title,
    'metric': metric.name,
    'target': target,
  };
}
