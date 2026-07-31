import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app_links/app_links.dart';

import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/perfil_screen.dart';
import 'screens/correo_confirmado_screen.dart';
import 'screens/reset_password_screen.dart';



Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://pkljimwefcvoqluiimqf.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBrbGppbXdlZmN2b3FsdWlpbXFmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzAwMzkwMzUsImV4cCI6MjA4NTYxNTAzNX0.3feMz_p5ya9RyYa7P_GdZuWb0iFUuPhZNiVLyHdFzik',
  );

  
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final AppLinks _appLinks = AppLinks();
  StreamSubscription? _sub;

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();

    _sub = _appLinks.uriLinkStream.listen((Uri? uri) {
      if (uri != null) {
        _handleIncomingLink(uri);
      }
    }, onError: (err) {
      debugPrint('Error en deep link: $err');
    });
  }

  void _handleIncomingLink(Uri uri) {
    debugPrint('🔗 URI recibido: $uri');

    if (uri.host == 'auth' && uri.path.startsWith('/confirm')) {
      final token = uri.queryParameters['token'];
      final email = uri.queryParameters['email'];

      if (token != null && email != null) {
        navigatorKey.currentState?.pushNamedAndRemoveUntil(
          '/confirmacion',
          (route) => route.isFirst,
          arguments: {
            'token': token,
            'email': email,
          },
        );
      }
    } else if (uri.host == 'auth' && uri.path.startsWith('/reset')) {
      final token = uri.queryParameters['token'];
      final email = uri.queryParameters['email'];

      if (token != null && email != null) {
        navigatorKey.currentState?.pushNamedAndRemoveUntil(
          '/reset',
          (route) => route.isFirst,
          arguments: {
            'token': token,
            'email': email,
          },
        );
      }
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'La Vieja Usina',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      navigatorKey: navigatorKey,
      initialRoute: '/',
      routes: {
        '/': (context) => SplashScreen(),
        '/login': (context) => LoginScreen(),
        '/perfil': (context) => PerfilScreen(),
        '/confirmacion': (context) => const ConfirmacionEmailScreen(),
        '/reset': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, String>;
          return ResetPasswordScreen(args: args);
        },
      },
    );
  }
}
