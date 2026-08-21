class MealLogItem {
  final String id;
  final String mealTime;
  final String foodName;
  final String portion;
  final int? estimatedCalories;
  final String? notes;
  final DateTime loggedAt;

  MealLogItem({
    required this.id,
    required this.mealTime,
    required this.foodName,
    this.portion = 'medium',
    this.estimatedCalories,
    this.notes,
    required this.loggedAt,
  });

  factory MealLogItem.fromJson(Map<String, dynamic> json) {
    return MealLogItem(
      id: json['id'] as String,
      mealTime: json['mealTime'] as String? ?? json['meal_time'] as String? ?? 'lunch',
      foodName: json['foodName'] as String? ?? json['food_name'] as String? ?? '',
      portion: json['portion'] as String? ?? 'medium',
      estimatedCalories: json['estimatedCalories'] as int? ?? json['estimated_calories'] as int?,
      notes: json['notes'] as String?,
      loggedAt: json['loggedAt'] != null 
          ? DateTime.parse(json['loggedAt'] as String)
          : DateTime.now(),
    );
  }
}

class ExerciseLogItem {
  final String id;
  final String exerciseName;
  final int durationMinutes;
  final String intensity;
  final int? estimatedCaloriesBurned;
  final String? notes;
  final DateTime loggedAt;

  ExerciseLogItem({
    required this.id,
    required this.exerciseName,
    required this.durationMinutes,
    this.intensity = 'medium',
    this.estimatedCaloriesBurned,
    this.notes,
    required this.loggedAt,
  });

  factory ExerciseLogItem.fromJson(Map<String, dynamic> json) {
    return ExerciseLogItem(
      id: json['id'] as String,
      exerciseName: json['exerciseName'] as String? ?? json['exercise_name'] as String? ?? '',
      durationMinutes: json['durationMinutes'] as int? ?? json['duration_minutes'] as int? ?? 15,
      intensity: json['intensity'] as String? ?? 'medium',
      estimatedCaloriesBurned: json['estimatedCaloriesBurned'] as int? ?? json['estimated_calories_burned'] as int?,
      notes: json['notes'] as String?,
      loggedAt: json['loggedAt'] != null 
          ? DateTime.parse(json['loggedAt'] as String)
          : DateTime.now(),
    );
  }
}

class WeightLogItem {
  final String id;
  final double weightKg;
  final String? notes;
  final DateTime loggedAt;

  WeightLogItem({
    required this.id,
    required this.weightKg,
    this.notes,
    required this.loggedAt,
  });

  factory WeightLogItem.fromJson(Map<String, dynamic> json) {
    return WeightLogItem(
      id: json['id'] as String,
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? (json['weight_kg'] as num?)?.toDouble() ?? 60.0,
      notes: json['notes'] as String?,
      loggedAt: json['loggedAt'] != null 
          ? DateTime.parse(json['loggedAt'] as String)
          : DateTime.now(),
    );
  }
}

class TimelineActivity {
  final String id;
  final String type; // meal, exercise, weight, water
  final String title;
  final String? subtitle;
  final String time;

  TimelineActivity({
    required this.id,
    required this.type,
    required this.title,
    this.subtitle,
    required this.time,
  });
}
