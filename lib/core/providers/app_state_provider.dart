import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/user_model.dart';
import '../models/tracking_models.dart';

class DashboardState {
  final UserModel? user;
  final bool isAuthenticated;
  final bool isOnboardingCompleted;
  final int waterGlasses;
  final int waterTarget;
  final int mealsCount;
  final int exerciseMinutes;
  final int exerciseTargetWeekly;
  final double latestWeight;
  final double startWeight;
  final double targetWeight;
  final List<MealLogItem> mealLogs;
  final List<ExerciseLogItem> exerciseLogs;
  final List<WeightLogItem> weightLogs;
  final List<TimelineActivity> timeline;
  final String friendlyInsight;

  DashboardState({
    this.user,
    this.isAuthenticated = false,
    this.isOnboardingCompleted = false,
    this.waterGlasses = 4,
    this.waterTarget = 8,
    this.mealsCount = 2,
    this.exerciseMinutes = 20,
    this.exerciseTargetWeekly = 3,
    this.latestWeight = 68.5,
    this.startWeight = 72.0,
    this.targetWeight = 65.0,
    this.mealLogs = const [],
    this.exerciseLogs = const [],
    this.weightLogs = const [],
    this.timeline = const [],
    this.friendlyInsight = 'Hari ini sudah 2 dari 4 kebiasaan tercatat. Progres tetap jalan, tidak perlu sempurna.',
  });

  int get consistencyScore {
    int score = 0;
    if (mealsCount > 0) score += 30;
    if (waterGlasses >= (waterTarget / 2)) score += 25;
    if (exerciseMinutes > 0) score += 25;
    if (weightLogs.isNotEmpty) score += 20;
    return score.clamp(0, 100);
  }

