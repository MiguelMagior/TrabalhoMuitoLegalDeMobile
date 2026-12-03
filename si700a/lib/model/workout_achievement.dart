class WorkoutAchievement {
  const WorkoutAchievement({
    required this.id,
    required this.title,
    required this.description,
    required this.current,
    required this.target,
    this.assetPath,
  });

  final String id;
  final String title;
  final String description;
  final int current;
  final int target;
  final String? assetPath;

  bool get unlocked => current >= target;
  double get progress => target <= 0 ? 1.0 : (current / target).clamp(0.0, 1.0);
}