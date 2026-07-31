import 'package:flutter/material.dart';
import 'package:valence_mobile/core/constants/theme/theme.dart';
import 'package:valence_mobile/features/maps/domain/nearby_location.dart';
import 'package:valence_mobile/features/maps/presentation/widgets/branch_card.dart';

class LocationDetailsBottomSheet extends StatelessWidget {
  const LocationDetailsBottomSheet({
    super.key,
    required this.location,
  });

  final NearbyLocation location;

  static Future<void> show(
    BuildContext context,
    NearbyLocation location,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => LocationDetailsBottomSheet(location: location),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasAddress = location.address.trim().isNotEmpty;
    final hasDistance = location.distanceKm.isFinite;
    final showCoordinates = !hasAddress && !hasDistance;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.55,
      minChildSize: 0.35,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return ListView(
          key: const Key('location-details-scroll-view'),
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.l,
            0,
            AppSpacing.l,
            AppSpacing.l,
          ),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 27,
                  backgroundColor: AppColors.primaryOpacity(0.1),
                  child: Icon(location.icon, color: AppColors.primary),
                ),
                AppSpacing.gapM,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        location.name,
                        style: AppTextStyles.titleLarge,
                      ),
                      AppSpacing.gapXs,
                      Text(
                        [
                          location.typeLabel,
                          if (hasDistance) location.distanceLabel,
                        ].join(' · '),
                        style: AppTextStyles.bodyMedium,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            AppSpacing.gapL,
            if (hasAddress)
              LocationDetailRow(
                icon: Icons.location_on_outlined,
                label: 'Address',
                value: location.address,
              ),
            if (hasDistance) ...[
              if (hasAddress) AppSpacing.gapM,
              LocationDetailRow(
                icon: Icons.route_outlined,
                label: 'Distance',
                value: location.distanceLabel,
              ),
            ],
            if (showCoordinates)
              LocationDetailRow(
                icon: Icons.my_location_rounded,
                label: 'Coordinates',
                value: '${location.latitude.toStringAsFixed(6)}, '
                    '${location.longitude.toStringAsFixed(6)}',
              ),
            AppSpacing.gapL,
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ),
          ],
        );
      },
    );
  }
}

class LocationDetailRow extends StatelessWidget {
  const LocationDetailRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primary),
        AppSpacing.gapM,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.labelMedium),
              AppSpacing.gapXs,
              Text(value, style: AppTextStyles.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
