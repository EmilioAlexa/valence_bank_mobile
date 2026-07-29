import 'package:flutter/material.dart';
import 'package:valence_mobile/core/theme/theme.dart';
import 'package:valence_mobile/core/utils/responsive.dart';
import 'package:valence_mobile/core/widgets/widgets.dart';
import 'package:valence_mobile/features/dashboard/presentation/widgets/quick_action_grid.dart';
import 'package:valence_mobile/features/dashboard/presentation/widgets/section_header.dart';
import 'package:valence_mobile/features/maps/presentation/pages/branches_page.dart';
import 'package:valence_mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:valence_mobile/features/transactions/presentation/pages/transactions_page.dart';
import 'package:valence_mobile/features/transfer/presentation/pages/transfer_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const _actions = [
    (
      icon: Icons.swap_horiz_rounded,
      label: 'Transfer',
      routeName: TransferPage.routeName,
    ),
    (
      icon: Icons.receipt_long_rounded,
      label: 'Transactions',
      routeName: TransactionsPage.routeName,
    ),
    (
      icon: Icons.location_on_rounded,
      label: 'Branches',
      routeName: BranchesPage.routeName,
    ),
    (
      icon: Icons.person_rounded,
      label: 'Profile',
      routeName: ProfilePage.routeName,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ResponsivePage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ValenceAppBar(title: 'Home', showBackButton: false),
          AppSpacing.gapL,
          const SectionHeader(title: 'Quick Actions'),
          AppSpacing.gapM,
          const QuickActionGrid(actions: _actions),
          AppSpacing.gapXl,
        ],
      ),
    );
  }
}
