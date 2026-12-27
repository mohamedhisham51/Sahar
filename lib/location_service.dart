import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sahar/night_calculator.dart';

class LocationResult {
  const LocationResult({
    required this.coordinates,
    required this.isFallback,
  });

  final Coordinates coordinates;
  final bool isFallback;
}

class LocationService {
  Future<LocationResult> resolveLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return LocationResult(
          coordinates: NightCalculator.cairoCoordinates,
          isFallback: true,
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return LocationResult(
          coordinates: NightCalculator.cairoCoordinates,
          isFallback: true,
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );

      return LocationResult(
        coordinates: Coordinates(position.latitude, position.longitude),
        isFallback: false,
      );
    } catch (_) {
      return LocationResult(
        coordinates: NightCalculator.cairoCoordinates,
        isFallback: true,
      );
    }
  }
}
