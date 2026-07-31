//este archivo sirve para checar que el GPS este activo y solicita permisos
import 'package:geolocator/geolocator.dart';

class DeviceLocationService {
  Future<Position> getCurrentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw Exception('Activa el servicio de ubicación para continuar.');
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception('Se necesita permiso de ubicación para continuar.');
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'El permiso fue bloqueado. Actívalo desde la configuración del dispositivo.',
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }
}
