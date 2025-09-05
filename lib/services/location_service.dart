// Archivo: lib/services/location_service.dart
import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LocationService {
  final _supabase = Supabase.instance.client;

  Future<Position> determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Los servicios de ubicación están deshabilitados.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('El permiso de ubicación fue denegado.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'Los permisos de ubicación están permanentemente denegados. No se puede acceder.',
      );
    }

    return await Geolocator.getCurrentPosition();
  }

  // Escucha los cambios de ubicación y actualiza la base de datos
  Stream<Position> listenToLocationUpdates(String userRole) {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // Actualiza cada 10 metros
    );

    return Geolocator.getPositionStream(locationSettings: locationSettings)
        .where((position) {
          // Solo actualiza la ubicación si el usuario es un profesional
          return userRole != 'cliente';
        })
        .asyncMap((position) async {
          await _updateLocationInDatabase(
            position.latitude,
            position.longitude,
            userRole,
          );
          return position;
        });
  }

  Future<void> _updateLocationInDatabase(
    double lat,
    double lon,
    String role,
  ) async {
    final userId = _supabase.auth.currentUser!.id;
    try {
      await _supabase.from('locations').upsert({
        'id': userId,
        'latitude': lat,
        'longitude': lon,
        'role': role,
      });
    } catch (e) {
      // Manejar el error de Supabase, por ejemplo, loguearlo
      print('Error al actualizar la ubicación en Supabase: $e');
    }
  }
}
