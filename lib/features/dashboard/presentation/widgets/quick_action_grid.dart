import 'package:flutter/material.dart';
import 'package:valence_mobile/core/theme/theme.dart';
import 'package:valence_mobile/core/utils/responsive.dart';
import 'package:valence_mobile/core/widgets/widgets.dart';

typedef QuickAction = ({
  IconData icon,
  String label,
  String routeName,
});

class QuickActionGrid extends StatelessWidget {
  const QuickActionGrid({super.key, required this.actions});

  final List<QuickAction> actions;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      itemCount: actions.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: Responsive.isMobile(context) ? 3 : 4,
        mainAxisSpacing: AppSpacing.s,
        crossAxisSpacing: AppSpacing.s,
        childAspectRatio: Responsive.isMobile(context) ? 0.9 : 1.2,
      ),
      itemBuilder: (context, index) {
        final action = actions[index];

        return AppCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s,
            vertical: AppSpacing.m,
          ),
          showShadow: false,
          color: AppColors.surface,
          onTap: () => Navigator.of(context).pushNamed(action.routeName),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primaryOpacity(0.1),
                  borderRadius: AppRadius.radiusM,
                ),
                child: Icon(action.icon, color: AppColors.primary, size: 22),
              ),
              const SizedBox(height: 10),
              Flexible(
                child: Text(
                  action.label,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
