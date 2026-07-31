import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // Importa Supabase
import 'inicio_screen.dart';
import 'login_inicio_screen.dart';  // Tu pantalla de login que creamos antes
import 'dart:async';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  void _checkAuth() async {
    await Future.delayed(const Duration(seconds: 3)); // Espera 3 seg (tu splash)

    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    if (user != null) {
      // Usuario autenticado, navega a InicioScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => InicioScreen()),
      );
    } else {
      // No autenticado, navega a LoginScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginInicioScreen()), // Cambiado de LoginScreen
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Image.asset('assets/logousina2.png', width: 200),
      ),
    );
  }
}
