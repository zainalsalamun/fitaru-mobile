import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/network/supabase_service.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  String _selectedType = 'suggestion';
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isLoading = false;

  final List<Map<String, String>> _feedbackTypes = [
    {'id': 'suggestion', 'label': 'Saran Fitur'},
    {'id': 'bug', 'label': 'Laporan Bug'},
    {'id': 'content_request', 'label': 'Request Tips'},
    {'id': 'other', 'label': 'Lainnya'},
  ];

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _onSubmit() async {
    final subject = _subjectController.text.trim();
    final message = _messageController.text.trim();

    if (subject.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Subjek dan pesan wajib diisi')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final currentUserId = SupabaseService.instance.currentUser?.id;
    await SupabaseService.instance.submitFeedback(
      userId: currentUserId,
      type: _selectedType,
      subject: subject,
      message: message,
    );

    if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Terima kasih! Masukanmu berhasil dikirim ke tim Fitaru.'),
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
        title: Text('Kirim Masukan', style: AppTypography.cardTitle),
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
              Text('Tipe Masukan', style: AppTypography.cardTitle.copyWith(fontSize: 14)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _feedbackTypes.map((type) {
                  final isSelected = _selectedType == type['id'];
                  return ChoiceChip(
                    label: Text(type['label']!),
                    selected: isSelected,
                    onSelected: (val) {
                      if (val) setState(() => _selectedType = type['id']!);
                    },
                    selectedColor: AppColors.teal,
                    backgroundColor: AppColors.bgWhite,
                    labelStyle: AppTypography.caption.copyWith(
                      color: isSelected ? Colors.white : AppColors.textSlateGray,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isSelected ? AppColors.teal : AppColors.borderSoft,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              CustomTextField(
                label: 'Subjek',
                hint: 'Misal: Tambahan opsi database makanan daerah',
                controller: _subjectController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Pesan Detail',
                hint: 'Ceritakan saran atau kendala yang kamu alami...',
                controller: _messageController,
                maxLines: 5,
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: 'Kirim Masukan',
                isLoading: _isLoading,
                onPressed: _onSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
