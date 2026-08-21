import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/providers/app_state_provider.dart';

class ExerciseLogScreen extends ConsumerStatefulWidget {
  const ExerciseLogScreen({super.key});

  @override
  ConsumerState<ExerciseLogScreen> createState() => _ExerciseLogScreenState();
}

class _ExerciseLogScreenState extends ConsumerState<ExerciseLogScreen> {
  final _nameController = TextEditingController(text: 'Jalan Kaki');
  final _durationController = TextEditingController(text: '20');
  final _caloriesController = TextEditingController();
  final _notesController = TextEditingController();
  String _selectedIntensity = 'light';
  bool _isLoading = false;

  final List<String> _exerciseQuickList = [
    'Jalan Kaki',
    'Jogging Santai',
    'Bersepeda',
    'Senam / Zumba',
    'Berenang',
    'Angkat Beban / Gym',
    'Yoga / Stretching',
  ];

  final List<Map<String, String>> _intensities = [
    {'id': 'light', 'label': 'Ringan', 'desc': 'Napas teratur, masih bisa ngobrol santai'},
    {'id': 'medium', 'label': 'Sedang', 'desc': 'Detak jantung naik, sedikit berkeringat'},
    {'id': 'heavy', 'label': 'Berat', 'desc': 'Keringat deras, ngos-ngosan tinggi'},
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _durationController.dispose();
    _caloriesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onSave() async {
    final name = _nameController.text.trim();
    final duration = int.tryParse(_durationController.text) ?? 0;

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama olahraga tidak boleh kosong')),
      );
      return;
    }

    if (duration <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Durasi olahraga harus lebih dari 0 menit')),
      );
      return;
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 300));

    ref.read(dashboardProvider.notifier).addExerciseLog(
      exerciseName: name,
      durationMinutes: duration,
      intensity: _selectedIntensity,
      caloriesBurned: int.tryParse(_caloriesController.text),
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mantap. Gerak sedikit tetap berarti.'),
          backgroundColor: AppColors.textCharcoal,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgWarmOffWhite,
      appBar: AppBar(
        title: Text('Catat Olahraga', style: AppTypography.cardTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(
                label: 'Jenis Olahraga / Aktivitas',
                hint: 'Misal: Jalan sore keliling komplek',
                controller: _nameController,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _exerciseQuickList.map((exercise) {
                  return InkWell(
                    onTap: () => setState(() => _nameController.text = exercise),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0EC),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.coral.withOpacity(0.3)),
                      ),
                      child: Text(
                        exercise,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.coral,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              CustomTextField(
                label: 'Durasi (Menit)',
                hint: '20',
                controller: _durationController,
                keyboardType: TextInputType.number,
                suffixIcon: const Padding(
                  padding: EdgeInsets.all(14.0),
                  child: Text('menit', style: TextStyle(color: AppColors.textMutedGray)),
                ),
              ),
              const SizedBox(height: 24),
              Text('Tingkat Intensitas', style: AppTypography.cardTitle.copyWith(fontSize: 14)),
              const SizedBox(height: 8),
              ..._intensities.map((item) {
                final isSelected = _selectedIntensity == item['id'];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: InkWell(
                    onTap: () => setState(() => _selectedIntensity = item['id']!),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFFFFF0EC) : AppColors.bgWhite,
                        border: Border.all(
                          color: isSelected ? AppColors.coral : AppColors.borderSoft,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['label']!, style: AppTypography.cardTitle.copyWith(fontSize: 14)),
                              Text(item['desc']!, style: AppTypography.caption),
                            ],
                          ),
                          Icon(
                            isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                            color: isSelected ? AppColors.coral : AppColors.borderMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Estimasi Kalori Terbakar (Opsional)',
                hint: 'Bisa dikosongkan',
                controller: _caloriesController,
                keyboardType: TextInputType.number,
                suffixIcon: const Padding(
                  padding: EdgeInsets.all(14.0),
                  child: Text('kkal', style: TextStyle(color: AppColors.textMutedGray)),
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Catatan (Opsional)',
                hint: 'Misal: 3.500 langkah di smartwatch',
                controller: _notesController,
                maxLines: 2,
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: 'Simpan Catatan Olahraga',
                isLoading: _isLoading,
                onPressed: _onSave,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
