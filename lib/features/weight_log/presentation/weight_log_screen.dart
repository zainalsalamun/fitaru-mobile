import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/providers/app_state_provider.dart';

class WeightLogScreen extends ConsumerStatefulWidget {
  const WeightLogScreen({super.key});

  @override
  ConsumerState<WeightLogScreen> createState() => _WeightLogScreenState();
}

class _WeightLogScreenState extends ConsumerState<WeightLogScreen> {
  late final TextEditingController _weightController;
  final _notesController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final currentWeight = ref.read(dashboardProvider).latestWeight;
    _weightController = TextEditingController(text: currentWeight.toStringAsFixed(1));
  }

  @override
  void dispose() {
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onSave() async {
    final weight = double.tryParse(_weightController.text) ?? 0.0;
    if (weight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Angka berat badan harus valid')),
      );
      return;
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 300));

    ref.read(dashboardProvider.notifier).addWeightLog(
      weightKg: weight,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Berat tercatat. Fokus ke tren, bukan satu angka hari ini.'),
          backgroundColor: AppColors.textCharcoal,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dashboardProvider);

    return Scaffold(
      backgroundColor: AppColors.bgWarmOffWhite,
      appBar: AppBar(
        title: Text('Catat Berat Badan', style: AppTypography.cardTitle),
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
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.bgSoftMint,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSoft),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: AppColors.deepTeal),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Waktu terbaik timbang adalah pagi hari setelah bangun & buang air, sebelum sarapan.',
                        style: AppTypography.caption.copyWith(color: AppColors.deepTeal, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Column(
                  children: [
                    Text('Berat Badan Saat Ini', style: AppTypography.cardTitle),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: 160,
                      child: TextField(
                        controller: _weightController,
                        textAlign: TextAlign.center,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: AppTypography.display.copyWith(fontSize: 40, color: AppColors.teal),
                        decoration: const InputDecoration(
                          suffixText: 'kg',
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Target: ${state.targetWeight.toStringAsFixed(1)} kg',
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              CustomTextField(
                label: 'Catatan (Opsional)',
                hint: 'Misal: Timbang setelah bangun tidur',
                controller: _notesController,
                maxLines: 2,
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: 'Simpan Berat Badan',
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
