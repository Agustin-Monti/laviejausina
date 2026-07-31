import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> 
    with SingleTickerProviderStateMixin {
  Map<String, dynamic>? usuario;
  String? fechaMembresia;
  
  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _estaturaController = TextEditingController();
  final _pesoController = TextEditingController();
  final _nuevaPasswordController = TextEditingController();
  final _repetirPasswordController = TextEditingController();

  bool _verPassword1 = false;
  bool _verPassword2 = false;
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
    _animationController.forward();
    cargarPerfil();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nombreController.dispose();
    _apellidoController.dispose();
    _estaturaController.dispose();
    _pesoController.dispose();
    _nuevaPasswordController.dispose();
    _repetirPasswordController.dispose();
    super.dispose();
  }

  String _formatearNumero(dynamic valor, String unidad) {
    if (valor == null) return '--';
    
    try {
      // Si es String, devolverlo tal cual
      if (valor is String) {
        return '$valor $unidad';
      }
      
      // Si es número, convertirlo a String sin redondear
      if (valor is double || valor is int) {
        // Convertir a String sin formato científico y sin redondear
        String valorStr = valor.toString();
        // Si termina en .0, lo quitamos para números enteros
        if (valorStr.endsWith('.0')) {
          valorStr = valorStr.substring(0, valorStr.length - 2);
        }
        return '$valorStr $unidad';
      }
    } catch (e) {
      return '--';
    }
    
    return '--';
  }

  Future<void> cargarPerfil() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    final response = await Supabase.instance.client
        .from('profiles')
        .select('nombre, apellido, estatura, peso, fecha_membresia')
        .eq('id', userId)
        .maybeSingle();

    if (response != null && mounted) {
      setState(() {
        usuario = response;
        _nombreController.text = response['nombre'] ?? '';
        _apellidoController.text = response['apellido'] ?? '';
        _estaturaController.text = response['estatura']?.toString() ?? '';
        _pesoController.text = response['peso']?.toString() ?? '';
        fechaMembresia = response['fecha_membresia'];
      });
    }
  }

  Map<String, dynamic> obtenerDatosMembresia(String? fechaMembresiaStr) {
    if (fechaMembresiaStr == null) {
      return {
        'texto': 'Sin membresía',
        'subtitulo': 'Consultá por nuestros planes',
        'color': Colors.grey,
        'icono': Icons.info_outline,
      };
    }

    final inicio = DateTime.tryParse(fechaMembresiaStr);
    if (inicio == null) {
      return {
        'texto': 'Fecha inválida',
        'subtitulo': 'Contactá al administrador',
        'color': Colors.grey,
        'icono': Icons.error_outline,
      };
    }

    final vencimiento = DateTime(inicio.year, inicio.month + 1, inicio.day);
    final ahora = DateTime.now();
    final diasRestantes = vencimiento.difference(ahora).inDays;

    if (diasRestantes <= 0) {
      return {
        'texto': 'Membresía vencida',
        'subtitulo': 'Renová para seguir entrenando',
        'color': Colors.redAccent,
        'icono': Icons.cancel_outlined,
      };
    } else if (diasRestantes <= 3) {
      return {
        'texto': 'Por vencer',
        'subtitulo': '$diasRestantes días restantes',
        'color': Colors.orangeAccent,
        'icono': Icons.warning_amber_outlined,
      };
    } else {
      return {
        'texto': 'Membresía activa',
        'subtitulo': '$diasRestantes días restantes',
        'color': Colors.greenAccent,
        'icono': Icons.check_circle_outlined,
      };
    }
  }

  Future<void> guardarPerfil() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    final nombre = _nombreController.text.trim();
    final apellido = _apellidoController.text.trim();
    final estatura = _estaturaController.text.trim();
    final peso = _pesoController.text.trim();

    if (userId == null) return;
    
    if (nombre.isEmpty || apellido.isEmpty) {
      _mostrarSnackBar('Nombre y apellido son obligatorios', isError: true);
      return;
    }

    double? estaturaDouble;
    if (estatura.isNotEmpty) {
      estaturaDouble = double.tryParse(estatura.replaceAll(',', '.'));
    }

    double? pesoDouble;
    if (peso.isNotEmpty) {
      pesoDouble = double.tryParse(peso.replaceAll(',', '.'));
    }

    await Supabase.instance.client.from('profiles').update({
      'nombre': nombre,
      'apellido': apellido,
      'estatura': estaturaDouble,
      'peso': pesoDouble,
    }).eq('id', userId);

    if (mounted) {
      Navigator.of(context).pop();
      _mostrarSnackBar('Perfil actualizado correctamente', isSuccess: true);
    }
    cargarPerfil();
  }

  void _mostrarSnackBar(String mensaje, {bool isSuccess = false, bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: isSuccess ? Colors.green : (isError ? Colors.red : Colors.grey[900]),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void cerrarSesion() async {
    final confirmacion = await showDialog<bool>(
      context: context,
      builder: (context) => _buildDialog(
        titulo: 'Cerrar sesión',
        mensaje: '¿Estás seguro de que querés cerrar sesión?',
        icono: Icons.logout_rounded,
        colorIcono: Colors.redAccent,
        textoConfirmacion: 'CERRAR SESIÓN',
        onConfirm: () => Navigator.of(context).pop(true),
      ),
    );

    if (confirmacion == true) {
      await Supabase.instance.client.auth.signOut();
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  void eliminarCuenta() async {
    final confirmacion = await showDialog<bool>(
      context: context,
      builder: (context) => _buildDialog(
        titulo: 'Eliminar cuenta',
        mensaje: '¿Estás seguro? Esta acción es irreversible y perderás todos tus datos.',
        icono: Icons.delete_forever_rounded,
        colorIcono: Colors.redAccent,
        textoConfirmacion: 'ELIMINAR',
        onConfirm: () => Navigator.of(context).pop(true),
      ),
    );

    if (confirmacion == true) {
      _mostrarSnackBar('Funcionalidad en desarrollo', isError: true);
      // Aquí irá la lógica de eliminación de cuenta
    }
  }

  void eliminarDatosPersonales() async {
    final confirmacion = await showDialog<bool>(
      context: context,
      builder: (context) => _buildDialog(
        titulo: 'Eliminar datos personales',
        mensaje: '¿Estás seguro? Se eliminarán tu nombre, apellido, estatura y peso.',
        icono: Icons.person_off_rounded,
        colorIcono: Colors.orangeAccent,
        textoConfirmacion: 'ELIMINAR',
        onConfirm: () => Navigator.of(context).pop(true),
      ),
    );

    if (confirmacion == true) {
      _mostrarSnackBar('Funcionalidad en desarrollo', isError: true);
      // Aquí irá la lógica de eliminación de datos personales
    }
  }

  void mostrarModalEditar() {
    showDialog(
      context: context,
      builder: (context) => _buildModalEditar(),
    );
  }

  Widget _buildModalEditar() {
    return Dialog(
      backgroundColor: Colors.grey[900],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.white.withOpacity(0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.edit_rounded, color: Colors.white70, size: 20),
                ),
                const SizedBox(width: 12),
                const Text(
                  'EDITAR PERFIL',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildModalTextField(
              controller: _nombreController,
              label: 'Nombre',
              icon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: 16),
            _buildModalTextField(
              controller: _apellidoController,
              label: 'Apellido',
              icon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: 16),
            _buildModalTextField(
              controller: _estaturaController,
              label: 'Estatura (cm)',
              icon: Icons.height_rounded,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            _buildModalTextField(
              controller: _pesoController,
              label: 'Peso (kg)',
              icon: Icons.monitor_weight_rounded,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white70,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.white.withOpacity(0.2)),
                      ),
                    ),
                    child: const Text('CANCELAR'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: guardarPerfil,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('GUARDAR'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModalTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
        prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.7), size: 20),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white),
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  void mostrarModalCambiarPassword() {
    _nuevaPasswordController.clear();
    _repetirPasswordController.clear();
    _verPassword1 = false;
    _verPassword2 = false;

    showDialog(
      context: context,
      builder: (context) => _buildModalCambiarPassword(),
    );
  }

  Widget _buildModalCambiarPassword() {
    return StatefulBuilder(
      builder: (context, setState) {
        return Dialog(
          backgroundColor: Colors.grey[900],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.white.withOpacity(0.1)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.lock_rounded, color: Colors.white70, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'CAMBIAR CONTRASEÑA',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _nuevaPasswordController,
                  obscureText: !_verPassword1,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Nueva contraseña',
                    labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                    prefixIcon: const Icon(Icons.lock_outline_rounded, color: Colors.white70, size: 20),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _verPassword1 ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                        color: Colors.white70,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _verPassword1 = !_verPassword1;
                        });
                      },
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.05),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _repetirPasswordController,
                  obscureText: !_verPassword2,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Repetir contraseña',
                    labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                    prefixIcon: const Icon(Icons.lock_outline_rounded, color: Colors.white70, size: 20),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _verPassword2 ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                        color: Colors.white70,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _verPassword2 = !_verPassword2;
                        });
                      },
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.05),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white70,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.white.withOpacity(0.2)),
                          ),
                        ),
                        child: const Text('CANCELAR'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => cambiarPassword(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('GUARDAR'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void cambiarPassword(BuildContext dialogContext) async {
    final nuevaPassword = _nuevaPasswordController.text.trim();
    final repetirPassword = _repetirPasswordController.text.trim();

    if (nuevaPassword.length < 6) {
      Navigator.of(dialogContext).pop();
      _mostrarSnackBar('La contraseña debe tener al menos 6 caracteres', isError: true);
      return;
    }

    if (nuevaPassword != repetirPassword) {
      Navigator.of(dialogContext).pop();
      _mostrarSnackBar('Las contraseñas no coinciden', isError: true);
      return;
    }

    try {
      await Supabase.instance.client.auth.updateUser(UserAttributes(password: nuevaPassword));
      if (mounted) {
        Navigator.of(dialogContext).pop();
        _mostrarSnackBar('Contraseña actualizada correctamente', isSuccess: true);
      }
    } catch (e) {
      Navigator.of(dialogContext).pop();
      _mostrarSnackBar('Error al cambiar contraseña', isError: true);
    }
  }

  Widget _buildDialog({
    required String titulo,
    required String mensaje,
    required IconData icono,
    required Color colorIcono,
    required String textoConfirmacion,
    required VoidCallback onConfirm,
  }) {
    return Dialog(
      backgroundColor: Colors.grey[900],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.white.withOpacity(0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorIcono.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icono, color: colorIcono, size: 32),
            ),
            const SizedBox(height: 16),
            Text(
              titulo,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white70,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.white.withOpacity(0.2)),
                      ),
                    ),
                    child: const Text('CANCELAR'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onConfirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorIcono,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(textoConfirmacion),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = Supabase.instance.client.auth.currentUser?.email ?? '';
    final nombre = usuario?['nombre'] ?? '';
    final apellido = usuario?['apellido'] ?? '';
    final estado = obtenerDatosMembresia(fechaMembresia);
    final estatura = usuario?['estatura'];
    final peso = usuario?['peso'];

    return Scaffold(
      backgroundColor: Colors.black,
      body: usuario == null
          ? Center(
              child: Container(
                width: 50,
                height: 50,
                child: const CircularProgressIndicator(
                  color: Colors.white70,
                  strokeWidth: 2,
                ),
              ),
            )
          : FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    // Header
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
                            const SizedBox(height: 30),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.2),
                                  width: 2,
                                ),
                              ),
                              child: const CircleAvatar(
                                radius: 50,
                                backgroundColor: Colors.transparent,
                                backgroundImage: AssetImage('assets/default.png'),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '$nombre $apellido',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              email,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.5),
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Tarjeta de membresía
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.grey[900],
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.1),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: estado['color'].withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    estado['icono'],
                                    color: estado['color'],
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      estado['texto'],
                                      style: TextStyle(
                                        color: estado['color'],
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      estado['subtitulo'],
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.5),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            if (estatura != null || peso != null) ...[
                              const SizedBox(height: 20),
                              const Divider(color: Colors.white12, height: 1),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  if (estatura != null) ...[
                                    Expanded(
                                      child: _buildMetrica(
                                        valor: _formatearNumero(estatura, 'cm'),
                                        label: 'ESTATURA',
                                        icon: Icons.height_rounded,
                                      ),
                                    ),
                                  ],
                                  if (peso != null) ...[
                                    Expanded(
                                      child: _buildMetrica(
                                        valor: _formatearNumero(peso, 'kg'),
                                        label: 'PESO',
                                        icon: Icons.monitor_weight_rounded,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Acciones del perfil
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          _buildActionButton(
                            icon: Icons.edit_rounded,
                            label: 'EDITAR PERFIL',
                            color: Colors.white,
                            onTap: mostrarModalEditar,
                          ),
                          const SizedBox(height: 12),
                          _buildActionButton(
                            icon: Icons.lock_rounded,
                            label: 'CAMBIAR CONTRASEÑA',
                            color: Colors.white,
                            onTap: mostrarModalCambiarPassword,
                          ),
                          const SizedBox(height: 12),
                          _buildActionButton(
                            icon: Icons.delete_forever_rounded,
                            label: 'ELIMINAR CUENTA',
                            color: Colors.redAccent,
                            onTap: eliminarCuenta,
                          ),
                          const SizedBox(height: 12),
                          _buildActionButton(
                            icon: Icons.person_off_rounded,
                            label: 'ELIMINAR DATOS PERSONALES',
                            color: Colors.orangeAccent,
                            onTap: eliminarDatosPersonales,
                          ),
                          const SizedBox(height: 12),
                          _buildActionButton(
                            icon: Icons.logout_rounded,
                            label: 'CERRAR SESIÓN',
                            color: Colors.redAccent,
                            onTap: cerrarSesion,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildMetrica({
    required String valor,
    required String label,
    required IconData icon,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 8),
        Text(
          valor,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: color.withOpacity(0.5),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}