import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../../config/location_search_config.dart';
import '../../data/device_location_service.dart';
import '../../data/location_repository.dart';
import '../../domain/nearby_location.dart';

class BranchesController extends ChangeNotifier {
  BranchesController({
    required this.locationRepository,
    required this.deviceLocationService,
  });

  final LocationRepository locationRepository;
  final DeviceLocationService deviceLocationService;

  bool isLoading = false;
  String? error;
  Position? userPosition;

  /// Lista para mostrar recomendaciones iniciales.
  List<NearbyLocation> nearbyLocations = [];

  /// Lista amplia usada exclusivamente por el buscador.
  List<NearbyLocation> searchableLocations = [];

  Future<void> loadLocations() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      userPosition = await deviceLocationService.getCurrentPosition();

      final results = await Future.wait<List<NearbyLocation>>([
        locationRepository.getNearbyLocations(
          latitude: userPosition!.latitude,
          longitude: userPosition!.longitude,
          radiusKm: LocationSearchConfig.nearbyRadiusKm,
        ),
        locationRepository.getNearbyLocations(
          latitude: userPosition!.latitude,
          longitude: userPosition!.longitude,
          radiusKm: LocationSearchConfig.citySearchRadiusKm,
        ),
      ]);

      nearbyLocations = results[0];
      searchableLocations = results[1];
    } catch (exception) {
      error = exception.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
