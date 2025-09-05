// Archivo: lib/screens/welcome_screen.dart

import 'package:flutter/material.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1C),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: 80.0),
              Hero(
                tag: 'logo',
                // *** AQUÍ ESTÁ LA CORRECCIÓN: Quitamos ClipOval y SizedBox para evitar la distorsión ***
                child: Image.asset(
                  'assets/your_logo.png', // Ruta de tu logo
                  height:
                      150.0, // Puedes ajustar esta altura según sea necesario
                  fit: BoxFit
                      .contain, // Mantiene la relación de aspecto sin recortar y sin estirar.
                ),
              ),
              const SizedBox(height: 48.0),
              const Text(
                '¡Bienvenido a StyloMap!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 36.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8.0),
              const Text(
                'Tu Barbero Donde sea, Cuando sea.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18.0, color: Colors.white70),
              ),
              const SizedBox(height: 60.0),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/login');
                },
                child: const Text('Iniciar Sesión'),
              ),
              const SizedBox(height: 16.0),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/register');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent, // Fondo transparente
                  side: const BorderSide(
                    color: Colors.white,
                    width: 1.0,
                  ), // Borde blanco
                ),
                child: const Text('Crear Cuenta'),
              ),
              const SizedBox(height: 20.0),
            ],
          ),
        ),
      ),
    );
  }
}
