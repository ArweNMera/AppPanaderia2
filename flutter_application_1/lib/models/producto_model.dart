import 'package:cloud_firestore/cloud_firestore.dart';

class Producto {
  final String? id; // El ID debe ser parte del objeto.
  final String nombre;
  final String descripcion;
  final double precio;
  final String? imageUrl;
  final String categoria;

  Producto({
    this.id,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    this.imageUrl,
    required this.categoria,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'imageUrl': imageUrl,
      'categoria': categoria,
    };
  }

  factory Producto.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?; // Conversión segura
    
    if (data == null) throw "El documento del producto está vacío";

    return Producto(
      id: doc.id,
      nombre: data['nombre'] ?? '',
      descripcion: data['descripcion'] ?? '',
      precio: (data['precio'] ?? 0.0).toDouble(),
      imageUrl: data['imageUrl'],
      categoria: data['categoria'] ?? 'General',
    );
  }
}

