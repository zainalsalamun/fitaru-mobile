import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/providers/app_state_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _slides = [
    {
      'icon': Icons.restaurant_rounded,
      'title': 'Catat Makan Tanpa Rasa Bersalah',
      'desc': 'Makan enak tetap boleh jalan bareng progres. Catat porsi dan makanan harianmu dengan santai.',
      'color': AppColors.teal,
    },
    {
      'icon': Icons.directions_run_rounded,
      'title': 'Gerak Sedikit Tetap Berarti',
      'desc': 'Tidak perlu langsung olahraga berat. Jalan kaki 15 menit atau peregangan ringan sudah langkah maju.',
      'color': AppColors.coral,
    },
    {
      'icon': Icons.trending_up_rounded,
      'title': 'Fokus ke Tren Jangka Panjang',
      'desc': 'Berat badan naik turun harian itu normal. Fitaru membantumu membangun konsistensi yang realistis.',
      'color': AppColors.amber,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgWarmOffWhite,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: () {
                    ref.read(dashboardProvider.notifier).completeOnboarding();
                    context.go('/login');
                  },
                  child: Text(
                    'Lewati',
                    style: AppTypography.button.copyWith(color: AppColors.deepTeal),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemCount: _slides.length,
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            color: (slide['color'] as Color).withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            slide['icon'] as IconData,
                            size: 64,
                            color: slide['color'] as Color,
                          ),
                        ),
                        const SizedBox(height: 40),
                        Text(
                          slide['title'] as String,
                          textAlign: TextAlign.center,
                          style: AppTypography.display.copyWith(fontSize: 24),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          slide['desc'] as String,
                          textAlign: TextAlign.center,
                          style: AppTypography.body.copyWith(
                            color: AppColors.textSlateGray,
                            height: 1.5,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _slides.length,
                  (index) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index ? AppColors.teal : AppColors.borderSoft,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: _currentPage == _slides.length - 1 ? 'Mulai Sekarang' : 'Lanjut',
                onPressed: () {
                  if (_currentPage < _slides.length - 1) {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  } else {
                    ref.read(dashboardProvider.notifier).completeOnboarding();
                    context.go('/register');
                  }
                },
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'Sudah punya akun? Masuk',
                variant: ButtonVariant.text,
                onPressed: () {
                  ref.read(dashboardProvider.notifier).completeOnboarding();
                  context.go('/login');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
