import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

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
  List<NearbyLocation> branches = [];

  Future<void> loadNearbyBranches() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      userPosition = await deviceLocationService.getCurrentPosition();

      branches = await locationRepository.getNearbyBranches(
        latitude: userPosition!.latitude,
        longitude: userPosition!.longitude,
      );
    } catch (exception) {
      error = exception.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}