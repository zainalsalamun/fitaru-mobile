import 'package:go_router/go_router.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/profile_setup/presentation/profile_setup_screen.dart';
import '../../features/main_nav/main_nav_screen.dart';
import '../../features/meal_log/presentation/meal_log_screen.dart';
import '../../features/exercise_log/presentation/exercise_log_screen.dart';
import '../../features/weight_log/presentation/weight_log_screen.dart';
import '../../features/tips/presentation/tip_detail_screen.dart';
import '../../features/feedback/presentation/feedback_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/onboarding',
  routes: [
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/profile-setup',
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>?;
        return ProfileSetupScreen(initialData: data);
      },
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const MainNavScreen(),
    ),
    GoRoute(
      path: '/log-meal',
      builder: (context, state) => const MealLogScreen(),
    ),
    GoRoute(
      path: '/log-exercise',
      builder: (context, state) => const ExerciseLogScreen(),
    ),
    GoRoute(
      path: '/log-weight',
      builder: (context, state) => const WeightLogScreen(),
    ),
    GoRoute(
      path: '/tip-detail',
      builder: (context, state) {
        final article = state.extra as Map<String, dynamic>?;
        return TipDetailScreen(article: article);
      },
    ),
    GoRoute(
      path: '/feedback',
      builder: (context, state) => const FeedbackScreen(),
    ),
  ],
);
