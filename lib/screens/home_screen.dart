// Archivo: lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:stylo_map/services/location_service.dart';
import 'package:stylo_map/screens/barber_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MapController _mapController = MapController();
  final _supabase = Supabase.instance.client;
  final _locationService = LocationService();

  LatLng? _currentLocation;
  bool _isLoadingLocation = true;
  String _userRole = 'cliente';
  List<Marker> _professionalMarkers = [];

  late Stream<List<Map<String, dynamic>>> _locationStream;
  late Stream<Position> _locationUpdates;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await _fetchUserRole();
    await _determineAndSetPosition();
    if (_currentLocation != null) {
      _setupLocationUpdates();
      _setupLocationStream();
    }
  }

  Future<void> _fetchUserRole() async {
    final userId = _supabase.auth.currentUser!.id;
    final response = await _supabase
        .from('profiles')
        .select('role')
        .eq('id', userId)
        .single();
    setState(() {
      _userRole = response['role'] ?? 'cliente';
    });
  }

  Future<void> _determineAndSetPosition() async {
    try {
      final position = await _locationService.determinePosition();
      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
        _isLoadingLocation = false;
      });
      _mapController.move(_currentLocation!, 15.0);
    } catch (e) {
      print("Error al obtener la ubicación: $e");
      setState(() {
        _isLoadingLocation = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _setupLocationUpdates() {
    _locationUpdates = _locationService.listenToLocationUpdates(_userRole);
    _locationUpdates.listen(
      (position) {
        if (mounted) {
          setState(() {
            _currentLocation = LatLng(position.latitude, position.longitude);
          });
        }
      },
      onError: (error) {
        print("Error en el stream de ubicación: $error");
      },
    );
  }

  void _setupLocationStream() {
    _locationStream = _supabase
        .from('locations')
        .stream(primaryKey: ['id'])
        .eq('role', 'barbero'); // Filtra por 'barbero' o el rol que necesites

    _locationStream.listen((data) {
      if (mounted) {
        setState(() {
          _professionalMarkers = data.map((location) {
            return Marker(
              width: 80.0,
              height: 80.0,
              point: LatLng(location['latitude'], location['longitude']),
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) =>
                          BarberDetailsScreen(barberId: location['id']),
                    ),
                  );
                },
                child: const Icon(
                  Icons.store_mall_directory_outlined,
                  color: Color(0xFF00C853),
                  size: 50,
                ),
              ),
            );
          }).toList();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('StyloMap'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _isLoadingLocation
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF00C853)),
            )
          : FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _currentLocation!,
                initialZoom: 15.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.app',
                ),
                MarkerLayer(
                  markers: [
                    // Marcador del usuario actual
                    if (_currentLocation != null)
                      Marker(
                        width: 80.0,
                        height: 80.0,
                        point: _currentLocation!,
                        child: const Icon(
                          Icons.person_pin_circle_rounded,
                          color: Colors.blue,
                          size: 50,
                        ),
                      ),
                    // Marcadores de otros usuarios (barberos)
                    ..._professionalMarkers,
                  ],
                ),
              ],
            ),
    );
  }
}
