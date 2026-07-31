import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ResetPasswordScreen extends StatefulWidget {
  final Map<String, String> args;
  const ResetPasswordScreen({super.key, required this.args});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _repeatController = TextEditingController();

  bool _cargando = false;
  String? _mensaje;
  bool _mostrarPassword = false;
  bool _mostrarRepeat = false;

  Future<void> _cambiarPassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _cargando = true);

    final token = widget.args['token'];
    final email = widget.args['email'];
    final nuevaPass = _passwordController.text;

    if (token == null || email == null) {
      setState(() {
        _mensaje = '❌ Faltan token o email.';
        _cargando = false;
      });
      return;
    }

    try {
      final response = await Supabase.instance.client.auth.verifyOTP(
        email: email,
        token: token,
        type: OtpType.recovery,
      );

      if (response.session == null) {
        setState(() {
          _mensaje = '❌ No se pudo validar el enlace.';
          _cargando = false;
        });
        return;
      }

      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: nuevaPass),
      );

      setState(() {
        _mensaje = '✅ Contraseña actualizada. Ahora podés iniciar sesión.';
        _cargando = false;
      });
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
  void dispose() {
    _passwordController.dispose();
    _repeatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Restablecer Contraseña')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: _cargando
              ? const CircularProgressIndicator()
              : Form(
                  key: _formKey,
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      TextFormField(
                        controller: _passwordController,
                        obscureText: !_mostrarPassword,
                        decoration: InputDecoration(
                          labelText: 'Nueva contraseña',
                          suffixIcon: IconButton(
                            icon: Icon(_mostrarPassword ? Icons.visibility_off : Icons.visibility),
                            onPressed: () {
                              setState(() => _mostrarPassword = !_mostrarPassword);
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.length < 6) {
                            return 'La contraseña debe tener al menos 6 caracteres.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _repeatController,
                        obscureText: !_mostrarRepeat,
                        decoration: InputDecoration(
                          labelText: 'Repetir contraseña',
                          suffixIcon: IconButton(
                            icon: Icon(_mostrarRepeat ? Icons.visibility_off : Icons.visibility),
                            onPressed: () {
                              setState(() => _mostrarRepeat = !_mostrarRepeat);
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value != _passwordController.text) {
                            return 'Las contraseñas no coinciden.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _cambiarPassword,
                        child: const Text('Actualizar contraseña'),
                      ),
                      if (_mensaje != null) ...[
                        const SizedBox(height: 24),
                        Text(
                          _mensaje!,
                          style: const TextStyle(fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                      ]
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
