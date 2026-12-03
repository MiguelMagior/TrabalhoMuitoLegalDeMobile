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

  WorkoutProfile copyWith({
    String? name,
    String? email,
    double? weightKg,
    double? heightM,
  }) => WorkoutProfile(
    name: name ?? this.name,
    email: email ?? this.email,
    weightKg: weightKg ?? this.weightKg,
    heightM: heightM ?? this.heightM,
  );
}
