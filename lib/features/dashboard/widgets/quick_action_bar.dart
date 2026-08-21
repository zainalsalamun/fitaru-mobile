import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class QuickActionBar extends StatelessWidget {
  final VoidCallback onLogMeal;
  final VoidCallback onLogExercise;
  final VoidCallback onLogWeight;
  final VoidCallback onQuickWater;

  const QuickActionBar({
    super.key,
    required this.onLogMeal,
    required this.onLogExercise,
    required this.onLogWeight,
    required this.onQuickWater,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildActionItem(
            icon: Icons.restaurant_rounded,
            label: 'Makan',
            color: AppColors.teal,
            bgColor: AppColors.bgSoftMint,
            onTap: onLogMeal,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildActionItem(
            icon: Icons.fitness_center_rounded,
            label: 'Olahraga',
            color: AppColors.coral,
            bgColor: const Color(0xFFFFF0EC),
            onTap: onLogExercise,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildActionItem(
            icon: Icons.monitor_weight_outlined,
            label: 'Timbang',
            color: AppColors.amber,
            bgColor: const Color(0xFFFEF7EC),
            onTap: onLogWeight,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildActionItem(
            icon: Icons.water_drop_rounded,
            label: '+1 Air',
            color: AppColors.softBlue,
            bgColor: const Color(0xFFEEF7FC),
            onTap: onQuickWater,
          ),
        ),
      ],
    );
  }

  Widget _buildActionItem({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: AppColors.textCharcoal,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
