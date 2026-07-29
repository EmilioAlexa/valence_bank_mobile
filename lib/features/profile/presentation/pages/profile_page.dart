import 'package:flutter/material.dart';
import 'package:valence_mobile/core/constants/theme/theme.dart';
import 'package:valence_mobile/core/utils/responsive.dart';
import 'package:valence_mobile/core/widgets/widgets.dart';
import 'package:valence_mobile/features/profile/presentation/widgets/profile_menu_tile.dart';
import 'package:valence_mobile/features/settings/presentation/pages/settings_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, this.showAppBar = false});

  static const routeName = '/profile';

  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: showAppBar ? const ValenceAppBar(title: 'Profile') : null,
      body: ResponsivePage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!showAppBar)
              const ValenceAppBar(title: 'Profile', showBackButton: false),
            AppSpacing.gapM,
            AppCard(
              child: ProfileMenuTile(
                icon: Icons.settings_rounded,
                title: 'Settings',
                subtitle: 'Manage account access',
                onTap: () =>
                    Navigator.of(context).pushNamed(SettingsPage.routeName),
              ),
            ),
            AppSpacing.gapXl,
          ],
        ),
      ),
    );
  }
}
