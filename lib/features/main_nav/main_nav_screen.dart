import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../dashboard/presentation/dashboard_screen.dart';
import '../progress/presentation/progress_screen.dart';
import '../tips/presentation/tips_screen.dart';
import '../profile/presentation/profile_screen.dart';

class MainNavScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavScreen({super.key, this.initialIndex = 0});

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  late int _currentIndex;

  final List<Widget> _screens = const [
    DashboardScreen(),
    SizedBox.shrink(), // placeholder for center log action
    ProgressScreen(),
    TipsScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _showRecordBottomSheet(BuildContext context) {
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Mau catat apa hari ini?', style: AppTypography.cardTitle.copyWith(fontSize: 17)),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppColors.textMutedGray),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildBottomSheetOption(
                icon: Icons.restaurant_rounded,
                iconColor: AppColors.teal,
                bgColor: AppColors.bgSoftMint,
                title: 'Catat Makan',
                subtitle: 'Sarapan, makan siang, malam, atau camilan',
                onTap: () {
                  Navigator.pop(context);
                  context.push('/log-meal');
                },
              ),
              const SizedBox(height: 12),
              _buildBottomSheetOption(
                icon: Icons.directions_run_rounded,
                iconColor: AppColors.coral,
                bgColor: const Color(0xFFFFF0EC),
                title: 'Catat Olahraga',
                subtitle: 'Jalan kaki, gym, yoga, atau aktivitas fisik',
                onTap: () {
                  Navigator.pop(context);
                  context.push('/log-exercise');
                },
              ),
              const SizedBox(height: 12),
              _buildBottomSheetOption(
                icon: Icons.monitor_weight_outlined,
                iconColor: AppColors.amber,
                bgColor: const Color(0xFFFEF7EC),
                title: 'Catat Berat Badan',
                subtitle: 'Update angka timbangan berkala',
                onTap: () {
                  Navigator.pop(context);
                  context.push('/log-weight');
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomSheetOption({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.bgWarmOffWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderSoft),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.cardTitle.copyWith(fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTypography.caption),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textMutedGray),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex == 1 ? 0 : _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.borderSoft, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            if (index == 1) {
              _showRecordBottomSheet(context);
            } else {
              setState(() => _currentIndex = index);
            }
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.teal,
          unselectedItemColor: AppColors.textMutedGray,
          selectedLabelStyle: AppTypography.caption.copyWith(fontWeight: FontWeight.w700),
          unselectedLabelStyle: AppTypography.caption,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_outline_rounded, size: 28),
              activeIcon: Icon(Icons.add_circle_rounded, size: 28),
              label: 'Catat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.insights_outlined),
              activeIcon: Icon(Icons.insights_rounded),
              label: 'Progress',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.lightbulb_outline_rounded),
              activeIcon: Icon(Icons.lightbulb_rounded),
              label: 'Tips',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
