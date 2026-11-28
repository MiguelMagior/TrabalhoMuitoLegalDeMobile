class WorkoutProfile {
  const WorkoutProfile({
    required this.name,
    required this.email,
    this.weightKg,
    this.heightM,
  });

  final String name;
  final String email;
  final double? weightKg;
  final double? heightM;
}
