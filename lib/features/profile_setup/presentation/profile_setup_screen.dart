import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/models/user_model.dart';
import '../../../core/providers/app_state_provider.dart';
import '../../../core/network/supabase_service.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? initialData;

  const ProfileSetupScreen({super.key, this.initialData});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  int _currentStep = 0;

  // Form states
  late final TextEditingController _nameController;
  final _heightController = TextEditingController(text: '170');
  final _weightController = TextEditingController(text: '70');
  final _targetWeightController = TextEditingController(text: '65');
  String _selectedGender = 'male';
  String _selectedGoal = 'lose_weight';
  String _selectedDietStyle = 'relaxed';
  int _waterTarget = 8;
  int _exerciseTargetWeekly = 3;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialData?['name'] as String? ?? 'Alex',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _targetWeightController.dispose();
    super.dispose();
  }

  void _onFinish() async {
    final userId = widget.initialData?['id'] as String? ?? 'user-${DateTime.now().millisecondsSinceEpoch}';
    final user = UserModel(
      id: userId,
      email: widget.initialData?['email'] as String? ?? 'user@fitaru.app',
      displayName: _nameController.text.trim(),
      gender: _selectedGender,
      heightCm: double.tryParse(_heightController.text) ?? 170,
      currentWeightKg: double.tryParse(_weightController.text) ?? 70,
      targetWeightKg: double.tryParse(_targetWeightController.text) ?? 65,
      goal: _selectedGoal,
      dietStyle: _selectedDietStyle,
    );

    // Save profile to Supabase database
    await SupabaseService.instance.saveUserProfile(user);

    if (mounted) {
      ref.read(dashboardProvider.notifier).updateProfile(user);
      ref.read(dashboardProvider.notifier).loginWithUser(user);
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgWarmOffWhite,
      appBar: AppBar(
        title: Text('Setup Profil (${_currentStep + 1}/3)', style: AppTypography.cardTitle),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (_currentStep + 1) / 3,
              backgroundColor: AppColors.borderSoft,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.teal),
              minHeight: 4,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: _buildCurrentStep(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                children: [
                  if (_currentStep > 0) ...[
                    Expanded(
                      flex: 1,
                      child: CustomButton(
                        text: 'Kembali',
                        variant: ButtonVariant.secondary,
                        onPressed: () => setState(() => _currentStep--),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: CustomButton(
                      text: _currentStep == 2 ? 'Mulai Pakai Fitaru' : 'Lanjut',
                      onPressed: () {
                        if (_currentStep < 2) {
                          setState(() => _currentStep++);
                        } else {
                          _onFinish();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildStep1Fisik();
      case 1:
        return _buildStep2Tujuan();
      case 2:
        return _buildStep3Target();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStep1Fisik() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Kenalan Dulu, Yuk!', style: AppTypography.pageTitle),
        const SizedBox(height: 8),
        Text(
          'Informasi ini dipakai untuk menghitung estimasi kebutuhan harianmu secara realistis.',
          style: AppTypography.bodySmall,
        ),
        const SizedBox(height: 24),
        CustomTextField(
          label: 'Nama Panggilan',
          controller: _nameController,
        ),
        const SizedBox(height: 20),
        Text('Jenis Kelamin', style: AppTypography.cardTitle.copyWith(fontSize: 14)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildSelectionChip(
                label: 'Laki-laki',
                isSelected: _selectedGender == 'male',
                onTap: () => setState(() => _selectedGender = 'male'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSelectionChip(
                label: 'Perempuan',
                isSelected: _selectedGender == 'female',
                onTap: () => setState(() => _selectedGender = 'female'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                label: 'Tinggi (cm)',
                controller: _heightController,
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomTextField(
                label: 'Berat Saat Ini (kg)',
                controller: _weightController,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        CustomTextField(
          label: 'Target Berat Badan (kg)',
          controller: _targetWeightController,
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }

  Widget _buildStep2Tujuan() {
    final goals = [
      {'id': 'lose_weight', 'title': 'Turunkan Berat Badan', 'desc': 'Secara bertahap tanpa tersiksa'},
      {'id': 'maintain_weight', 'title': 'Jaga Berat Badan', 'desc': 'Pertahankan gaya hidup seimbang'},
      {'id': 'healthier', 'title': 'Lebih Bugar & Sehat', 'desc': 'Fokus pada energi dan hidrasi'},
    ];

    final styles = [
      {'id': 'relaxed', 'title': 'Diet Santai (Paling Disukai)', 'desc': 'Makan bebas porsi terkontrol, minim pantangan'},
      {'id': 'calorie_deficit', 'title': 'Defisit Kalori Terukur', 'desc': 'Mencatat kalori makanan harian'},
      {'id': 'low_sugar', 'title': 'Kurangi Gula & Gorengan', 'desc': 'Fokus perbaiki kualitas makanan'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tujuan & Gaya Dietmu', style: AppTypography.pageTitle),
        const SizedBox(height: 8),
        Text('Pilih yang paling cocok dengan ritme hidupmu.', style: AppTypography.bodySmall),
        const SizedBox(height: 24),
        Text('Tujuan Utama', style: AppTypography.cardTitle.copyWith(fontSize: 14)),
        const SizedBox(height: 8),
        ...goals.map((g) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _buildCardChoice(
            title: g['title']!,
            desc: g['desc']!,
            isSelected: _selectedGoal == g['id'],
            onTap: () => setState(() => _selectedGoal = g['id']!),
          ),
        )),
        const SizedBox(height: 20),
        Text('Gaya Diet', style: AppTypography.cardTitle.copyWith(fontSize: 14)),
        const SizedBox(height: 8),
        ...styles.map((s) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _buildCardChoice(
            title: s['title']!,
            desc: s['desc']!,
            isSelected: _selectedDietStyle == s['id'],
            onTap: () => setState(() => _selectedDietStyle = s['id']!),
          ),
        )),
      ],
    );
  }

  Widget _buildStep3Target() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Target Harian Santai', style: AppTypography.pageTitle),
        const SizedBox(height: 8),
        Text(
          'Target awal yang mudah dicapai agar kebiasaan sehat terbentuk dengan nyaman.',
          style: AppTypography.bodySmall,
        ),
        const SizedBox(height: 28),
        _buildStepperRow(
          title: 'Target Air Minum',
          subtitle: 'Rekomendasi 8 gelas (2 liter) per hari',
          value: '$_waterTarget Gelas',
          onMinus: () {
            if (_waterTarget > 4) setState(() => _waterTarget--);
          },
          onPlus: () {
            if (_waterTarget < 16) setState(() => _waterTarget++);
          },
        ),
        const Divider(height: 40, color: AppColors.borderSoft),
        _buildStepperRow(
          title: 'Target Olahraga Mingguan',
          subtitle: 'Cukup 15-30 menit per sesi gerak aktif',
          value: '$_exerciseTargetWeekly Hari / mgg',
          onMinus: () {
            if (_exerciseTargetWeekly > 1) setState(() => _exerciseTargetWeekly--);
          },
          onPlus: () {
            if (_exerciseTargetWeekly < 7) setState(() => _exerciseTargetWeekly++);
          },
        ),
      ],
    );
  }

  Widget _buildSelectionChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.bgSoftMint : AppColors.bgWhite,
          border: Border.all(
            color: isSelected ? AppColors.teal : AppColors.borderSoft,
            width: isSelected ? 1.5 : 1.0,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: AppTypography.body.copyWith(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? AppColors.deepTeal : AppColors.textCharcoal,
          ),
        ),
      ),
    );
  }

  Widget _buildCardChoice({
    required String title,
    required String desc,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.bgSoftMint : AppColors.bgWhite,
          border: Border.all(
            color: isSelected ? AppColors.teal : AppColors.borderSoft,
            width: isSelected ? 1.5 : 1.0,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.cardTitle.copyWith(
                      color: isSelected ? AppColors.deepTeal : AppColors.textCharcoal,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(desc, style: AppTypography.bodySmall),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              color: isSelected ? AppColors.teal : AppColors.borderMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepperRow({
    required String title,
    required String subtitle,
    required String value,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTypography.sectionTitle),
        const SizedBox(height: 4),
        Text(subtitle, style: AppTypography.bodySmall),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton.filled(
              onPressed: onMinus,
              icon: const Icon(Icons.remove_rounded),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.bgSoftMint,
                foregroundColor: AppColors.deepTeal,
              ),
            ),
            Text(value, style: AppTypography.display.copyWith(fontSize: 22)),
            IconButton.filled(
              onPressed: onPlus,
              icon: const Icon(Icons.add_rounded),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.teal,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
