import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/providers/app_state_provider.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardProvider);
    final weightDiff = (state.startWeight - state.latestWeight);

    return Scaffold(
      backgroundColor: AppColors.bgWarmOffWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Progress & Tren', style: AppTypography.pageTitle),
              const SizedBox(height: 4),
              Text(
                'Fokus pada konsistensi kebiasaan dan tren jangka panjang.',
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: 20),

              // Weight Progress Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.bgWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderSoft),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Perubahan Berat', style: AppTypography.caption),
                            const SizedBox(height: 4),
                            Text(
                              '${weightDiff >= 0 ? '-' : '+'}${weightDiff.abs().toStringAsFixed(1)} kg',
                              style: AppTypography.display.copyWith(
                                fontSize: 26,
                                color: AppColors.teal,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.bgSoftMint,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Target: ${state.targetWeight.toStringAsFixed(0)} kg',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.deepTeal,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Line Chart
                    SizedBox(
                      height: 180,
                      child: LineChart(
                        LineChartData(
                          gridData: const FlGridData(show: false),
                          titlesData: FlTitlesData(
                            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
                                  if (value.toInt() >= 0 && value.toInt() < days.length) {
                                    return Text(days[value.toInt()], style: AppTypography.caption);
                                  }
                                  return const Text('');
                                },
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: const [
                                FlSpot(0, 72.0),
                                FlSpot(1, 71.6),
                                FlSpot(2, 71.2),
                                FlSpot(3, 70.8),
                                FlSpot(4, 70.0),
                                FlSpot(5, 69.2),
                                FlSpot(6, 68.5),
                              ],
                              isCurved: true,
                              color: AppColors.teal,
                              barWidth: 3,
                              isStrokeCapRound: true,
                              dotData: const FlDotData(show: true),
                              belowBarData: BarAreaData(
                                show: true,
                                color: AppColors.teal.withOpacity(0.12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Consistency & Habits Section
              Text('Kebiasaan Minggu Ini', style: AppTypography.sectionTitle),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildMetricTile(
                      icon: Icons.calendar_today_rounded,
                      iconColor: AppColors.teal,
                      title: 'Hari Konsisten',
                      value: '5 / 7 hari',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMetricTile(
                      icon: Icons.fitness_center_rounded,
                      iconColor: AppColors.coral,
                      title: 'Sesi Olahraga',
                      value: '${state.exerciseTargetWeekly} sesi',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Weekly friendly reflection
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF7EC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.amber.withOpacity(0.3)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.star_rounded, color: AppColors.amber, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Refleksi Mingguan', style: AppTypography.cardTitle.copyWith(fontSize: 15)),
                          const SizedBox(height: 4),
                          Text(
                            'Minggu ini kamu konsisten mencatat makan dan minum air putih. Untuk olahraga, jaga ritme 2-3 kali seminggu tanpa perlu dipaksakan.',
                            style: AppTypography.bodySmall.copyWith(height: 1.4),
                          ),
                        ],
                      ),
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

  Widget _buildMetricTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(height: 12),
          Text(value, style: AppTypography.sectionTitle.copyWith(fontSize: 18)),
          const SizedBox(height: 2),
          Text(title, style: AppTypography.caption),
        ],
      ),
    );
  }
}
