import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/network/supabase_service.dart';

class TipsScreen extends StatefulWidget {
  const TipsScreen({super.key});

  @override
  State<TipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends State<TipsScreen> {
  String _selectedCategory = 'all';
  bool _isLoading = false;

  final List<Map<String, String>> _categories = [
    {'id': 'all', 'label': 'Semua'},
    {'id': 'diet_santai', 'label': 'Diet Santai'},
    {'id': 'pola_makan', 'label': 'Pola Makan'},
    {'id': 'olahraga_ringan', 'label': 'Olahraga Ringan'},
    {'id': 'mindset', 'label': 'Mindset'},
  ];

  List<Map<String, dynamic>> _articles = [
    {
      'id': '1',
      'title': 'Kenapa Diet Ekstrem Selalu Berujung Gagal?',
      'excerpt':
          'Diet yang terlalu ketat memicu hormon lapar dan kelelahan mental. Pelajari pendekatan realistis.',
      'category': 'mindset',
      'readTime': '3 menit',
      'coverColor': AppColors.bgSoftMint,
      'icon': Icons.psychology_outlined,
    },
    {
      'id': '2',
      'title': '5 Trik Makan Enak Tapi Berat Badan Tetap Turun',
      'excerpt':
          'Mulai dari mendahulukan serat, minum air sebelum makan, hingga mengatur jeda kunyah.',
      'category': 'pola_makan',
      'readTime': '4 menit',
      'coverColor': const Color(0xFFFFF0EC),
      'icon': Icons.restaurant_menu_rounded,
    },
    {
      'id': '3',
      'title': 'Jalan Kaki 15 Menit: Efek Nyata untuk Metabolisme',
      'excerpt':
          'Jangan remehkan langkah kaki harian. Jalan santai setelah makan terbukti menstabilkan gula darah.',
      'category': 'olahraga_ringan',
      'readTime': '2 menit',
      'coverColor': const Color(0xFFEEF7FC),
      'icon': Icons.directions_walk_rounded,
    },
    {
      'id': '4',
      'title': 'Menghadapi Hari Ketika Kamu Makan Terlalu Banyak',
      'excerpt':
          'Tidak perlu menghukum diri dengan puasa ekstrem besoknya. Cukup kembali ke kebiasaan normal.',
      'category': 'mindset',
      'readTime': '3 menit',
      'coverColor': const Color(0xFFFEF7EC),
      'icon': Icons.spa_outlined,
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadLiveArticles();
  }

  Future<void> _loadLiveArticles() async {
    final liveArticles = await SupabaseService.instance.fetchPublishedArticles();
    if (liveArticles.isNotEmpty && mounted) {
      final List<Map<String, dynamic>> mapped = liveArticles.map((a) {
        return {
          'id': a['id'],
          'title': a['title'] ?? 'Tips Fitaru',
          'excerpt': a['summary'] ?? '',
          'category': a['content_categories']?['slug'] ?? 'diet_santai',
          'readTime': '3 menit',
          'coverColor': AppColors.bgSoftMint,
          'icon': Icons.article_outlined,
        };
      }).toList();

      setState(() {
        _articles = mapped;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _selectedCategory == 'all'
        ? _articles
        : _articles.where((a) => a['category'] == _selectedCategory).toList();

    return Scaffold(
      backgroundColor: AppColors.bgWarmOffWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tips & Inspirasi Santai', style: AppTypography.pageTitle),
              const SizedBox(height: 4),
              Text(
                'Bacaan ringan untuk menemani perjalanan gaya hidup sehatmu.',
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: 20),

              // Categories
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((cat) {
                    final isSelected = _selectedCategory == cat['id'];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(cat['label']!),
                        selected: isSelected,
                        onSelected: (val) {
                          if (val) {
                            setState(() => _selectedCategory = cat['id']!);
                          }
                        },
                        selectedColor: AppColors.teal,
                        backgroundColor: AppColors.bgWhite,
                        labelStyle: AppTypography.caption.copyWith(
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSlateGray,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.teal
                                : AppColors.borderSoft,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),

              // Articles list
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final item = filtered[index];
                  return InkWell(
                    onTap: () => context.push('/tip-detail', extra: item),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.bgWhite,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderSoft),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: item['coverColor'] as Color,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(item['icon'] as IconData,
                                color: AppColors.deepTeal, size: 30),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['title'] as String,
                                  style: AppTypography.cardTitle
                                      .copyWith(fontSize: 15),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item['excerpt'] as String,
                                  style: AppTypography.bodySmall
                                      .copyWith(fontSize: 12),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.access_time_rounded,
                                        size: 14,
                                        color: AppColors.textMutedGray),
                                    const SizedBox(width: 4),
                                    Text(item['readTime'] as String,
                                        style: AppTypography.caption),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