  DashboardState copyWith({
    UserModel? user,
    bool? isAuthenticated,
    bool? isOnboardingCompleted,
    int? waterGlasses,
    int? waterTarget,
    int? mealsCount,
    int? exerciseMinutes,
    int? exerciseTargetWeekly,
    double? latestWeight,
    double? startWeight,
    double? targetWeight,
    List<MealLogItem>? mealLogs,
    List<ExerciseLogItem>? exerciseLogs,
    List<WeightLogItem>? weightLogs,
    List<TimelineActivity>? timeline,
    String? friendlyInsight,
  }) {
    return DashboardState(
      user: user ?? this.user,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isOnboardingCompleted: isOnboardingCompleted ?? this.isOnboardingCompleted,
      waterGlasses: waterGlasses ?? this.waterGlasses,
      waterTarget: waterTarget ?? this.waterTarget,
      mealsCount: mealsCount ?? this.mealsCount,
      exerciseMinutes: exerciseMinutes ?? this.exerciseMinutes,
      exerciseTargetWeekly: exerciseTargetWeekly ?? this.exerciseTargetWeekly,
      latestWeight: latestWeight ?? this.latestWeight,
      startWeight: startWeight ?? this.startWeight,
      targetWeight: targetWeight ?? this.targetWeight,
      mealLogs: mealLogs ?? this.mealLogs,
      exerciseLogs: exerciseLogs ?? this.exerciseLogs,
      weightLogs: weightLogs ?? this.weightLogs,
      timeline: timeline ?? this.timeline,
      friendlyInsight: friendlyInsight ?? this.friendlyInsight,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  DashboardNotifier() : super(DashboardState()) {
    _initializeDemoData();
  }

  void _initializeDemoData() {
    final now = DateTime.now();
    final timeFormat = DateFormat('HH:mm');

    final initialMeal = MealLogItem(
      id: '1',
      mealTime: 'breakfast',
      foodName: 'Oatmeal & Pisang',
      portion: 'medium',
      estimatedCalories: 320,
      loggedAt: now.subtract(const Duration(hours: 4)),
    );

    final secondMeal = MealLogItem(
      id: '2',
      mealTime: 'lunch',
      foodName: 'Nasi Merah + Dada Ayam Panggang',
      portion: 'medium',
      estimatedCalories: 510,
      loggedAt: now.subtract(const Duration(hours: 1)),
    );

    final initialExercise = ExerciseLogItem(
      id: '1',
      exerciseName: 'Jalan Santai Sore',
      durationMinutes: 20,
      intensity: 'light',
      estimatedCaloriesBurned: 95,
      loggedAt: now.subtract(const Duration(minutes: 30)),
    );

    final initialTimeline = [
      TimelineActivity(
        id: 't3',
        type: 'exercise',
        title: 'Jalan Santai Sore (20 mnt)',
        subtitle: 'Intensitas ringan • ~95 kkal',
        time: timeFormat.format(now.subtract(const Duration(minutes: 30))),
      ),
      TimelineActivity(
        id: 't2',
        type: 'meal',
        title: 'Makan Siang: Nasi Merah + Ayam',
        subtitle: 'Porsi sedang • ~510 kkal',
        time: timeFormat.format(now.subtract(const Duration(hours: 1))),
      ),
      TimelineActivity(
        id: 't1',
        type: 'meal',
        title: 'Sarapan: Oatmeal & Pisang',
        subtitle: 'Porsi sedang • ~320 kkal',
        time: timeFormat.format(now.subtract(const Duration(hours: 4))),
      ),
    ];

    state = state.copyWith(
      user: UserModel(
        id: 'demo-user-1',
        email: 'alex@fitaru.app',
        displayName: 'Alex',
        heightCm: 172,
        currentWeightKg: 68.5,
        targetWeightKg: 65.0,
        goal: 'lose_weight',
        dietStyle: 'relaxed',
      ),
      isAuthenticated: true,
      isOnboardingCompleted: true,
      mealLogs: [initialMeal, secondMeal],
      exerciseLogs: [initialExercise],
      timeline: initialTimeline,
    );
  }

  void completeOnboarding() {
    state = state.copyWith(isOnboardingCompleted: true);
  }

  void login(String email, String password) {
    state = state.copyWith(
      isAuthenticated: true,
      user: UserModel(
        id: 'user-${DateTime.now().millisecondsSinceEpoch}',
        email: email,
        displayName: email.split('@').first,
      ),
    );
  }

  void loginWithUser(UserModel user) {
    state = state.copyWith(
      isAuthenticated: true,
      user: user,
      latestWeight: user.currentWeightKg ?? state.latestWeight,
      targetWeight: user.targetWeightKg ?? state.targetWeight,
    );
  }

  void logout() {
    state = state.copyWith(isAuthenticated: false, user: null);
  }

  void updateProfile(UserModel updatedUser) {
    state = state.copyWith(
      user: updatedUser,
      latestWeight: updatedUser.currentWeightKg ?? state.latestWeight,
      targetWeight: updatedUser.targetWeightKg ?? state.targetWeight,
    );
  }

  void addWaterGlass([int glasses = 1]) {
    final now = DateTime.now();
    final timeStr = DateFormat('HH:mm').format(now);
    final newCount = (state.waterGlasses + glasses).clamp(0, 30);

    final newTimeline = [
      TimelineActivity(
        id: 'water-${DateTime.now().millisecondsSinceEpoch}',
        type: 'water',
        title: 'Minum Air ($glasses gelas)',
        subtitle: 'Total hari ini: $newCount gelas',
        time: timeStr,
      ),
      ...state.timeline,
    ];

    state = state.copyWith(
      waterGlasses: newCount,
      timeline: newTimeline,
      friendlyInsight: newCount >= state.waterTarget
          ? 'Keren! Target air minum hari ini sudah terpenuhi.'
          : 'Segar! Tetap jaga hidrasi tubuh hari ini.',
    );
  }

  void addMealLog({
    required String mealTime,
    required String foodName,
    required String portion,
    int? calories,
    String? notes,
  }) {
    final now = DateTime.now();
    final timeStr = DateFormat('HH:mm').format(now);

    final newMeal = MealLogItem(
      id: 'meal-${DateTime.now().millisecondsSinceEpoch}',
      mealTime: mealTime,
      foodName: foodName,
      portion: portion,
      estimatedCalories: calories,
      notes: notes,
      loggedAt: now,
    );

    final mealLabel = mealTime == 'breakfast'
        ? 'Sarapan'
        : mealTime == 'lunch'
            ? 'Makan Siang'
            : mealTime == 'dinner'
                ? 'Makan Malam'
                : 'Camilan';

    final newTimeline = [
      TimelineActivity(
        id: newMeal.id,
        type: 'meal',
        title: '$mealLabel: $foodName',
        subtitle: 'Porsi $portion ${calories != null ? '• ~$calories kkal' : ''}',
        time: timeStr,
      ),
      ...state.timeline,
    ];

    state = state.copyWith(
      mealsCount: state.mealsCount + 1,
      mealLogs: [newMeal, ...state.mealLogs],
      timeline: newTimeline,
      friendlyInsight: 'Tercatat. Makan enak tetap bisa jalan bareng progres.',
    );
  }

  void addExerciseLog({
    required String exerciseName,
    required int durationMinutes,
    required String intensity,
    int? caloriesBurned,
    String? notes,
  }) {
    final now = DateTime.now();
    final timeStr = DateFormat('HH:mm').format(now);

    final newExercise = ExerciseLogItem(
      id: 'exercise-${DateTime.now().millisecondsSinceEpoch}',
      exerciseName: exerciseName,
      durationMinutes: durationMinutes,
      intensity: intensity,
      estimatedCaloriesBurned: caloriesBurned,
      notes: notes,
      loggedAt: now,
    );

    final newTimeline = [
      TimelineActivity(
        id: newExercise.id,
        type: 'exercise',
        title: '$exerciseName ($durationMinutes mnt)',
        subtitle: 'Intensitas $intensity ${caloriesBurned != null ? '• ~$caloriesBurned kkal' : ''}',
        time: timeStr,
      ),
      ...state.timeline,
    ];

    state = state.copyWith(
      exerciseMinutes: state.exerciseMinutes + durationMinutes,
      exerciseLogs: [newExercise, ...state.exerciseLogs],
      timeline: newTimeline,
      friendlyInsight: 'Mantap. Gerak sedikit tetap berarti.',
    );
  }

  void addWeightLog({
    required double weightKg,
    String? notes,
  }) {
    final now = DateTime.now();
    final timeStr = DateFormat('HH:mm').format(now);

    final newWeight = WeightLogItem(
      id: 'weight-${DateTime.now().millisecondsSinceEpoch}',
      weightKg: weightKg,
      notes: notes,
      loggedAt: now,
    );

    final newTimeline = [
      TimelineActivity(
        id: newWeight.id,
        type: 'weight',
        title: 'Timbang Berat: ${weightKg.toStringAsFixed(1)} kg',
        subtitle: 'Catatan tersimpan',
        time: timeStr,
      ),
      ...state.timeline,
    ];

    state = state.copyWith(
      latestWeight: weightKg,
      weightLogs: [newWeight, ...state.weightLogs],
      timeline: newTimeline,
      friendlyInsight: 'Berat tercatat. Fokus ke tren mingguan, bukan satu angka hari ini.',
    );
  }
}

final dashboardProvider = StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier();
});
