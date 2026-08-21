import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/providers/app_state_provider.dart';
import '../../../core/widgets/stat_card.dart';
import '../widgets/hero_consistency_card.dart';
import '../widgets/quick_action_bar.dart';
import '../widgets/daily_timeline_widget.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardProvider);
    final notifier = ref.read(dashboardProvider.notifier);
    final user = state.user;

    return Scaffold(
      backgroundColor: AppColors.bgWarmOffWhite,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 400));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Halo, ${user?.displayName ?? 'Teman Fitaru'} 👋',
                          style: AppTypography.pageTitle.copyWith(fontSize: 22),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Diet santai, progres tetap jalan.',
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () => context.push('/profile'),
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.bgSoftMint,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.borderSoft),
                        ),
                        child: const Icon(Icons.person_outline_rounded, color: AppColors.deepTeal),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Hero consistency card
                HeroConsistencyCard(
                  score: state.consistencyScore,
                  activeHabits: (state.mealsCount > 0 ? 1 : 0) +
                      (state.waterGlasses >= 4 ? 1 : 0) +
                      (state.exerciseMinutes > 0 ? 1 : 0) +
                      (state.weightLogs.isNotEmpty ? 1 : 0),
                  insight: state.friendlyInsight,
                ),
                const SizedBox(height: 24),

                // Quick Actions
                Text('Catat Cepat', style: AppTypography.sectionTitle),
                const SizedBox(height: 12),
                QuickActionBar(
                  onLogMeal: () => context.push('/log-meal'),
                  onLogExercise: () => context.push('/log-exercise'),
                  onLogWeight: () => context.push('/log-weight'),
                  onQuickWater: () {
                    notifier.addWaterGlass(1);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Segar! 1 gelas air tercatat.'),
                        duration: Duration(seconds: 2),
                        backgroundColor: AppColors.textCharcoal,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),

                // Daily summary stats grid
                Text('Ringkasan Hari Ini', style: AppTypography.sectionTitle),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: 'Air Minum',
                        value: '${state.waterGlasses}/${state.waterTarget} gls',
                        subtitle: '${((state.waterGlasses / state.waterTarget) * 100).toInt()}%',
                        icon: Icons.water_drop_rounded,
                        iconColor: AppColors.softBlue,
                        iconBgColor: const Color(0xFFEEF7FC),
                        onTap: () => notifier.addWaterGlass(1),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        title: 'Makan Tercatat',
                        value: '${state.mealsCount} kali',
                        subtitle: 'Porsi aman',
                        icon: Icons.restaurant_rounded,
                        iconColor: AppColors.teal,
                        iconBgColor: AppColors.bgSoftMint,
                        onTap: () => context.push('/log-meal'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: 'Olahraga',
                        value: '${state.exerciseMinutes} mnt',
                        subtitle: 'Aktif hari ini',
                        icon: Icons.directions_run_rounded,
                        iconColor: AppColors.coral,
                        iconBgColor: const Color(0xFFFFF0EC),
                        onTap: () => context.push('/log-exercise'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        title: 'Berat Terkini',
                        value: '${state.latestWeight.toStringAsFixed(1)} kg',
                        subtitle: 'Target: ${state.targetWeight.toStringAsFixed(0)} kg',
                        icon: Icons.monitor_weight_outlined,
                        iconColor: AppColors.amber,
                        iconBgColor: const Color(0xFFFEF7EC),
                        onTap: () => context.push('/log-weight'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Timeline
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Timeline Hari Ini', style: AppTypography.sectionTitle),
                    Text('${state.timeline.length} aktivitas', style: AppTypography.caption),
                  ],
                ),
                const SizedBox(height: 12),
                DailyTimelineWidget(activities: state.timeline),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
