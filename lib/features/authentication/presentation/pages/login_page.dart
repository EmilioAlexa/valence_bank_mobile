import 'package:flutter/material.dart';
import 'package:valence_mobile/app/app_dependencies.dart';
import 'package:valence_mobile/core/theme/theme.dart';
import 'package:valence_mobile/core/widgets/dialogs/app_snackbar.dart';
import 'package:valence_mobile/features/authentication/presentation/controllers/login_controller.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  static const routeName = '/login';

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final LoginController _controller;

  @override
  void initState() {
    super.initState();
    _controller = LoginController(
      repository: AppDependencies.authRepository,
    )..addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_refresh)
      ..dispose();
    super.dispose();
  }

  Future<void> _signInWithGoogle() async {
    await _controller.signInWithGoogle();
    final errorMessage = _controller.errorMessage;
    if (mounted && errorMessage != null) {
      AppSnackbar.show(
        context,
        message: errorMessage,
        type: SnackType.error,
      );
      _controller.clearError();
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
                    onPressed:
                        _controller.isLoading ? null : _signInWithGoogle,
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
                    icon: _controller.isLoading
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
                        const TextSpan(text: 'Authentication is managed by '),
                        TextSpan(
                          text: 'Google',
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
