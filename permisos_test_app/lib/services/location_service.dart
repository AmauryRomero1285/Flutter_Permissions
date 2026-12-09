import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<Position> obtenerCoordenadasActuales() async {
    final bool servicioActivo = await Geolocator.isLocationServiceEnabled();
    if (!servicioActivo) {
      throw Exception(
        'El servicio de ubicación está apagado. Activa el GPS e inténtalo de nuevo.',
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }
}
