class UserModel {
  final String id;
  final String email;
  final String displayName;
  final String? gender;
  final int? birthYear;
  final double? heightCm;
  final double? currentWeightKg;
  final double? targetWeightKg;
  final String goal;
  final String dietStyle;
  final String activityLevel;

  UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.gender,
    this.birthYear,
    this.heightCm,
    this.currentWeightKg,
    this.targetWeightKg,
    this.goal = 'healthier',
    this.dietStyle = 'relaxed',
    this.activityLevel = 'light',
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      displayName: json['displayName'] as String? ?? json['display_name'] as String? ?? 'User',
      gender: json['gender'] as String?,
      birthYear: json['birthYear'] as int? ?? json['birth_year'] as int?,
      heightCm: (json['heightCm'] as num?)?.toDouble() ?? (json['height_cm'] as num?)?.toDouble(),
      currentWeightKg: (json['currentWeightKg'] as num?)?.toDouble() ?? (json['current_weight_kg'] as num?)?.toDouble(),
      targetWeightKg: (json['targetWeightKg'] as num?)?.toDouble() ?? (json['target_weight_kg'] as num?)?.toDouble(),
      goal: json['goal'] as String? ?? 'healthier',
      dietStyle: json['dietStyle'] as String? ?? json['diet_style'] as String? ?? 'relaxed',
      activityLevel: json['activityLevel'] as String? ?? json['activity_level'] as String? ?? 'light',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'gender': gender,
      'birthYear': birthYear,
      'heightCm': heightCm,
      'currentWeightKg': currentWeightKg,
      'targetWeightKg': targetWeightKg,
      'goal': goal,
      'dietStyle': dietStyle,
      'activityLevel': activityLevel,
    };
  }
}
