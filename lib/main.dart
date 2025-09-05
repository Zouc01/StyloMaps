// Archivo: lib/main.dart

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:stylo_map/screens/splash_screen.dart';
import 'package:stylo_map/screens/login_screen.dart';
import 'package:stylo_map/screens/registration_screen.dart';
import 'package:stylo_map/screens/welcome_screen.dart';
import 'package:stylo_map/screens/map_screen.dart';
import 'package:stylo_map/screens/profile_screen.dart';
import 'package:stylo_map/screens/chat_screen.dart';
import 'package:stylo_map/screens/otp_verification_screen.dart';
// Quité la importación de HomeScreen porque no se usa en la configuración de rutas.
// import 'package:stylo_map/screens/home_screen.dart';
import 'package:stylo_map/screens/barber_details_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://niglguiiugndlzblfiwv.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5pZ2xndWlpdWduZGx6YmxmaXd2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTY3Nzk0ODIsImV4cCI6MjA3MjM1NTQ4Mn0.StCfZ6EOxhU_Jz7QOk5VBJMkaoN6pQQVWwcZCaFYVSQ',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'StyloMap',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF00C853),
        scaffoldBackgroundColor: const Color(0xFF1C1C1C),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00C853),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white.withOpacity(0.1),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF00C853)),
          ),
          labelStyle: const TextStyle(color: Colors.white70),
          hintStyle: const TextStyle(color: Colors.white54),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/map': (context) => const MapScreen(), // Sigue usando MapScreen
        '/profile': (context) => const ProfileScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/otp-verification') {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (context) {
              return OtpVerificationScreen(
                email: args['email']!,
                firstName: args['firstName'] as String?,
                lastName: args['lastName'] as String?,
                role: args['role'] as String?,
                isRegistration: args['isRegistration'] as bool,
              );
            },
          );
        } else if (settings.name == '/chat') {
          final args = settings.arguments as Map<String, String>;
          return MaterialPageRoute(
            builder: (context) {
              return ChatScreen(
                otherUserId: args['otherUserId']!,
                otherUsername: args['otherUsername']!,
              );
            },
          );
        } else if (settings.name == '/barber-details') {
          final args = settings.arguments as String;
          return MaterialPageRoute(
            builder: (context) {
              return BarberDetailsScreen(barberId: args);
            },
          );
        }
        return null;
      },
    );
  }
}
