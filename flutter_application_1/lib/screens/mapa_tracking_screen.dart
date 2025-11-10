import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import '../utils/constants.dart'; // Asegúrate que contenga tu API Key

class MapaTrackingScreen extends StatefulWidget {
  final String pedidoId; // ID del pedido a rastrear

  const MapaTrackingScreen({super.key, required this.pedidoId});

  @override
  State<MapaTrackingScreen> createState() => _MapaTrackingScreenState();
}

class _MapaTrackingScreenState extends State<MapaTrackingScreen> {
  GoogleMapController? _mapController;
  final _ubicacionesRef = FirebaseFirestore.instance.collection('ubicaciones');
  StreamSubscription? _streamSubscription;

  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  String _estado = "Cargando ubicaciones...";

  // ✅ La API Key se pasa aquí directamente
  late final PolylinePoints _polylinePoints =
      PolylinePoints(apiKey: kGoogleMapsApiKey);

  static const _initialCamera = CameraPosition(
    target: LatLng(-12.045, -77.042), // 📍 Panadería inicial (Lima centro)
    zoom: 14,
  );

  @override
  void initState() {
    super.initState();
    _streamSubscription = _ubicacionesRef.snapshots().listen((snapshot) {
      _actualizarMapa(snapshot.docs);
    });
  }

  @override
  void dispose() {
    _streamSubscription?.cancel();
    super.dispose();
  }

  /// Actualiza marcadores, rutas y cámara
  void _actualizarMapa(List<QueryDocumentSnapshot> docs) async {
    if (docs.isEmpty) {
      setState(() {
        _estado = "Sin ubicaciones activas.";
      });
      return;
    }

    Set<Marker> markers = {};
    LatLng? clientePos;
    LatLng? panaderiaPos;
    LatLng? deliveryPos;

    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final tipo = data['tipo'];

      if (data['lat'] == null || data['lng'] == null) continue;
      final latLng = LatLng(data['lat'], data['lng']);

      double color;
      if (tipo == 'cliente') {
        color = BitmapDescriptor.hueBlue;
        clientePos = latLng;
      } else if (tipo == 'panaderia') {
        color = BitmapDescriptor.hueRed;
        panaderiaPos = latLng;
      } else if (tipo == 'delivery') {
        color = BitmapDescriptor.hueGreen;
        deliveryPos = latLng;
      } else {
        continue;
      }

      markers.add(
        Marker(
          markerId: MarkerId(doc.id),
          position: latLng,
          icon: BitmapDescriptor.defaultMarkerWithHue(color),
          infoWindow: InfoWindow(title: tipo.toUpperCase()),
        ),
      );
    }

    // --- Dibujar rutas ---
    Set<Polyline> polylines = {};
    if (deliveryPos != null && clientePos != null) {
      polylines.add(await _crearRuta(
        'delivery_a_cliente',
        deliveryPos,
        clientePos,
        Colors.green,
      ));
      _estado = "🛵 Delivery en camino hacia el cliente";
    } else if (panaderiaPos != null && clientePos != null) {
      polylines.add(await _crearRuta(
        'cliente_a_panaderia',
        clientePos,
        panaderiaPos,
        Colors.blue,
      ));
      _estado = "📍 Cliente y panadería visibles";
    } else if (clientePos != null) {
      _estado = "📍 Solo ubicación del cliente disponible";
    } else {
      _estado = "Sin ubicaciones visibles";
    }

    // --- Actualizar mapa y enfocar ---
    setState(() {
      _markers = markers;
      _polylines = polylines;
    });

    final targetPos = deliveryPos ?? clientePos ?? panaderiaPos;
    if (_mapController != null && targetPos != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(targetPos, 15),
      );
    }

    // Log para verificar
    print("Marcadores: ${markers.map((m) => m.markerId.value)}");
  }

  /// Genera la ruta entre dos puntos
  Future<Polyline> _crearRuta(
      String id, LatLng origen, LatLng destino, Color color) async {
    List<LatLng> polylineCoordinates = [];

    PolylineResult result = await _polylinePoints.getRouteBetweenCoordinates(
      request: PolylineRequest(
        origin: PointLatLng(origen.latitude, origen.longitude),
        destination: PointLatLng(destino.latitude, destino.longitude),
        mode: TravelMode.driving,
      ),
    );

    if (result.points.isNotEmpty) {
      for (var point in result.points) {
        polylineCoordinates.add(LatLng(point.latitude, point.longitude));
      }
    }

    return Polyline(
      polylineId: PolylineId(id),
      color: color,
      points: polylineCoordinates,
      width: 5,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Seguimiento en tiempo real"),
        backgroundColor: Colors.brown.shade700,
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: _initialCamera,
            markers: _markers,
            polylines: _polylines,
            onMapCreated: (controller) => _mapController = controller,
            myLocationButtonEnabled: true,
            myLocationEnabled: true,
          ),
          // 🟤 Indicador de estado arriba
          Positioned(
            top: 15,
            left: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                _estado,
                style: const TextStyle(
                  color: Colors.brown,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
