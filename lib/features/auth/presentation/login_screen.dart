import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/providers/app_state_provider.dart';
import '../../../core/network/supabase_service.dart';
import '../../../core/models/user_model.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController(text: 'alex@fitaru.app');
  final _passwordController = TextEditingController(text: 'password123');
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Email dan kata sandi wajib diisi';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = await SupabaseService.instance.signIn(
        email: email,
        password: password,
      );

      if (res?.user != null) {
        final profile = await SupabaseService.instance.getUserProfile(res!.user!.id);
        if (mounted) {
          ref.read(dashboardProvider.notifier).loginWithUser(
            profile ?? UserModel(
              id: res.user!.id,
              email: res.user!.email ?? email,
              displayName: res.user!.userMetadata?['display_name'] ?? email.split('@').first,
            ),
          );
          context.go('/dashboard');
        }
        return;
      }
    } catch (e) {
      // Fallback for demo or invalid credentials
      setState(() {
        _errorMessage = 'Gagal masuk: Periksa kembali email dan kata sandi Anda.';
      });
      setState(() => _isLoading = false);
      return;
    }

    if (mounted) {
      ref.read(dashboardProvider.notifier).login(email, password);
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgWarmOffWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.teal,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.spa_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Text('Fitaru', style: AppTypography.pageTitle.copyWith(color: AppColors.deepTeal)),
                ],
              ),
              const SizedBox(height: 32),
              Text('Selamat Datang Kembali', style: AppTypography.display.copyWith(fontSize: 26)),
              const SizedBox(height: 8),
              Text(
                'Lanjutkan perjalanan hidup sehatmu secara santai dan konsisten.',
                style: AppTypography.body.copyWith(color: AppColors.textSlateGray),
              ),
              const SizedBox(height: 32),
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.error.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: AppColors.error, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: AppTypography.bodySmall.copyWith(color: AppColors.error),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              CustomTextField(
                label: 'Email',
                hint: 'contoh@email.com',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: const Icon(Icons.mail_outline_rounded, color: AppColors.textMutedGray),
              ),
              const SizedBox(height: 20),
              CustomTextField(
                label: 'Kata Sandi',
                hint: '••••••••',
                controller: _passwordController,
                obscureText: true,
                prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.textMutedGray),
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: 'Masuk',
                isLoading: _isLoading,
                onPressed: _handleLogin,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Belum punya akun? ', style: AppTypography.bodySmall),
                  GestureDetector(
                    onTap: () => context.go('/register'),
                    child: Text(
                      'Daftar Sekarang',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.teal,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
