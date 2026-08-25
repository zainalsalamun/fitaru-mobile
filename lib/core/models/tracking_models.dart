class MealLogItem {
  final String id;
  final String mealTime;
  final String foodName;
  final String portion;
  final int? estimatedCalories;
  final String? photoUrl;
  final String? notes;
  final DateTime loggedAt;

  MealLogItem({
    required this.id,
    required this.mealTime,
    required this.foodName,
    this.portion = 'medium',
    this.estimatedCalories,
    this.photoUrl,
    this.notes,
    required this.loggedAt,
  });

  factory MealLogItem.fromJson(Map<String, dynamic> json) {
    return MealLogItem(
      id: json['id'] as String,
      mealTime: json['mealTime'] as String? ?? json['meal_time'] as String? ?? 'lunch',
      foodName: json['foodName'] as String? ?? json['food_name'] as String? ?? '',
      portion: json['portion'] as String? ?? json['portion_size'] as String? ?? 'medium',
      estimatedCalories: json['estimatedCalories'] as int? ?? json['estimated_calories'] as int?,
      photoUrl: json['photoUrl'] as String? ?? json['photo_url'] as String?,
      notes: json['notes'] as String? ?? json['note'] as String?,
      loggedAt: json['loggedAt'] != null 
          ? DateTime.parse(json['loggedAt'] as String)
          : (json['logged_at'] != null ? DateTime.parse(json['logged_at'] as String) : DateTime.now()),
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
      notes: json['notes'] as String? ?? json['note'] as String?,
      loggedAt: json['loggedAt'] != null 
          ? DateTime.parse(json['loggedAt'] as String)
          : (json['logged_at'] != null ? DateTime.parse(json['logged_at'] as String) : DateTime.now()),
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
      notes: json['notes'] as String? ?? json['note'] as String?,
      loggedAt: json['loggedAt'] != null 
          ? DateTime.parse(json['loggedAt'] as String)
          : (json['logged_at'] != null ? DateTime.parse(json['logged_at'] as String) : DateTime.now()),
    );
  }
}

class BodyProgressPhotoItem {
  final String id;
  final String userId;
  final String photoUrl;
  final double? weightKg;
  final String? note;
  final DateTime loggedAt;

  BodyProgressPhotoItem({
    required this.id,
    required this.userId,
    required this.photoUrl,
    this.weightKg,
    this.note,
    required this.loggedAt,
  });

  factory BodyProgressPhotoItem.fromJson(Map<String, dynamic> json) {
    return BodyProgressPhotoItem(
      id: json['id'] as String,
      userId: json['userId'] as String? ?? json['user_id'] as String? ?? '',
      photoUrl: json['photoUrl'] as String? ?? json['photo_url'] as String? ?? '',
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? (json['weight_kg'] as num?)?.toDouble(),
      note: json['note'] as String?,
      loggedAt: json['loggedAt'] != null
          ? DateTime.parse(json['loggedAt'] as String)
          : (json['logged_at'] != null ? DateTime.parse(json['logged_at'] as String) : DateTime.now()),
    );
  }
}

class TimelineActivity {
  final String id;
  final String type; // meal, exercise, weight, water
  final String title;
  final String? subtitle;
  final String? photoUrl;
  final String time;

  TimelineActivity({
    required this.id,
    required this.type,
    required this.title,
    this.subtitle,
    this.photoUrl,
    required this.time,
  });
}

class FoodItemModel {
  final String id;
  final String name;
  final String category;
  final String defaultPortion;
  final int caloriesPerPortion;
  final double? proteinG;
  final double? carbsG;
  final double? fatG;
  final String? notes;

  FoodItemModel({
    required this.id,
    required this.name,
    this.category = 'other',
    this.defaultPortion = 'medium',
    required this.caloriesPerPortion,
    this.proteinG,
    this.carbsG,
    this.fatG,
    this.notes,
  });

  factory FoodItemModel.fromJson(Map<String, dynamic> json) {
    return FoodItemModel(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? 'other',
      defaultPortion: json['default_portion'] as String? ?? 'medium',
      caloriesPerPortion: json['calories_per_portion'] as int? ?? json['caloriesPerPortion'] as int? ?? 0,
      proteinG: (json['protein_g'] as num?)?.toDouble() ?? (json['proteinG'] as num?)?.toDouble(),
      carbsG: (json['carbs_g'] as num?)?.toDouble() ?? (json['carbsG'] as num?)?.toDouble(),
      fatG: (json['fat_g'] as num?)?.toDouble() ?? (json['fatG'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
    );
  }
}

class ExerciseItemModel {
  final String id;
  final String name;
  final String category;
  final String defaultIntensity;
  final int defaultDurationMinutes;
  final int caloriesPer30Minutes;
  final String? notes;

  ExerciseItemModel({
    required this.id,
    required this.name,
    this.category = 'other',
    this.defaultIntensity = 'medium',
    this.defaultDurationMinutes = 30,
    required this.caloriesPer30Minutes,
    this.notes,
  });

  factory ExerciseItemModel.fromJson(Map<String, dynamic> json) {
    return ExerciseItemModel(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? 'other',
      defaultIntensity: json['default_intensity'] as String? ?? 'medium',
      defaultDurationMinutes: json['default_duration_minutes'] as int? ?? 30,
      caloriesPer30Minutes: json['calories_per_30_minutes'] as int? ?? 120,
      notes: json['notes'] as String?,
    );
  }

  int calculateCalories(int durationMinutes, String intensity) {
    final baseRate = caloriesPer30Minutes / 30.0;
    double multiplier = 1.0;
    if (intensity == 'light') {
      multiplier = 0.75;
    } else if (intensity == 'vigorous' || intensity == 'heavy') {
      multiplier = 1.4;
    }
    return (durationMinutes * baseRate * multiplier).round();
  }
}
