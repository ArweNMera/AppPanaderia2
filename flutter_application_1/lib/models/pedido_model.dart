import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_item_model.dart';
import 'producto_model.dart';

class Pedido {
  final String? id;
  final String nombreCliente;
  final String direccionCliente;
  final List<CartItem> productos;
  final double total;
  final DateTime fecha;
  final String estado;

  Pedido({
    this.id,
    required this.nombreCliente,
    required this.direccionCliente,
    required this.productos,
    required this.total,
    required this.fecha,
    required this.estado,
  });

  // Convierte un objeto Pedido a un mapa para guardarlo en Firestore.
  Map<String, dynamic> toFirestore() {
    return {
      'nombreCliente': nombreCliente,
      'direccionCliente': direccionCliente,
      'productos': productos.map((item) => {
        'productoId': item.producto.id,
        'nombre': item.producto.nombre,
        'cantidad': item.quantity,
        'precioUnitario': item.producto.precio,
      }).toList(),
      'total': total,
      'fecha': Timestamp.fromDate(fecha),
      'estado': estado,
    };
  }

  // Esta fábrica crea un objeto Pedido a partir de un documento de Firestore.
  factory Pedido.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    // Verificación para asegurar que los datos no sean nulos.
    if (data == null) {
      throw Exception("El documento del pedido no contiene datos!");
    }

    final productosData = data['productos'] as List<dynamic>? ?? [];
    
    final productosList = productosData.map((itemData) {
      // Creamos un 'Producto' temporal con los datos guardados en el pedido.
      final productoTemporal = Producto(
        id: itemData['productoId'] ?? '',
        nombre: itemData['nombre'] ?? 'Producto no encontrado',
        descripcion: '', // No es necesario para el historial
        precio: (itemData['precioUnitario'] ?? 0.0).toDouble(),
        categoria: '', // No es necesario para el historial
      );
      return CartItem(
        producto: productoTemporal,
        quantity: itemData['cantidad'] ?? 0,
      );
    }).toList();

    return Pedido(
      id: doc.id,
      nombreCliente: data['nombreCliente'] ?? 'Sin nombre',
      direccionCliente: data['direccionCliente'] ?? 'Sin dirección',
      productos: productosList,
      total: (data['total'] ?? 0.0).toDouble(),
      fecha: (data['fecha'] as Timestamp? ?? Timestamp.now()).toDate(),
      estado: data['estado'] ?? 'Pendiente',
    );
  }
}

