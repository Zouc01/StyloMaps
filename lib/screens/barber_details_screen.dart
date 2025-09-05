// Archivo: lib/screens/barber_details_screen.dart

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BarberDetailsScreen extends StatefulWidget {
  final String barberId;
  const BarberDetailsScreen({super.key, required this.barberId});

  @override
  State<BarberDetailsScreen> createState() => _BarberDetailsScreenState();
}

class _BarberDetailsScreenState extends State<BarberDetailsScreen> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  Map<String, dynamic>? _barberData;

  @override
  void initState() {
    super.initState();
    _fetchBarberDetails();
  }

  Future<void> _fetchBarberDetails() async {
    try {
      final data = await _supabase
          .from('profiles')
          .select('first_name, last_name, services')
          .eq('id', widget.barberId)
          .single();

      setState(() {
        _barberData = data;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al cargar los detalles del barbero.'),
          ),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1C),
      appBar: AppBar(
        title: const Text('Detalles del Profesional'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _barberData == null
          ? const Center(
              child: Text(
                'No se pudo encontrar el perfil.',
                style: TextStyle(color: Colors.white70),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 60,
                          backgroundColor: Colors.white12,
                          child: Text(
                            _barberData!['first_name'][0],
                            style: const TextStyle(
                              fontSize: 48,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '${_barberData!['first_name']} ${_barberData!['last_name']}',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Barbero',
                          style: TextStyle(fontSize: 16, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Servicios',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Esta es la sección mejorada para mostrar los servicios.
                  if (_barberData!['services'] != null &&
                      _barberData!['services'] is List)
                    ...(_barberData!['services'] as List).map<Widget>((
                      service,
                    ) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle_outline,
                              color: Color(0xFF00C853),
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              service,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList()
                  else
                    const Text(
                      'No se han listado servicios.',
                      style: TextStyle(fontSize: 16, color: Colors.white70),
                    ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Aquí navegas a la pantalla de chat con el ID del barbero
          // para que el cliente pueda iniciar una conversación.
          Navigator.of(context).pushNamed(
            '/chat',
            arguments: {
              'otherUserId': widget.barberId,
              'otherUsername': '${_barberData!['first_name']}',
            },
          );
        },
        label: const Text('Contactar'),
        icon: const Icon(Icons.chat),
        backgroundColor: const Color(0xFF00C853),
      ),
    );
  }
}
