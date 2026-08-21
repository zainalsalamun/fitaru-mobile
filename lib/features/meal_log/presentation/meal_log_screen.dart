import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/providers/app_state_provider.dart';

class MealLogScreen extends ConsumerStatefulWidget {
  const MealLogScreen({super.key});

  @override
  ConsumerState<MealLogScreen> createState() => _MealLogScreenState();
}

class _MealLogScreenState extends ConsumerState<MealLogScreen> {
  String _selectedMealTime = 'lunch';
  String _selectedPortion = 'medium';
  final _foodNameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isLoading = false;

  final List<Map<String, String>> _mealTimes = [
    {'id': 'breakfast', 'label': 'Sarapan'},
    {'id': 'lunch', 'label': 'Siang'},
    {'id': 'dinner', 'label': 'Malam'},
    {'id': 'snack', 'label': 'Camilan'},
  ];

  final List<Map<String, String>> _portions = [
    {'id': 'small', 'label': 'Kecil', 'desc': 'Setengah porsi biasa'},
    {'id': 'medium', 'label': 'Sedang', 'desc': 'Porsi standar normal'},
    {'id': 'large', 'label': 'Besar', 'desc': 'Porsi ekstra / double'},
  ];

  final List<String> _quickFoodSuggestions = [
    'Nasi Putih + Dada Ayam',
    'Gado-Gado Tanpa Lontong',
    'Oatmeal + Pisang',
    'Soto Ayam Tanpa Nasi',
    'Telur Rebus 2 Butir',
    'Salad Sayur',
  ];

  @override
  void dispose() {
    _foodNameController.dispose();
    _caloriesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onSave() async {
    final foodName = _foodNameController.text.trim();
    if (foodName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama makanan tidak boleh kosong')),
      );
      return;
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 300));

    ref.read(dashboardProvider.notifier).addMealLog(
      mealTime: _selectedMealTime,
      foodName: foodName,
      portion: _selectedPortion,
      calories: int.tryParse(_caloriesController.text),
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tercatat. Makan enak tetap bisa jalan bareng progres.'),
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
        title: Text('Catat Makan', style: AppTypography.cardTitle),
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
              Text('Waktu Makan', style: AppTypography.cardTitle.copyWith(fontSize: 14)),
              const SizedBox(height: 8),
              Row(
                children: _mealTimes.map((item) {
                  final isSelected = _selectedMealTime == item['id'];
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: InkWell(
                        onTap: () => setState(() => _selectedMealTime = item['id']!),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.teal : AppColors.surfaceLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            item['label']!,
                            style: AppTypography.bodySmall.copyWith(
                              color: isSelected ? Colors.white : AppColors.textSlateGray,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              CustomTextField(
                label: 'Nama Makanan / Minuman',
                hint: 'Misal: Nasi Padang Rendang Sayur',
                controller: _foodNameController,
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMutedGray),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _quickFoodSuggestions.map((suggestion) {
                  return InkWell(
                    onTap: () {
                      _foodNameController.text = suggestion;
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.bgSoftMint,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.teal.withOpacity(0.3)),
                      ),
                      child: Text(
                        suggestion,
                        style: AppTypography.caption.copyWith(color: AppColors.deepTeal),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              Text('Ukuran Porsi', style: AppTypography.cardTitle.copyWith(fontSize: 14)),
              const SizedBox(height: 8),
              ..._portions.map((p) {
                final isSelected = _selectedPortion == p['id'];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: InkWell(
                    onTap: () => setState(() => _selectedPortion = p['id']!),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.bgSoftMint : AppColors.bgWhite,
                        border: Border.all(
                          color: isSelected ? AppColors.teal : AppColors.borderSoft,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p['label']!, style: AppTypography.cardTitle.copyWith(fontSize: 14)),
                              Text(p['desc']!, style: AppTypography.caption),
                            ],
                          ),
                          Icon(
                            isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                            color: isSelected ? AppColors.teal : AppColors.borderMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Estimasi Kalori (Opsional)',
                hint: 'Kosongkan bila tidak tahu kalori pastinya',
                controller: _caloriesController,
                keyboardType: TextInputType.number,
                suffixIcon: const Padding(
                  padding: EdgeInsets.all(14.0),
                  child: Text('kkal', style: TextStyle(color: AppColors.textMutedGray)),
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Catatan Tambahan (Opsional)',
                hint: 'Misal: Kuah dipisah, no sugar',
                controller: _notesController,
                maxLines: 2,
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: 'Simpan Catatan Makan',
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
