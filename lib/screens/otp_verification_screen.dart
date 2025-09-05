// Archivo: lib/screens/otp_verification_screen.dart

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String email;
  final String? firstName;
  final String? lastName;
  final String? role;
  final bool isRegistration;

  const OtpVerificationScreen({
    super.key,
    required this.email,
    this.firstName,
    this.lastName,
    this.role,
    this.isRegistration = false,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final AuthResponse res = await Supabase.instance.client.auth.verifyOTP(
          email: widget.email,
          token: _otpController.text,
          type: OtpType.email,
        );

        if (res.user != null) {
          // La verificación del OTP fue exitosa.
          if (widget.isRegistration) {
            // Si es un registro, intenta crear el perfil del usuario.
            try {
              await Supabase.instance.client.from('profiles').insert({
                'id': res.user!.id,
                'first_name': widget.firstName,
                'last_name': widget.lastName,
                'role': widget.role,
              });
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Error al crear el perfil. Por favor, contacta a soporte.',
                    ),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          }

          // Si el código de verificación fue correcto y el perfil se creó (o si no era un registro), navega a la siguiente pantalla.
          if (mounted) {
            Navigator.of(context).pushReplacementNamed('/map');
          }
        }
      } on AuthException catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message), backgroundColor: Colors.red),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error inesperado. Por favor, intenta de nuevo.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1C),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                'Verificación de Código',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 32.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Ingresa el código de 6 dígitos que enviamos a ${widget.email}.',
                style: const TextStyle(color: Colors.white70),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              Form(
                key: _formKey,
                child: TextFormField(
                  controller: _otpController,
                  decoration: InputDecoration(
                    labelText: 'Código de Verificación',
                    labelStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.1),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  validator: (value) {
                    if (value == null || value.length != 6) {
                      return 'El código debe tener 6 dígitos';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 24.0),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _verifyOtp,
                      child: const Text('Verificar'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
