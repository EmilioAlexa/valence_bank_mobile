import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:valence_mobile/core/constants/theme/theme.dart';
import 'package:valence_mobile/core/utils/responsive.dart';
import 'package:valence_mobile/core/widgets/widgets.dart';
import 'package:valence_mobile/features/dashboard/presentation/widgets/section_header.dart';
import 'package:valence_mobile/features/maps/data/device_location_service.dart';
import 'package:valence_mobile/features/maps/data/location_repository.dart';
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

  Future<String?> getAccessToken() async { //AQUI DEBE IR LA SESION REAL DE AUTENTICACION
    return Supabase.instance.client.auth.currentSession?.accessToken; //ES LO UNICO QUE SE DEBE MODIFICAR PARA AUTENTICACION OWO
  }

  late final BranchesController _controller = BranchesController(
    deviceLocationService: DeviceLocationService(),
    locationRepository: LocationRepository(
      accessTokenProvider: getAccessToken,
    ),
  );

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);

    if (widget.isVisible) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _controller.loadNearbyBranches(),
      );
    }
  }

  @override
  void didUpdateWidget(covariant BranchesPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Solo solicita ubicación cuando el usuario entra a Branches.
    if (widget.isVisible && !oldWidget.isVisible) {
      _controller.loadNearbyBranches();
    }
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onControllerChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userPosition = _controller.userPosition;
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
      ..._controller.branches.map(
        (branch) => Marker(
          markerId: MarkerId('${branch.type}-${branch.name}'),
          position: LatLng(branch.latitude, branch.longitude),
          infoWindow: InfoWindow(
            title: branch.name,
            snippet: branch.address,
          ),
        ),
      ),
    };

    return Scaffold(
      appBar: widget.showAppBar
          ? const ValenceAppBar(title: 'Branches & ATMs')
          : null,
      floatingActionButton: FloatingActionButton(
        onPressed: _controller.isLoading
            ? null
            : _controller.loadNearbyBranches,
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
            const AppSearchField(
              hintText: 'Search branches, ATMs, or city',
              trailing: Icon(Icons.tune_rounded),
            ),
            AppSpacing.gapL,
            SizedBox(
              height: 300,
              child: ClipRRect(
                borderRadius: AppRadius.radiusL,
                child: GoogleMap(
                  key: ValueKey('${cameraTarget.latitude}-${cameraTarget.longitude}'),
                  initialCameraPosition: CameraPosition(
                    target: cameraTarget,
                    zoom: userPosition == null ? 12.5 : 14,
                  ),
                  markers: markers,
                  zoomControlsEnabled: false,
                  myLocationButtonEnabled: false,
                ),
              ),
            ),
            AppSpacing.gapL,
            const SectionHeader(title: 'Nearby Branches'),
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
            else if (_controller.branches.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('No encontramos sucursales dentro del radio seleccionado.'),
              )
            else
              ..._controller.branches.expand(
                (branch) => [
                  BranchCard(
                    icon: branch.type == 'atm'
                        ? Icons.local_atm_rounded
                        : Icons.account_balance_rounded,
                    name: branch.name,
                    address: branch.address,
                    distance: '${branch.distanceKm.toStringAsFixed(1)} km',
                    openUntil: branch.type == 'atm'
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