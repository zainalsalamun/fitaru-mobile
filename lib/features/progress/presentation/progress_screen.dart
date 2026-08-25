import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/providers/app_state_provider.dart';
import '../../../core/network/supabase_service.dart';
import '../../../core/models/tracking_models.dart';

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  int _selectedTab = 0; // 0: Grafik Tren, 1: Galeri Foto Progres
  List<BodyProgressPhotoItem> _progressPhotos = [];
  bool _isLoadingPhotos = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadProgressPhotos();
  }

  Future<void> _loadProgressPhotos() async {
    final user = ref.read(dashboardProvider).user;
    if (user != null) {
      setState(() => _isLoadingPhotos = true);
      final photos = await SupabaseService.instance.fetchBodyProgressPhotos(user.id);
      if (mounted) {
        setState(() {
          _progressPhotos = photos;
          _isLoadingPhotos = false;
        });
      }
    }
  }

  Future<void> _addNewProgressPhoto(ImageSource source) async {
    final user = ref.read(dashboardProvider).user;
    if (user == null) return;

    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 80,
      );

      if (picked != null) {
        final bytes = await picked.readAsBytes();
        final fileName = 'progress/${user.id}/${DateTime.now().millisecondsSinceEpoch}.jpg';
        
        final photoUrl = await SupabaseService.instance.uploadImageBytes(
          path: fileName,
          bytes: bytes,
          contentType: 'image/jpeg',
        );

        if (photoUrl != null) {
          final currentWeight = ref.read(dashboardProvider).latestWeight;
          await SupabaseService.instance.insertBodyProgressPhoto(
            userId: user.id,
            photoUrl: photoUrl,
            weightKg: currentWeight,
            note: 'Foto progres tubuh',
          );

          await _loadProgressPhotos();

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Foto progres berhasil disimpan secara privat.'),
                backgroundColor: AppColors.textCharcoal,
              ),
            );
          }
        }
      }
    } catch (e) {
      print('Error uploading progress photo: $e');
    }
  }

  void _showAddPhotoSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: AppColors.bgWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Tambah Foto Progres Tubuh', style: AppTypography.cardTitle),
              const SizedBox(height: 8),
              Text(
                'Dokumentasikan perubahan bentuk tubuhmu secara berkala dan privat.',
                style: AppTypography.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded, color: AppColors.teal),
                title: const Text('Buka Kamera'),
                onTap: () {
                  Navigator.pop(context);
                  _addNewProgressPhoto(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded, color: AppColors.teal),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.pop(context);
                  _addNewProgressPhoto(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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

              // Segmented Tab
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _selectedTab = 0),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _selectedTab == 0 ? AppColors.bgWhite : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: _selectedTab == 0
                                ? [const BoxShadow(color: Color(0x10000000), blurRadius: 4, offset: Offset(0, 2))]
                                : null,
                          ),
                          child: Text(
                            'Grafik Tren',
                            style: AppTypography.bodySmall.copyWith(
                              fontWeight: _selectedTab == 0 ? FontWeight.bold : FontWeight.normal,
                              color: _selectedTab == 0 ? AppColors.deepTeal : AppColors.textSlateGray,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _selectedTab = 1),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _selectedTab == 1 ? AppColors.bgWhite : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: _selectedTab == 1
                                ? [const BoxShadow(color: Color(0x10000000), blurRadius: 4, offset: Offset(0, 2))]
                                : null,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.photo_library_outlined, size: 16, color: AppColors.teal),
                              const SizedBox(width: 6),
                              Text(
                                'Foto Progres',
                                style: AppTypography.bodySmall.copyWith(
                                  fontWeight: _selectedTab == 1 ? FontWeight.bold : FontWeight.normal,
                                  color: _selectedTab == 1 ? AppColors.deepTeal : AppColors.textSlateGray,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              if (_selectedTab == 0) ...[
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
                                spots: state.weightLogs.isNotEmpty
                                    ? state.weightLogs.reversed.toList().asMap().entries.map((e) {
                                        return FlSpot(e.key.toDouble(), e.value.weightKg);
                                      }).toList()
                                    : const [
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
              ] else ...[
                // Photo Progress Gallery Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Dokumentasi Progres', style: AppTypography.sectionTitle),
                    TextButton.icon(
                      onPressed: _showAddPhotoSheet,
                      icon: const Icon(Icons.add_a_photo_outlined, size: 18, color: AppColors.teal),
                      label: Text('Tambah Foto', style: AppTypography.caption.copyWith(color: AppColors.teal, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (_isLoadingPhotos) ...[
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: CircularProgressIndicator(color: AppColors.teal),
                    ),
                  ),
                ] else if (_progressPhotos.isEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(32),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.bgWhite,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.borderSoft),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.photo_library_outlined, size: 48, color: AppColors.textMutedGray),
                        const SizedBox(height: 12),
                        Text('Belum ada foto progres', style: AppTypography.cardTitle.copyWith(color: AppColors.textSlateGray)),
                        const SizedBox(height: 4),
                        Text(
                          'Ambil foto tubuh sesekali untuk melihat perubahan bentuk secara nyata.',
                          style: AppTypography.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        CustomButton(
                          text: 'Ambil Foto Pertama',
                          onPressed: _showAddPhotoSheet,
                          width: 200,
                          height: 44,
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: _progressPhotos.length,
                    itemBuilder: (context, index) {
                      final item = _progressPhotos[index];
                      final dateFormat = DateFormat('dd MMM yyyy');
                      return Container(
                        decoration: BoxDecoration(
                          color: AppColors.bgWhite,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderSoft),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                child: Image.network(
                                  item.photoUrl,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    color: AppColors.surfaceLight,
                                    alignment: Alignment.center,
                                    child: const Icon(Icons.broken_image_outlined, color: AppColors.textMutedGray),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(10.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    dateFormat.format(item.loggedAt),
                                    style: AppTypography.caption.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  if (item.weightKg != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      '${item.weightKg!.toStringAsFixed(1)} kg',
                                      style: AppTypography.caption.copyWith(color: AppColors.teal, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ],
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
