import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:laviejausina/screens/rutina_screen.dart';
import 'package:laviejausina/screens/perfil_screen.dart';
import 'package:laviejausina/screens/merchandansing.dart';

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  _InicioScreenState createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> 
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  String? fechaMembresia;

  String nombreUsuario = '';
  String apellidoUsuario = '';

  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _apellidoController = TextEditingController();
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
    _animationController.forward();
    _getNombreUsuario();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nombreController.dispose();
    _apellidoController.dispose();
    super.dispose();
  }

  Future<void> _getNombreUsuario() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    if (user != null) {
      final response = await supabase
          .from('profiles')
          .select('nombre, apellido, fecha_membresia')
          .eq('id', user.id)
          .single();

      final nombre = response['nombre'] ?? '';
      final apellido = response['apellido'] ?? '';
      final fecha = response['fecha_membresia'];

      setState(() {
        nombreUsuario = nombre.isNotEmpty ? nombre : 'Usuario';
        apellidoUsuario = apellido;
        fechaMembresia = fecha;
      });

      if (nombre.isEmpty || apellido.isEmpty) {
        Future.delayed(Duration.zero, () {
          _mostrarDialogoCompletarPerfil();
        });
      }
    } else {
      setState(() {
        nombreUsuario = 'Invitado';
      });
    }
  }

  Map<String, dynamic> obtenerEstadoMembresia(String? fechaStr) {
    if (fechaStr == null) {
      return {'estado': 'sin_fecha'};
    }

    final inicio = DateTime.tryParse(fechaStr);
    if (inicio == null) return {'estado': 'sin_fecha'};

    final vencimiento = DateTime(inicio.year, inicio.month + 1, inicio.day);
    final ahora = DateTime.now();

    final diasRestantes = vencimiento.difference(ahora).inDays;

    if (diasRestantes <= 0) {
      return {
        'estado': 'vencida',
        'mensaje': 'Tu cuota del gimnasio ha vencido',
        'subtitulo': 'Por favor, renovala para seguir entrenando',
      };
    } else if (diasRestantes <= 3) {
      return {
        'estado': 'por_vencer',
        'mensaje': 'Tu cuota está por vencer',
        'subtitulo': 'Te quedan $diasRestantes días',
      };
    } else {
      return {
        'estado': 'activa',
        'mensaje': 'Membresía activa',
        'subtitulo': 'Válida hasta ${_formatearFecha(vencimiento)}',
        'dias': diasRestantes,
      };
    }
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day}/${fecha.month}/${fecha.year}';
  }

  Future<void> _guardarPerfil() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    final nombre = _nombreController.text.trim();
    final apellido = _apellidoController.text.trim();

    if (nombre.isEmpty || apellido.isEmpty) {
      _mostrarAlertaCamposVacios();
      return;
    }

    if (user != null) {
      await supabase.from('profiles').update({
        'nombre': nombre,
        'apellido': apellido,
      }).eq('id', user.id);

      setState(() {
        nombreUsuario = nombre;
        apellidoUsuario = apellido;
      });

      Navigator.of(context).pop();
      _mostrarAlertaBienvenida();
    }
  }

  void _mostrarAlertaCamposVacios() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Campos incompletos', style: TextStyle(color: Colors.white)),
        content: const Text('Por favor, completa todos los campos para continuar.', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Aceptar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoCompletarPerfil() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Completar perfil', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Por favor, completa tu nombre y apellido para continuar.', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 16),
            TextField(
              controller: _nombreController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Nombre',
                labelStyle: const TextStyle(color: Colors.white70),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.white24),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.white),
                ),
                prefixIcon: const Icon(Icons.person_outline, color: Colors.white70),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _apellidoController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Apellido',
                labelStyle: const TextStyle(color: Colors.white70),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.white24),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.white),
                ),
                prefixIcon: const Icon(Icons.person_outline, color: Colors.white70),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _guardarPerfil,
            style: TextButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _mostrarAlertaBienvenida() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('¡Bienvenido!', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.fitness_center, size: 50, color: Colors.white70),
            const SizedBox(height: 16),
            Text(
              'Datos guardados correctamente.\nBienvenido a la app del gimnasio La Vieja Usina',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _getSelectedPage() {
    switch (_selectedIndex) {
      case 0:
        return _buildInicioContent();
      case 1:
        return RutinaPage();
      case 2:
        return PerfilScreen();
      default:
        return _buildInicioContent();
    }
  }

  Widget _buildInicioContent() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header minimalista
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    // Logo
                    Container(
                      padding: const EdgeInsets.all(12),
                      child: Image.asset(
                        'assets/logousina2.png',
                        width: 180,
                        height: 180,
                      ),
                    ),
                    // Saludo
                    Text(
                      'Hola, $nombreUsuario',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Hoy es un gran día para entrenar 💪',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 5),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Estado de membresía
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildMembresiaCard(),
            ),

            const SizedBox(height: 24),

            // Cards de información
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildInfoCard(
                    icon: Icons.access_time_rounded,
                    title: 'HORARIOS',
                    child: Column(
                      children: [
                        _buildInfoRow('Lunes a Viernes', '09:00 - 11:00 / 15:00 - 22:00'),
                        const Divider(color: Colors.white12, height: 16),
                        _buildInfoRow('Sábado', '09:00 - 13:00'),
                        const Divider(color: Colors.white12, height: 16),
                        _buildInfoRow('Domingo', 'CERRADO', isClosed: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(
                    icon: Icons.attach_money_rounded,
                    title: 'PRECIOS',
                    child: Column(
                      children: [
                        _buildPriceRow('2 días', '\$10.000'),
                        const Divider(color: Colors.white12, height: 16),
                        _buildPriceRow('3 días', '\$12.000'),
                        const Divider(color: Colors.white12, height: 16),
                        _buildPriceRow('4 días', '\$15.000'),
                        const Divider(color: Colors.white12, height: 16),
                        _buildPriceRow('5 días', '\$17.000'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Botón de merchandising
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildMerchandisingButton(),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isClosed = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isClosed ? Colors.redAccent : Colors.white,
            fontSize: 14,
            fontWeight: isClosed ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow(String days, String price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          days,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          price,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildMembresiaCard() {
    final estado = obtenerEstadoMembresia(fechaMembresia);
    
    Color cardColor;
    IconData icon;
    String titulo;
    String subtitulo;
    
    switch (estado['estado']) {
      case 'vencida':
        cardColor = Colors.redAccent;
        icon = Icons.warning_amber_rounded;
        titulo = estado['mensaje'];
        subtitulo = estado['subtitulo'];
        break;
      case 'por_vencer':
        cardColor = Colors.orangeAccent;
        icon = Icons.access_time_rounded;
        titulo = estado['mensaje'];
        subtitulo = estado['subtitulo'];
        break;
      case 'activa':
        cardColor = Colors.greenAccent;
        icon = Icons.check_circle_rounded;
        titulo = estado['mensaje'];
        subtitulo = estado['subtitulo'];
        break;
      default:
        cardColor = Colors.grey;
        icon = Icons.info_rounded;
        titulo = 'Sin membresía';
        subtitulo = 'Consultá por nuestros planes';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cardColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: cardColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: TextStyle(
                    color: cardColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitulo,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: Colors.white70, size: 18),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white12, height: 0),
          Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _buildMerchandisingButton() {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => MerchandisingPage()),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.storefront, color: Colors.white.withOpacity(0.9), size: 20),
                const SizedBox(width: 12),
                Text(
                  'INDIUMENTARIA OFICIAL',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.arrow_forward, color: Colors.white.withOpacity(0.7), size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _getSelectedPage(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Colors.white.withOpacity(0.1),
              width: 0.5,
            ),
          ),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.grey[900],
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.white.withOpacity(0.5),
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
              letterSpacing: 0.5,
            ),
            unselectedLabelStyle: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 12,
              letterSpacing: 0.5,
              color: Colors.white.withOpacity(0.5),
            ),
            iconSize: 24,
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home_rounded),
                label: 'INICIO',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.fitness_center_outlined),
                activeIcon: Icon(Icons.fitness_center_rounded),
                label: 'RUTINA',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_rounded),
                activeIcon: Icon(Icons.person_rounded),
                label: 'PERFIL',
              ),
            ],
          ),
        ),
      ),
    );
  }
}