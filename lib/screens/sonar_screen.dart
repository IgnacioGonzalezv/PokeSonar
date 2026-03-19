import 'package:flutter/material.dart';
import '../services/sonar_service.dart';

import 'package:flutter/material.dart';
import 'dart:convert'; 
import '../services/sonar_service.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sonar Bio-Acústico',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF010A13),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: const SonarScreen(), 
    );
  }
}

class SonarScreen extends StatefulWidget {
  const SonarScreen({super.key});

  @override
  State<SonarScreen> createState() => _SonarScreenState();
}

class _SonarScreenState extends State<SonarScreen> with SingleTickerProviderStateMixin {
  final SonarService _sonarService = SonarService();
  String _nombreCriatura = 'SISTEMA ONLINE';
  String _datosFisicos = 'ESPERANDO EMISIÓN...';
  List<String> _tipos = []; 
  String? _urlImagen;
  bool _estaCargando = false;

  late AnimationController _animationController;

  
  final Map<String, Color> _coloresTipos = {
    'water': Colors.blue,
    'poison': Colors.purple,
    'rock': const Color(0xFFB6A136),
    'steel': const Color(0xFFB7B7CE),
    'ice': const Color(0xFF96D9D6),
    'flying': const Color(0xFFA98FF3),
    'ground': const Color(0xFFE2BF65),
    'dark': const Color(0xFF705746),
    'psychic': const Color(0xFFF95587),
    'bug': const Color(0xFFA6B91A),
    'dragon': const Color(0xFF6F35FC),
    'electric': const Color(0xFFF7D02C),
    'fairy': const Color(0xFFD685AD),
    'fighting': const Color(0xFFC22E28),
    'fire': const Color(0xFFEE8130),
    'ghost': const Color(0xFF735797),
    'grass': const Color(0xFF7AC74C),
    'normal': const Color(0xFFA8A77A),
  };

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _emitirPulso() async {
    setState(() {
      _estaCargando = true;
      _nombreCriatura = 'EMITIENDO PULSO...';
      _urlImagen = null;
      _tipos = [];
    });

    try {
      final resultado = await _sonarService.obtenerDatosDelOceano();
      setState(() {
        _nombreCriatura = resultado['nombre']!;
        
        _datosFisicos = 'LONGITUD: ${resultado['longitud']} | MASA: ${resultado['masa']}';
        
        _tipos = List<String>.from(jsonDecode(resultado['tipos']!));
        _urlImagen = resultado['imagen_url'];
      });
    } catch (e) {
      setState(() {
        _nombreCriatura = 'ERROR DE CONEXIÓN';
        _datosFisicos = 'REINTENTE RASTREO';
      });
    } finally {
      setState(() => _estaCargando = false);
    }
  }

  
  Widget _buildTipoBadge(String tipo) {
    Color colorFondo = _coloresTipos[tipo] ?? Colors.grey;
    return Container(
      margin: const EdgeInsets.only(right: 8, top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: colorFondo,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: colorFondo.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        tipo.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
          letterSpacing: 1,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color neonColor = Colors.tealAccent;

    return Scaffold(
      appBar: AppBar(
        title: const Text('BIO-RADAR', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 3)),
        backgroundColor: const Color(0xFF021526),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            colors: [Color(0xFF031C33), Color(0xFF010A13)],
            radius: 1.0,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25.0),
            child: Column(
              children: [
                // RADAR CIRCULAR
                FadeTransition(
                  opacity: _animationController,
                  child: Container(
                    width: 270, height: 270,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: neonColor, width: 2),
                      boxShadow: [BoxShadow(color: neonColor.withOpacity(0.15), blurRadius: 25)],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (_urlImagen != null && !_estaCargando)
                          Image.network(_urlImagen!, width: 200, height: 200, fit: BoxFit.contain),
                        if (_urlImagen == null && !_estaCargando)
                          const Icon(Icons.radar, size: 100, color: neonColor),
                        if (_estaCargando)
                          const CircularProgressIndicator(color: neonColor, strokeWidth: 6),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 50),
                // PANEL DE DATOS CON ETIQUETAS DE COLORES
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF021526).withOpacity(0.9),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: neonColor.withOpacity(0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_nombreCriatura, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: neonColor, fontFamily: 'monospace')),
                      
                      
                      if (_tipos.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Wrap(
                            children: _tipos.map((t) => _buildTipoBadge(t)).toList(),
                          ),
                        ),
                        
                      const Divider(color: neonColor, height: 30),
                      
                      Text(_datosFisicos, style: const TextStyle(fontSize: 15, color: Colors.white, height: 1.6, letterSpacing: 0.5)),
                    ],
                  ),
                ),
                const SizedBox(height: 50),
                // BOTÓN
                SizedBox(
                  width: double.infinity, height: 60,
                  child: ElevatedButton.icon(
                    onPressed: _estaCargando ? null : _emitirPulso,
                    icon: const Icon(Icons.waves, color: Colors.black, size: 28),
                    label: const Text('INICIAR RASTREO', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
                    style: ElevatedButton.styleFrom(backgroundColor: neonColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}