import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ConfirmacionEmailScreen extends StatefulWidget {
  const ConfirmacionEmailScreen({super.key});

  @override
  State<ConfirmacionEmailScreen> createState() => _ConfirmacionEmailScreenState();
}

class _ConfirmacionEmailScreenState extends State<ConfirmacionEmailScreen> {
  String? _mensaje;
  bool _cargando = true;
  bool _yaConfirmado = false;

  String? _token;
  String? _email;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_yaConfirmado) {
      _yaConfirmado = true;

      final args = ModalRoute.of(context)?.settings.arguments as Map?;
      _token = args?['token'] as String?;
      _email = args?['email'] as String?;

      _confirmarCorreo();
    }
  }

  Future<void> _confirmarCorreo() async {
    if (_token == null || _email == null) {
      setState(() {
        _mensaje = '❌ Token o email no proporcionado';
        _cargando = false;
      });
      return;
    }

    try {
      final response = await Supabase.instance.client.auth.verifyOTP(
        email: _email!,
        token: _token!,
        type: OtpType.email,
      );

      if (response.session != null) {
        setState(() {
          _mensaje = '✅ Correo confirmado para $_email';
          _cargando = false;
        });
      } else {
        setState(() {
          _mensaje = '⚠️ Error: Sesión no válida';
          _cargando = false;
        });
      }
    } on AuthException catch (e) {
      setState(() {
        _mensaje = '⚠️ Error: ${e.message}';
        _cargando = false;
      });
    } catch (e) {
      setState(() {
        _mensaje = '❌ Error inesperado: ${e.toString()}';
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirmación de Correo'),
      ),
      body: Center(
        child: _cargando
            ? const CircularProgressIndicator()
            : Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _mensaje ?? 'Error desconocido.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 20),
                    ),
                    const SizedBox(height: 24),
                    if (_mensaje?.startsWith('✅') ?? false)
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                        },
                        child: const Text('Iniciar Sesión'),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
