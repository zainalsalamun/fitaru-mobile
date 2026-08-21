import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class TipDetailScreen extends StatelessWidget {
  final Map<String, dynamic>? article;

  const TipDetailScreen({super.key, this.article});

  @override
  Widget build(BuildContext context) {
    final title = article?['title'] as String? ?? 'Panduan Diet Santai Fitaru';
    final readTime = article?['readTime'] as String? ?? '3 menit';

    return Scaffold(
      backgroundColor: AppColors.bgWarmOffWhite,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border_rounded),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Artikel tersimpan')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.bgSoftMint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('Diet Santai', style: AppTypography.caption.copyWith(color: AppColors.deepTeal, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 12),
              Text(title, style: AppTypography.pageTitle.copyWith(fontSize: 22)),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.access_time_rounded, size: 14, color: AppColors.textMutedGray),
                  const SizedBox(width: 4),
                  Text('Waktu baca: $readTime', style: AppTypography.caption),
                  const SizedBox(width: 16),
                  const Icon(Icons.verified_user_outlined, size: 14, color: AppColors.teal),
                  const SizedBox(width: 4),
                  Text('Tim Nutrisi Fitaru', style: AppTypography.caption.copyWith(color: AppColors.teal)),
                ],
              ),
              const Divider(height: 32, color: AppColors.borderSoft),
              Text(
                'Mengapa konsistensi kecil lebih efektif dibanding diet ekstrem?',
                style: AppTypography.cardTitle.copyWith(fontSize: 17),
              ),
              const SizedBox(height: 12),
              Text(
                'Banyak orang memulai diet dengan memotong porsi makan secara drastis atau melarang semua makanan favorit sekaligus. Pendekatan ini sering kali memicu rasa lapar berlebihan dan kelelahan mental, yang berujung pada binge eating.\n\nFitaru dirancang dengan prinsip bahwa kebiasaan kecil yang bertahan berbulan-bulan jauh lebih berdampak dibanding diet 2 minggu yang tidak bisa dipertahankan.',
                style: AppTypography.body.copyWith(height: 1.6),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.bgSoftMint,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSoft),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('💡 3 Langkah Mudah Hari Ini:', style: AppTypography.cardTitle.copyWith(fontSize: 15, color: AppColors.deepTeal)),
                    const SizedBox(height: 8),
                    Text('1. Minum satu gelas air putih sebelum mulai makan siang.', style: AppTypography.bodySmall),
                    const SizedBox(height: 4),
                    Text('2. Sisipkan satu porsi sayuran atau buah di piringmu.', style: AppTypography.bodySmall),
                    const SizedBox(height: 4),
                    Text('3. Catat makananmu tanpa khawatir angka kalori.', style: AppTypography.bodySmall),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Ingat: diet bukan soal kesempurnaan setiap hari, melainkan kesadaran dan arah yang konsisten.',
                style: AppTypography.body.copyWith(fontStyle: FontStyle.italic, color: AppColors.textSlateGray),
              ),
              const SizedBox(height: 36),
            ],
          ),
        ),
      ),
    );
  }
}
