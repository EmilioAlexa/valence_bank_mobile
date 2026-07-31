import 'package:flutter/material.dart';
import 'package:valence_mobile/core/constants/theme/theme.dart';
import 'package:valence_mobile/core/widgets/widgets.dart';
import 'package:valence_mobile/features/maps/domain/nearby_location.dart';

class BranchCard extends StatelessWidget {
  const BranchCard({
    super.key,
    required this.location,
    required this.onTap,
  });

  final NearbyLocation location;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typeLabel = location.typeLabel;
    return Semantics(
      button: true,
      label: 'Open details for ${location.name}, $typeLabel',
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.primaryOpacity(0.1),
                borderRadius: AppRadius.radiusM,
              ),
              child: Icon(location.icon, color: AppColors.primary),
            ),
            AppSpacing.gapM,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    location.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleSmall,
                  ),
                  if (location.address.trim().isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      location.address,
                      style: AppTextStyles.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: AppSpacing.s,
                    runSpacing: AppSpacing.xs,
                    children: [
                      if (location.distanceKm.isFinite)
                        Text(
                          location.distanceLabel,
                          style: AppTextStyles.labelSmall,
                        ),
                      Text(
                        typeLabel,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Tooltip(
              message: 'Open location details',
              child: Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension NearbyLocationPresentation on NearbyLocation {
  String get typeLabel {
    return switch (type.trim().toLowerCase()) {
      'atm' => 'ATM',
      'branch' => 'Branch',
      _ => type.trim(),
    };
  }

  IconData get icon {
    return type.trim().toLowerCase() == 'atm'
        ? Icons.local_atm_rounded
        : Icons.account_balance_rounded;
  }

  String get distanceLabel => '${distanceKm.toStringAsFixed(1)} km';
}
