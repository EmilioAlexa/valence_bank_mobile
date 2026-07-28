import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:valence_mobile/core/constants/theme/theme.dart';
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

  late TapGestureRecognizer _signUpTapRecognizer;

  @override
  void initState() {
    super.initState();
    // Gestor de eventos para hacer clic en el texto "Sign Up"
    _signUpTapRecognizer = TapGestureRecognizer()
      ..onTap = () {
        if (!_isLoading) {
          _signInWithGoogle();
        }
      };
  }

  @override
  void dispose() {
    _signUpTapRecognizer.dispose();
    super.dispose();
  }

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
      body: Container(
        // Degradado principal que cubre toda la pantalla sin parches de color
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primary, AppColors.primaryDark],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(flex: 3),
                Text(
                  'Welcome Back',
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Hello there, sign in to continue',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.white,
                  ),
                ),
                const Spacer(flex: 2),
                Center(
                  child: Image.asset(
                    'assets/icons/logologinvalence.png',
                    width: 285,
                    fit: BoxFit.contain,
                  ),
                ),
                const Spacer(flex: 5),
                SizedBox(
                  height: 53,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _signInWithGoogle,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.textSecondary,
                      disabledBackgroundColor: AppColors.surface,
                      disabledForegroundColor: AppColors.textSecondary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          )
                        : const Icon(
                            Icons.g_mobiledata_rounded,
                            color: AppColors.primary,
                            size: 30,
                          ),
                    label: Text(
                      'Sign In with Google',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 52),
                Center(
                  child: RichText(
                    text: TextSpan(
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.white,
                      ),
                      children: [
                        const TextSpan(text: "Don't have an account?  "),
                        TextSpan(
                          text: 'Sign Up',
                          recognizer: _signUpTapRecognizer, // Asigna la acción del toque
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}