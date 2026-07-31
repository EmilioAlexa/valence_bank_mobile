import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:valence_mobile/core/constants/theme/theme.dart';
import 'package:valence_mobile/core/utils/responsive.dart';
import 'package:valence_mobile/core/widgets/widgets.dart';
import 'package:valence_mobile/features/dashboard/presentation/widgets/section_header.dart';
import 'package:valence_mobile/features/maps/data/device_location_service.dart';
import 'package:valence_mobile/features/maps/data/location_repository.dart';
import 'package:valence_mobile/features/maps/domain/nearby_location.dart';
import 'package:valence_mobile/features/maps/presentation/controllers/branches_controller.dart';
import 'package:valence_mobile/features/maps/presentation/widgets/branch_card.dart';

class BranchesPage extends StatefulWidget {
  const BranchesPage({
    super.key,
    this.showAppBar = false,
    this.isVisible = false,
  });

  static const routeName = '/branches';

  final bool showAppBar;
  final bool isVisible;

  @override
  State<BranchesPage> createState() => _BranchesPageState();
}

class _BranchesPageState extends State<BranchesPage> {
  static const _fallbackPosition = LatLng(21.1619, -86.8515);

  final _searchController = TextEditingController();
  GoogleMapController? _mapController;

  late final BranchesController _controller = BranchesController(
    deviceLocationService: DeviceLocationService(),
    locationRepository: LocationRepository(
      accessTokenProvider: getAccessToken,
    ),
  );

  bool get _isSearching => _searchController.text.trim().isNotEmpty;

  List<NearbyLocation> get _visibleLocations {
    // Sin texto: recomendaciones dentro de 5 km.
    if (!_isSearching) {
      return _controller.nearbyLocations;
    }

    final query = _searchController.text.trim().toLowerCase();

    return _controller.searchableLocations.where((location) {
      return location.name.toLowerCase().contains(query) ||
          location.address.toLowerCase().contains(query) ||
          location.type.toLowerCase().contains(query);
    }).toList();
  }

  Future<String?> getAccessToken() async {
    return Supabase.instance.client.auth.currentSession?.accessToken;
  }

  Future<void> _resetToCurrentLocation() async {
    _searchController.clear();
    FocusScope.of(context).unfocus();
    setState(() {});

    await _controller.loadLocations();

    final userPosition = _controller.userPosition;

    if (userPosition == null || _mapController == null) {
      return;
    }

    await _mapController!.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(userPosition.latitude, userPosition.longitude),
        14,
      ),
    );
  }

  Future<void> _focusFirstSearchResult() async {
    final locations = _visibleLocations;

    if (locations.isEmpty || _mapController == null) {
      return;
    }

    final location = locations.first;

    await _mapController!.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(location.latitude, location.longitude),
        16,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);

    if (widget.isVisible) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _controller.loadLocations(),
      );
    }
  }

  @override
  void didUpdateWidget(covariant BranchesPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isVisible && !oldWidget.isVisible) {
      _controller.loadLocations();
    }
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _controller
      ..removeListener(_onControllerChanged)
      ..dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userPosition = _controller.userPosition;
    final visibleLocations = _visibleLocations;

    final cameraTarget = userPosition == null
        ? _fallbackPosition
        : LatLng(userPosition.latitude, userPosition.longitude);

    final markers = <Marker>{
      if (userPosition != null)
        Marker(
          markerId: const MarkerId('user-location'),
          position: cameraTarget,
          infoWindow: const InfoWindow(title: 'Tu ubicación'),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure,
          ),
        ),
      ...visibleLocations.map(
        (location) => Marker(
          markerId: MarkerId(
            '${location.type}-${location.name}-${location.latitude}',
          ),
          position: LatLng(location.latitude, location.longitude),
          infoWindow: InfoWindow(
            title: location.name,
            snippet: location.address,
          ),
        ),
      ),
    };

    return Scaffold(
      appBar: widget.showAppBar
          ? const ValenceAppBar(title: 'Branches & ATMs')
          : null,
      floatingActionButton: FloatingActionButton(
        onPressed: _controller.isLoading ? null : _resetToCurrentLocation,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        child: const Icon(Icons.my_location_rounded),
      ),
      body: ResponsivePage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!widget.showAppBar)
              const ValenceAppBar(
                title: 'Branches & ATMs',
                showBackButton: false,
              ),
            AppSpacing.gapM,
            AppSearchField(
              controller: _searchController,
              hintText: 'Search branches or ATMs',
              trailing: const Icon(Icons.tune_rounded),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _focusFirstSearchResult(),
            ),
            AppSpacing.gapL,
            SizedBox(
              height: 300,
              child: ClipRRect(
                borderRadius: AppRadius.radiusL,
                child: GoogleMap(
                  key: ValueKey(
                    '${cameraTarget.latitude}-${cameraTarget.longitude}',
                  ),
                  onMapCreated: (controller) {
                    _mapController = controller;
                  },
                  initialCameraPosition: CameraPosition(
                    target: cameraTarget,
                    zoom: userPosition == null ? 12.5 : 14,
                  ),
                  markers: markers,
                  zoomControlsEnabled: false,
                  myLocationButtonEnabled: false,
                  scrollGesturesEnabled: true,
                  zoomGesturesEnabled: true,
                  rotateGesturesEnabled: true,
                  tiltGesturesEnabled: true,
                  gestureRecognizers: {
                    Factory<OneSequenceGestureRecognizer>(
                      () => EagerGestureRecognizer(),
                    ),
                  },
                ),
              ),
            ),
            AppSpacing.gapL,
            SectionHeader(
              title: _isSearching
                  ? 'Search Results'
                  : 'Nearby Branches & ATMs',
            ),
            AppSpacing.gapM,
            if (_controller.isLoading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_controller.error != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_controller.error!),
              )
            else if (visibleLocations.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  _isSearching
                      ? 'No encontramos ubicaciones que coincidan con tu búsqueda.'
                      : 'No encontramos sucursales o cajeros cercanos.',
                ),
              )
            else
              ...visibleLocations.expand(
                (location) => [
                  BranchCard(
                    icon: location.type == 'atm'
                        ? Icons.local_atm_rounded
                        : Icons.account_balance_rounded,
                    name: location.name,
                    address: location.address,
                    distance: '${location.distanceKm.toStringAsFixed(1)} km',
                    openUntil: location.type == 'atm'
                        ? 'ATM'
                        : 'Sucursal disponible',
                  ),
                  AppSpacing.gapM,
                ],
              ),
            AppSpacing.gapXl,
          ],
        ),
      ),
    );
  }
}