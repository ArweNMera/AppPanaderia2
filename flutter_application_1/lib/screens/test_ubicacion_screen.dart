import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/firebase_location_service.dart';
import '../services/location_service.dart';

class TestUbicacionScreen extends StatefulWidget {
  const TestUbicacionScreen({super.key});

  @override
  State<TestUbicacionScreen> createState() => _TestUbicacionScreenState();
}

class _TestUbicacionScreenState extends State<TestUbicacionScreen> {
  Position? _posicionActual;
  bool _servicioActivo = false;
  String _estado = "Sin datos";
  Timer? _timer;

  Future<void> _verificarGPS() async {
    bool activo = await Geolocator.isLocationServiceEnabled();
    setState(() {
      _servicioActivo = activo;
    });
  }

  Future<void> _obtenerUbicacion() async {
    try {
      Position pos = await LocationService.getCurrentLocation();
      setState(() {
        _posicionActual = pos;
        _estado = "Ubicación obtenida correctamente ✅";
      });
    } catch (e) {
      setState(() {
        _estado = "Error: $e";
      });
    }
  }

  Future<void> _enviarAFirebase() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;

    if (user == null) {
      setState(() {
        _estado = "❌ No hay usuario autenticado";
      });
      return;
    }

    try {
      await FirebaseLocationService.actualizarUbicacion(user.uid, 'cliente');
      setState(() {
        _estado = "✅ Ubicación enviada a Firebase correctamente";
      });
    } catch (e) {
      setState(() {
        _estado = "Error al enviar ubicación: $e";
      });
    }
  }

  void _iniciarActualizacionPeriodica() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      await _enviarAFirebase();
      await _obtenerUbicacion();
    });
    setState(() {
      _estado = "🔁 Actualización automática cada 10 segundos iniciada";
    });
  }

  void _detenerActualizacion() {
    _timer?.cancel();
    setState(() {
      _estado = "⏹️ Actualización automática detenida";
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _verificarGPS();
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text("📍 Prueba de Geolocalización"),
        backgroundColor: Colors.brown,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Usuario: ${user?.email ?? 'No autenticado'}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.gps_fixed, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(
                    _servicioActivo
                        ? "GPS Activo ✅"
                        : "GPS Desactivado ❌ (actívalo en ajustes)",
                    style: TextStyle(
                      color: _servicioActivo ? Colors.green : Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (_posicionActual != null)
                Card(
                  color: Colors.brown.shade50,
                  child: ListTile(
                    leading: const Icon(Icons.location_on, color: Colors.brown),
                    title: Text(
                        "Lat: ${_posicionActual!.latitude}\nLng: ${_posicionActual!.longitude}"),
                    subtitle: Text(
                        "Precisión: ${_posicionActual!.accuracy.toStringAsFixed(2)} m"),
                  ),
                )
              else
                const Text(
                  "Aún no se ha obtenido una ubicación.",
                  style: TextStyle(color: Colors.grey),
                ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.gps_fixed),
                label: const Text("Obtener ubicación actual"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                onPressed: _obtenerUbicacion,
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                icon: const Icon(Icons.cloud_upload),
                label: const Text("Enviar ubicación a Firebase"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: _enviarAFirebase,
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                icon: const Icon(Icons.play_circle_fill),
                label: const Text("Iniciar actualización automática"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                onPressed: _iniciarActualizacionPeriodica,
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                icon: const Icon(Icons.stop_circle),
                label: const Text("Detener actualización automática"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: _detenerActualizacion,
              ),
              const SizedBox(height: 20),
              const Text(
                "Estado actual:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                _estado,
                style: const TextStyle(color: Colors.black87),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
