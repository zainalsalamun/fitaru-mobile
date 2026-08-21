import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class ConsistencyBadge extends StatelessWidget {
  final int score;

  const ConsistencyBadge({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    Color badgeColor;
    Color textColor;
    String label;

    if (score >= 80) {
      badgeColor = AppColors.bgSoftMint;
      textColor = AppColors.deepTeal;
      label = 'Sangat Konsisten 🔥';
    } else if (score >= 50) {
      badgeColor = const Color(0xFFFEF3E2);
      textColor = AppColors.amber;
      label = 'On Track 👍';
    } else {
      badgeColor = AppColors.surfaceLight;
      textColor = AppColors.textSlateGray;
      label = 'Mulai Santai 🌱';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          color: textColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
