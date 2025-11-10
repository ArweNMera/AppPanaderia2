import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'location_service.dart'; // Importa el servicio anterior

class FirebaseLocationService {
  static final _db = FirebaseFirestore.instance;

  // tipo = "cliente" o "delivery"
  static Future<void> actualizarUbicacion(String userId, String tipo) async {
    try {
      Position pos = await LocationService.getCurrentLocation();

      await _db.collection('ubicaciones').doc('${tipo}_$userId').set({
        'lat': pos.latitude,
        'lng': pos.longitude,
        'tipo': tipo,
        'timestamp': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

    } catch (e) {
      // No hacer nada si el usuario deniega el permiso
      print("Error al actualizar ubicación: $e");
    }
  }

  // Función para borrar la ubicación (privacidad)
  static Future<void> borrarUbicacion(String userId, String tipo) async {
     await _db.collection('ubicaciones').doc('${tipo}_$userId').delete();
  }

  // Función para que el admin setee la ubicación de la panadería (ejecutar una vez)
  static Future<void> setearUbicacionPanaderia() async {
     await _db.collection('ubicaciones').doc('panaderia').set({
      'lat': -12.045, // <-- CAMBIA ESTO POR LA LATITUD DE TU TIENDA
      'lng': -77.042, // <-- CAMBIA ESTO POR LA LONGITUD DE TU TIENDA
      'tipo': "panaderia",
    }, SetOptions(merge: true));
    print("Ubicación de panadería actualizada");
  }
}