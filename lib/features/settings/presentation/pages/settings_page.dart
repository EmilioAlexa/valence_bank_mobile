import 'package:flutter/material.dart';
import 'package:valence_mobile/app/app_dependencies.dart';
import 'package:valence_mobile/core/constants/legal_content.dart';
import 'package:valence_mobile/core/theme/theme.dart';
import 'package:valence_mobile/core/utils/responsive.dart';
import 'package:valence_mobile/core/widgets/widgets.dart';
import 'package:valence_mobile/features/profile/presentation/widgets/profile_menu_tile.dart';
import 'package:valence_mobile/features/settings/presentation/controllers/settings_controller.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  static const routeName = '/settings';

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final SettingsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = SettingsController(
      repository: AppDependencies.authRepository,
      appInfoService: AppDependencies.appInfoService,
    );
    _controller.loadVersion();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _signOut() async {
    await _controller.signOut();
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _showInformation({
    required String title,
    required String body,
    bool showVersion = false,
  }) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.72,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.l,
                0,
                AppSpacing.l,
                AppSpacing.l,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.headlineMedium),
                  AppSpacing.gapM,
                  Flexible(
                    child: SingleChildScrollView(
                      child: Text(body, style: AppTextStyles.bodyMedium),
                    ),
                  ),
                  if (showVersion && _controller.version != null) ...[
                    AppSpacing.gapM,
                    Text(
                      'Version ${_controller.version}',
                      style: AppTextStyles.labelMedium,
                    ),
                  ],
                  AppSpacing.gapL,
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ValenceAppBar(title: 'Settings'),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => ResponsivePage(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Information', style: AppTextStyles.headlineMedium),
              AppSpacing.gapM,
              AppCard(
                child: Column(
                  children: [
                    ProfileMenuTile(
                      icon: Icons.info_outline_rounded,
                      title: LegalContent.aboutTitle,
                      subtitle: LegalContent.aboutSubtitle,
                      onTap: () => _showInformation(
                        title: LegalContent.aboutTitle,
                        body: LegalContent.aboutBody,
                        showVersion: true,
                      ),
                    ),
                    const Divider(),
                    ProfileMenuTile(
                      icon: Icons.privacy_tip_outlined,
                      title: LegalContent.privacyTitle,
                      subtitle: LegalContent.privacySubtitle,
                      onTap: () => _showInformation(
                        title: LegalContent.privacyTitle,
                        body: LegalContent.privacyBody,
                      ),
                    ),
                    const Divider(),
                    ProfileMenuTile(
                      icon: Icons.description_outlined,
                      title: LegalContent.termsTitle,
                      subtitle: LegalContent.termsSubtitle,
                      onTap: () => _showInformation(
                        title: LegalContent.termsTitle,
                        body: LegalContent.termsBody,
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.gapL,
              Text('Account access', style: AppTextStyles.headlineMedium),
              const SizedBox(height: 6),
              Text(
                'Manage access to your current session.',
                style: AppTextStyles.bodyMedium,
              ),
              AppSpacing.gapL,
              AppCard(
                child: ProfileMenuTile(
                  icon: Icons.logout_rounded,
                  title: 'Logout',
                  subtitle: 'Return to the app entry point',
                  destructive: true,
                  onTap: _controller.isSigningOut ? null : _signOut,
                ),
              ),
              AppSpacing.gapXl,
            ],
          ),
        ),
      ),
    );
  }
}
