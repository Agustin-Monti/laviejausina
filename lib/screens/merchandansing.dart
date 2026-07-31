import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:photo_view/photo_view.dart';

class MerchandisingPage extends StatelessWidget {
  const MerchandisingPage({super.key});

  // ✅ función para abrir WhatsApp
  void _abrirWhatsapp() async {
    final numero = "+5491123456789"; // 👈 tu número con código de país
    final mensaje = Uri.encodeComponent("Hola! Quiero encargar una remera 💪");
    final url = "https://wa.me/$numero?text=$mensaje";

    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'No se pudo abrir WhatsApp';
    }
  }

  // ✅ función para abrir imagen en grande
  void _abrirImagen(BuildContext context, String imagen) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          body: GestureDetector(
            onTap: () => Navigator.pop(context), // 👈 cerrar al tocar
            child: Center(
              child: PhotoView(
                imageProvider: AssetImage(imagen),
                backgroundDecoration: const BoxDecoration(color: Colors.black),
                minScale: PhotoViewComputedScale.contained,
                maxScale: PhotoViewComputedScale.covered * 2,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Merchandising"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black, Colors.grey],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 100, 16, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ✅ cartel moderno
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white24, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: const Text(
                  "⚠️ Las remeras son por encargue",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              // ✅ lista de productos
              _buildProducto(
                context: context,
                titulo: "Musculosa",
                imagen: 'assets/indumentaria/musculosa.jpg',
                descripcion: "Diseño deportivo, ideal para entrenar.",
              ),
              const SizedBox(height: 24),
              _buildProducto(
                context: context,
                titulo: "Remera normal",
                imagen: 'assets/indumentaria/remera.png',
                descripcion: "Remera clásica, cómoda para el día a día.",
              ),

              const SizedBox(height: 40),

              // ✅ botón WhatsApp
              ElevatedButton.icon(
                onPressed: _abrirWhatsapp,
                icon: const Icon(Icons.chat, size: 22),
                label: const Text(
                  "Encargar por WhatsApp",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 24,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 6,
                  shadowColor: Colors.black.withOpacity(0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ widget reutilizable de producto
  Widget _buildProducto({
    required BuildContext context,
    required String titulo,
    required String imagen,
    required String descripcion,
  }) {
    return Card(
      color: Colors.white.withOpacity(0.08),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 6,
      shadowColor: Colors.black.withOpacity(0.6),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => _abrirImagen(context, imagen),
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.asset(
                imagen,
                height: 220,
                width: double.infinity,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  descripcion,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
