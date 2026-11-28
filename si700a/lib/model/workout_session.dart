import 'workout_plan.dart';

class WorkoutSession {
  const WorkoutSession({
    required this.id,
    required this.planId,
    required this.title,
    required this.category,
    required this.startedAt,
    required this.endedAt,
    required this.durationSeconds,
    required this.completed,
    this.isRest = false,
  });

  final String id;
  final String planId;
  final String title;
  final WorkoutCategory category;
  final DateTime startedAt;
  final DateTime endedAt;
  final int durationSeconds;
  final bool completed;

  // The prototype includes one illustrative rest day in its history.
  final bool isRest;

  WorkoutSession.fromMap(String id, Map<String, Object?> data)
    : this(
        id: id,
        planId: data['planId'] as String,
        title: data['title'] as String,
        category: WorkoutCategory.values.byName(data['category'] as String),
        startedAt: data['startedAt'] as DateTime,
        endedAt: data['endedAt'] as DateTime,
        durationSeconds: data['durationSeconds'] as int,
        completed: data['completed'] as bool,
      );

  // The provider will translate DateTime to and from Firestore Timestamp.
  Map<String, Object?> toMap() => {
    'planId': planId,
    'title': title,
    'category': category.name,
    'startedAt': startedAt,
    'endedAt': endedAt,
    'durationSeconds': durationSeconds,
    'completed': completed,
  };

  WorkoutSession withCompletion(bool value) => WorkoutSession(
    id: id,
    planId: planId,
    title: title,
    category: category,
    startedAt: startedAt,
    endedAt: endedAt,
    durationSeconds: durationSeconds,
    completed: value,
    isRest: isRest,
  );
}
