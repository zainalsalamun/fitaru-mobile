import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/providers/app_state_provider.dart';
import '../../../core/services/notification_service.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardProvider);
    final user = state.user;

    return Scaffold(
      backgroundColor: AppColors.bgWarmOffWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Profil & Pengaturan', style: AppTypography.pageTitle),
              const SizedBox(height: 20),

              // User Info Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.bgWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderSoft),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: const BoxDecoration(
                        color: AppColors.bgSoftMint,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person, size: 36, color: AppColors.deepTeal),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user?.displayName ?? 'Alex', style: AppTypography.sectionTitle),
                          const SizedBox(height: 2),
                          Text(user?.email ?? 'alex@fitaru.app', style: AppTypography.bodySmall),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.bgSoftMint,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Gaya: Diet Santai',
                              style: AppTypography.caption.copyWith(color: AppColors.deepTeal),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Targets Section
              Text('Target Harianmu', style: AppTypography.sectionTitle),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.bgWhite,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSoft),
                ),
                child: Column(
                  children: [
                    _buildSettingsRow(
                      icon: Icons.water_drop_outlined,
                      iconColor: AppColors.softBlue,
                      title: 'Target Air Minum',
                      value: '${state.waterTarget} Gelas',
                    ),
                    const Divider(height: 1, color: AppColors.borderSoft),
                    _buildSettingsRow(
                      icon: Icons.directions_run_rounded,
                      iconColor: AppColors.coral,
                      title: 'Target Olahraga',
                      value: '${state.exerciseTargetWeekly}x per minggu',
                    ),
                    const Divider(height: 1, color: AppColors.borderSoft),
                    _buildSettingsRow(
                      icon: Icons.monitor_weight_outlined,
                      iconColor: AppColors.amber,
                      title: 'Target Berat Badan',
                      value: '${state.targetWeight.toStringAsFixed(1)} kg',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // General Options
              Text('Lainnya', style: AppTypography.sectionTitle),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.bgWhite,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSoft),
                ),
                child: Column(
                  children: [
                    _buildNavRow(
                      icon: Icons.notifications_active_outlined,
                      title: 'Pengaturan Pengingat Santai',
                      onTap: () => _showReminderSettingsModal(context),
                    ),
                    const Divider(height: 1, color: AppColors.borderSoft),
                    _buildNavRow(
                      icon: Icons.feedback_outlined,
                      title: 'Kirim Masukan & Saran',
                      onTap: () => context.push('/feedback'),
                    ),
                    const Divider(height: 1, color: AppColors.borderSoft),
                    _buildNavRow(
                      icon: Icons.help_outline_rounded,
                      title: 'Tentang Fitaru',
                      onTap: () {
                        showAboutDialog(
                          context: context,
                          applicationName: 'Fitaru',
                          applicationVersion: '1.0.0 (MVP)',
                          applicationLegalese: '© 2026 Naltech Fitaru',
                        );
                      },
                    ),
                    const Divider(height: 1, color: AppColors.borderSoft),
                    _buildNavRow(
                      icon: Icons.logout_rounded,
                      title: 'Keluar',
                      iconColor: AppColors.error,
                      textColor: AppColors.error,
                      onTap: () {
                        ref.read(dashboardProvider.notifier).logout();
                        context.go('/login');
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(width: 14),
          Expanded(child: Text(title, style: AppTypography.body)),
          Text(value, style: AppTypography.cardTitle.copyWith(fontSize: 14, color: AppColors.deepTeal)),
        ],
      ),
    );
  }

  Widget _buildNavRow({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
    Color? textColor,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        child: Row(
          children: [
            Icon(icon, color: iconColor ?? AppColors.textSlateGray, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: AppTypography.body.copyWith(
                  color: textColor ?? AppColors.textCharcoal,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.textMutedGray),
          ],
        ),
      ),
    );
  }

  void _showReminderSettingsModal(BuildContext context) {
    bool waterReminder = true;
    bool mealReminder = true;
    bool weighInReminder = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppColors.bgWhite,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Pengingat Santai', style: AppTypography.cardTitle.copyWith(fontSize: 18)),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: AppColors.textMutedGray),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pengingat ramah untuk membantumu membangun kebiasaan tanpa paksaan.',
                    style: AppTypography.bodySmall,
                  ),
                  const SizedBox(height: 20),

                  // Water reminder switch
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppColors.teal,
                    secondary: const Icon(Icons.water_drop_outlined, color: AppColors.softBlue),
                    title: const Text('Pengingat Minum Air'),
                    subtitle: const Text('Pengingat hidrasi berkala setiap 2-3 jam'),
                    value: waterReminder,
                    onChanged: (val) {
                      setModalState(() => waterReminder = val);
                      NotificationService.instance.setWaterReminders(val);
                    },
                  ),
                  const Divider(height: 16, color: AppColors.borderSoft),

                  // Meal reminder switch
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppColors.teal,
                    secondary: const Icon(Icons.restaurant_outlined, color: AppColors.teal),
                    title: const Text('Pengingat Jadwal Makan'),
                    subtitle: const Text('Sarapan (07:30), Siang (12:30), Malam (19:00)'),
                    value: mealReminder,
                    onChanged: (val) {
                      setModalState(() => mealReminder = val);
                      NotificationService.instance.setMealReminders(val);
                    },
                  ),
                  const Divider(height: 16, color: AppColors.borderSoft),

                  // Weigh-in reminder switch
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppColors.teal,
                    secondary: const Icon(Icons.monitor_weight_outlined, color: AppColors.amber),
                    title: const Text('Pengingat Hari Timbang'),
                    subtitle: const Text('Senin & Kamis pagi untuk cek tren berat'),
                    value: weighInReminder,
                    onChanged: (val) {
                      setModalState(() => weighInReminder = val);
                      NotificationService.instance.setWeighInReminders(val);
                    },
                  ),
                  const SizedBox(height: 24),

                  // Test notification button
                  OutlinedButton.icon(
                    onPressed: () async {
                      await NotificationService.instance.showNotification(
                        id: 999,
                        title: 'Tes Pengingat Fitaru 🌿',
                        body: 'Notifikasi pengingat santai berhasil diaktifkan di perangkatmu!',
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Notifikasi tes berhasil dikirim.'),
                            backgroundColor: AppColors.textCharcoal,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.notifications_active_outlined, size: 20),
                    label: const Text('Kirim Notifikasi Tes Sekarang'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.deepTeal,
                      side: const BorderSide(color: AppColors.teal),
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
