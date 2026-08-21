import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class SupabaseService {
  SupabaseService._();
  static final SupabaseService instance = SupabaseService._();

  static const String supabaseUrl = 'https://jcijyyzfijskcnvtiucr.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImpjaWp5eXpmaWpza2NudnRpdWNyIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3OTU0MzcxOSwiZXhwIjoyMDk1MTE5NzE5fQ.YI7mYhq2dyRh6nbM7kuvlRoxLI2Ck7TsDn1RDPBo21Q';

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
      );
      _isInitialized = true;
    } catch (e) {
      print('Supabase initialization error: $e');
    }
  }

  SupabaseClient? get client {
    if (!_isInitialized) return null;
    return Supabase.instance.client;
  }

  User? get currentUser => client?.auth.currentUser;

  Future<AuthResponse?> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final cl = client;
    if (cl == null) return null;

    final response = await cl.auth.signUp(
      email: email,
      password: password,
      data: {'display_name': displayName},
    );

    if (response.user != null) {
      try {
        // Insert user record into public.users and public.user_profiles
        await cl.from('users').upsert({
          'id': response.user!.id,
          'email': email,
          'status': 'active',
        });

        await cl.from('user_profiles').upsert({
          'user_id': response.user!.id,
          'display_name': displayName,
        });
      } catch (e) {
        print('Error inserting initial profile: $e');
      }
    }

    return response;
  }

  Future<AuthResponse?> signIn({
    required String email,
    required String password,
  }) async {
    final cl = client;
    if (cl == null) return null;

    return await cl.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await client?.auth.signOut();
  }

  Future<UserModel?> getUserProfile(String userId) async {
    final cl = client;
    if (cl == null) return null;

    try {
      final res = await cl
          .from('user_profiles')
          .select('*')
          .eq('user_id', userId)
          .maybeSingle();

      if (res != null) {
        return UserModel(
          id: userId,
          email: currentUser?.email ?? '',
          displayName: res['display_name'] ?? 'User',
          gender: res['gender'],
          heightCm: (res['height_cm'] as num?)?.toDouble(),
          currentWeightKg: (res['current_weight_kg'] as num?)?.toDouble(),
          targetWeightKg: (res['target_weight_kg'] as num?)?.toDouble(),
          goal: res['goal'] ?? 'healthier',
          dietStyle: res['diet_style'] ?? 'relaxed',
          activityLevel: res['activity_level'] ?? 'light',
        );
      }
    } catch (e) {
      print('Error fetching user profile: $e');
    }
    return null;
  }

  Future<void> saveUserProfile(UserModel user) async {
    final cl = client;
    if (cl == null) return;

    try {
      await cl.from('user_profiles').upsert({
        'user_id': user.id,
        'display_name': user.displayName,
        'gender': user.gender,
        'height_cm': user.heightCm,
        'current_weight_kg': user.currentWeightKg,
        'target_weight_kg': user.targetWeightKg,
        'goal': user.goal,
        'diet_style': user.dietStyle,
        'activity_level': user.activityLevel,
      });
    } catch (e) {
      print('Error updating user profile: $e');
    }
  }

  Future<void> insertMealLog({
    required String userId,
    required String mealTime,
    required String foodName,
    required String portion,
    int? calories,
    String? notes,
  }) async {
    final cl = client;
    if (cl == null) return;

    try {
      await cl.from('meal_logs').insert({
        'user_id': userId,
        'meal_time': mealTime,
        'food_name': foodName,
        'portion': portion,
        'estimated_calories': calories,
        'notes': notes,
      });
    } catch (e) {
      print('Error inserting meal log to Supabase: $e');
    }
  }
}
