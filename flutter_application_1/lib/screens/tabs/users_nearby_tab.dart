import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geoflutterfire2/geoflutterfire2.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class UsersNearbyTab extends StatefulWidget {
  const UsersNearbyTab({super.key});

  @override
  State<UsersNearbyTab> createState() => _UsersNearbyTabState();
}

class _UsersNearbyTabState extends State<UsersNearbyTab> {
  final GeoFlutterFire _geo = GeoFlutterFire();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  GoogleMapController? _mapController;
  Stream<List<DocumentSnapshot>>? _stream;
  Set<Marker> _markers = {};

  // Ubicación inicial (Lima, Perú). Se actualizará al GPS del usuario.
  LatLng? _center = const LatLng(-12.046374, -77.042793);
  double _radius = 20; // Radio de búsqueda en KM

  @override
  void initState() {
    super.initState();
    _centerUserLocation();
  }

  // Centra el mapa en la ubicación actual del usuario
  void _centerUserLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      setState(() {
        _center = LatLng(position.latitude, position.longitude);
        if (_mapController != null && _center != null) {
          _mapController!.animateCamera(CameraUpdate.newLatLng(_center!));
        }
        // Una vez que tenemos el centro, iniciamos la búsqueda
        _startSearch(position);
      });
    } catch (e) {
      debugPrint("Error centrando mapa: $e");
      // Si hay error, busca desde la ubicación por defecto
      _startSearch(null);
    }
  }

  // Inicia la búsqueda GeoQuery
  void _startSearch(Position? position) {
    // Ahora _center puede ser null, así que esta comprobación tiene sentido.
    if (position == null && _center == null) return;

    double lat = position?.latitude ?? _center!.latitude;
    double lng = position?.longitude ?? _center!.longitude;

    GeoFirePoint centerPoint = _geo.point(latitude: lat, longitude: lng);

    var collectionRef = _firestore.collection('users').where('showLocation', isEqualTo: true); // <-- Filtro de privacidad

    setState(() {
      _stream = _geo.collection(collectionRef: collectionRef).within(center: centerPoint, radius: _radius, field: 'location');
    });
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  // Actualiza los pines (Markers) en el mapa cuando llegan datos
  void _updateMarkers(List<DocumentSnapshot> documents, String currentUserId) {
    Set<Marker> markers = {};
    for (var doc in documents) {
      final data = doc.data() as Map<String, dynamic>;
      // No mostrar el pin del propio usuario
      if (doc.id == currentUserId) continue;

      final GeoPoint point = data['location']['geopoint'];
      final latLng = LatLng(point.latitude, point.longitude);

      markers.add(Marker(
        markerId: MarkerId(doc.id),
        position: latLng,
        infoWindow: InfoWindow(
          title: data['email'] ?? 'Usuario',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      ));
    }
    setState(() {
      _markers = markers;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final bool isVisible = authProvider.showLocation;
    final String currentUserId = authProvider.user?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cerca de Ti'),
      ),
      body: Column(
        children: [
          // --- 1. EL MAPA ---
          Expanded(
            flex: 2,
            child: GoogleMap(
              onMapCreated: _onMapCreated,
              initialCameraPosition: CameraPosition(
                target: _center ?? const LatLng(-12.046374, -77.042793),
                zoom: 12.0,
              ),
              markers: _markers, // Muestra los pines
              myLocationEnabled: true, // El "punto azul" del usuario
              myLocationButtonEnabled: true,
            ),
          ),
          // --- 2. LA LISTA DE RESULTADOS ---
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    "Usuarios encontrados (radio de ${_radius.toInt()} km)",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                if (!isVisible)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      "Tu ubicación está oculta. Actívala en tu perfil para ver a otros.",
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                Expanded(
                  child: StreamBuilder<List<DocumentSnapshot>>(
                    stream: _stream,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      }
                      if (!snapshot.hasData || snapshot.data!.isEmpty || !isVisible) {
                        return const Center(child: Text('No se encontraron usuarios cerca.'));
                      }

                      final documents = snapshot.data!;
                      // Actualizar los pines del mapa
                      _updateMarkers(documents, currentUserId);

                      return ListView.builder(
                        itemCount: documents.length,
                        itemBuilder: (context, index) {
                          final doc = documents[index];
                          final data = doc.data() as Map<String, dynamic>;
                          // No mostrar al propio usuario en la lista
                          if (doc.id == currentUserId) return Container();

                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            child: ListTile(
                              leading: const CircleAvatar(
                                child: Icon(Icons.person),
                              ),
                              title: Text(data['email'] ?? 'Usuario'),
                              // (Opcional) Mostrar distancia
                              // subtitle: Text('${doc.data()?['distance'].toStringAsFixed(2)} km de ti'),
                            ),
                          );
                        },
                      );
                    },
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