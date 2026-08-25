import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/models/tracking_models.dart';

class DailyTimelineWidget extends StatelessWidget {
  final List<TimelineActivity> activities;

  const DailyTimelineWidget({super.key, required this.activities});

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.bgWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderSoft),
        ),
        child: Column(
          children: [
            const Icon(Icons.wb_sunny_outlined, size: 40, color: AppColors.textMutedGray),
            const SizedBox(height: 12),
            Text(
              'Belum ada catatan hari ini',
              style: AppTypography.cardTitle.copyWith(color: AppColors.textSlateGray),
            ),
            const SizedBox(height: 4),
            Text(
              'Mulai dari satu catatan kecil di atas.',
              style: AppTypography.bodySmall,
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.bgWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: activities.length,
        separatorBuilder: (_, __) => const Divider(height: 16, color: AppColors.borderSoft),
        itemBuilder: (context, index) {
          final item = activities[index];
          IconData icon;
          Color iconColor;
          Color bgColor;

          switch (item.type) {
            case 'meal':
              icon = Icons.restaurant_rounded;
              iconColor = AppColors.teal;
              bgColor = AppColors.bgSoftMint;
              break;
            case 'exercise':
              icon = Icons.directions_run_rounded;
              iconColor = AppColors.coral;
              bgColor = const Color(0xFFFFF0EC);
              break;
            case 'weight':
              icon = Icons.monitor_weight_outlined;
              iconColor = AppColors.amber;
              bgColor = const Color(0xFFFEF7EC);
              break;
            default:
              icon = Icons.water_drop_rounded;
              iconColor = AppColors.softBlue;
              bgColor = const Color(0xFFEEF7FC);
          }

          return Row(
            children: [
              if (item.photoUrl != null && item.photoUrl!.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    item.photoUrl!,
                    width: 42,
                    height: 42,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, color: iconColor, size: 20),
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: AppTypography.cardTitle.copyWith(fontSize: 14)),
                    if (item.subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(item.subtitle!, style: AppTypography.bodySmall.copyWith(fontSize: 12)),
                    ],
                  ],
                ),
              ),
              Text(
                item.time,
                style: AppTypography.caption.copyWith(color: AppColors.textMutedGray),
              ),
            ],
          );
        },
      ),
    );
  }
}
