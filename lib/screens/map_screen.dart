// Archivo: lib/screens/map_screen.dart

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:stylo_map/screens/chat_screen.dart';
import 'package:stylo_map/screens/profile_screen.dart'; // Importamos la pantalla de perfil

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  late LatLng _currentLocation;
  bool _isLoadingLocation = true;
  final _supabase = Supabase.instance.client;
  List<Marker> _allUserMarkers = [];
  Map<String, String> _userProfiles = {};
  String _userRole = 'client';

  @override
  void initState() {
    super.initState();
    _determinePosition();
    _fetchUserRole();
    _setupLocationListener();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _fetchUserRole() async {
    try {
      final userId = _supabase.auth.currentUser!.id;
      final response = await _supabase
          .from('profiles')
          .select('role')
          .eq('id', userId)
          .single();
      if (mounted) {
        setState(() {
          _userRole = response['role'];
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al obtener el rol del usuario: $e')),
        );
      }
    }
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Los servicios de ubicación están deshabilitados.'),
          ),
        );
      }
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('El permiso de ubicación fue denegado.'),
            ),
          );
        }
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Los permisos de ubicación están permanentemente denegados.',
            ),
          ),
        );
      }
      return;
    }

    Position position = await Geolocator.getCurrentPosition();
    if (mounted) {
      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
        _isLoadingLocation = false;
      });
      _mapController.move(_currentLocation, 13.0);
    }
    _fetchAndListenToProfessionals();
  }

  void _setupLocationListener() {
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );
    Geolocator.getPositionStream(locationSettings: locationSettings).listen((
      Position position,
    ) {
      if (mounted && _userRole != 'cliente') {
        _updateLocationInDatabase(position.latitude, position.longitude);
      }
    });
  }

  Future<void> _updateLocationInDatabase(double lat, double lon) async {
    final userId = _supabase.auth.currentUser!.id;
    try {
      await _supabase.from('locations').upsert({
        'id': userId,
        'latitude': lat,
        'longitude': lon,
        'role': _userRole,
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al actualizar la ubicación: $e')),
        );
      }
    }
  }

  Future<void> _fetchAndListenToProfessionals() async {
    _supabase
        .from('locations')
        .stream(primaryKey: ['id'])
        .eq('role', 'barbero')
        .listen((List<Map<String, dynamic>> data) async {
          final List<Marker> newMarkers = [];
          for (var location in data) {
            final professionalId = location['id'];
            if (!_userProfiles.containsKey(professionalId)) {
              final profile = await _supabase
                  .from('profiles')
                  .select('first_name, last_name')
                  .eq('id', professionalId)
                  .single();
              _userProfiles[professionalId] =
                  '${profile['first_name']} ${profile['last_name']}';
            }
            final professionalName = _userProfiles[professionalId] ?? 'Barbero';

            newMarkers.add(
              Marker(
                width: 80.0,
                height: 80.0,
                point: LatLng(location['latitude'], location['longitude']),
                child: IconButton(
                  icon: const Icon(
                    Icons.person_pin_circle_rounded,
                    color: Color(0xFF00C853),
                    size: 50,
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(
                          otherUserId: professionalId,
                          otherUsername: professionalName,
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          }

          if (mounted) {
            setState(() {
              _allUserMarkers = newMarkers;
            });
          }
        });
  }

  Future<void> _signOut() async {
    try {
      await _supabase.auth.signOut();
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/welcome');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al cerrar sesión: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1C),
      appBar: AppBar(
        title: const Text('Mapa'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          // *** ESTE ES EL NUEVO BOTÓN QUE TE LLEVA A LA PANTALLA DE PERFIL ***
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _signOut,
          ),
        ],
      ),
      body: _isLoadingLocation
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF00C853)),
            )
          : FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _currentLocation,
                initialZoom: 13.0,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.app',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      width: 80.0,
                      height: 80.0,
                      point: _currentLocation,
                      child: const Icon(
                        Icons.my_location,
                        color: Colors.blue,
                        size: 50,
                      ),
                    ),
                    ..._allUserMarkers,
                  ],
                ),
              ],
            ),
    );
  }
}
