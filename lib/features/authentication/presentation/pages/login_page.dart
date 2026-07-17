import 'package:flutter/material.dart';
import 'package:valence_mobile/core/constants/theme/theme.dart';
import 'package:valence_mobile/core/utils/responsive.dart';
import 'package:valence_mobile/core/widgets/dialogs/app_snackbar.dart';
import 'package:valence_mobile/features/authentication/auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  static const routeName = '/login';

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _authService = AuthService();
  bool _isLoading = false;

  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      await _authService.signInWithGoogle();
      // AuthGate observes Supabase's auth-state stream and changes the screen.
    } on AuthSignInException catch (error) {
      if (mounted) {
        AppSnackbar.show(
          context,
          message: error.message,
          type: SnackType.error,
        );
      }
    } catch (_) {
      if (mounted) {
        AppSnackbar.show(
          context,
          message: 'No pudimos iniciar sesión. Inténtalo de nuevo.',
          type: SnackType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ResponsivePage(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Center(
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: AppRadius.radiusL,
                    boxShadow: AppShadows.soft,
                  ),
                  child: const Icon(
                    Icons.account_balance_rounded,
                    color: AppColors.white,
                    size: 44,
                  ),
                ),
              ),
              AppSpacing.gapXl,
              Text(
                'Welcome to Valence',
                style: AppTextStyles.displayMedium.copyWith(
                  color: AppColors.primary,
                ),
                textAlign: TextAlign.center,
              ),
              AppSpacing.gapS,
              Text(
                'Securely access your banking experience with your Google account.',
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
              AppSpacing.gapXl,
              OutlinedButton.icon(
                onPressed: _isLoading ? null : _signInWithGoogle,
                icon: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.g_mobiledata_rounded, size: 28),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text('Continuar con Google'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
