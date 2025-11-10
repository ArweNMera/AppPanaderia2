import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_item_model.dart';
import 'producto_model.dart';

class Pedido {
  final String? id;
  final String nombreCliente;
  final String telefonoCliente; // <-- CAMPO AÑADIDO
  final String? direccionCliente; // <-- CAMPO HECHO OPCIONAL
  final String deliveryMethod; // <-- CAMPO AÑADIDO (ej. "delivery" o "pickup")
  final List<CartItem> productos;
  final double total;
  final DateTime fecha;
  final String estado;
  final String clienteId;
  final String? couponCode;
  final double? discount;

  Pedido({
    this.id,
    required this.nombreCliente,
    required this.telefonoCliente, // <-- CAMPO AÑADIDO
    this.direccionCliente, // <-- CAMPO HECHO OPCIONAL
    required this.deliveryMethod, // <-- CAMPO AÑADIDO
    required this.productos,
    required this.total,
    required this.fecha,
    required this.estado,
    required this.clienteId,
    this.couponCode,
    this.discount,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'nombreCliente': nombreCliente,
      'telefonoCliente': telefonoCliente, // <-- CAMPO AÑADIDO
      'direccionCliente': direccionCliente,
      'deliveryMethod': deliveryMethod, // <-- CAMPO AÑADIDO
      'clienteId': clienteId,
      'productos': productos.map((item) => {
        'productoId': item.producto.id,
        'nombre': item.producto.nombre,
        'cantidad': item.quantity,
        'precioUnitario': item.producto.precio,
        'unit': item.producto.unit,
      }).toList(),
      'total': total,
      'fecha': Timestamp.fromDate(fecha),
      'estado': estado,
      'couponCode': couponCode,
      'discount': discount,
    };
  }

  factory Pedido.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) {
      throw Exception("El documento del pedido no contiene datos!");
    }

    final productosData = data['productos'] as List<dynamic>? ?? [];
    
    final productosList = productosData.map((itemData) {
      final productoTemporal = Producto(
        id: itemData['productoId'] ?? '',
        nombre: itemData['nombre'] ?? 'Producto no encontrado',
        descripcion: '',
        precio: (itemData['precioUnitario'] ?? 0.0).toDouble(),
        categoria: '',
        imageUrls: [],
        isNew: false,
        isOnSale: false,
        unit: itemData['unit'] ?? 'unidad',
      );
      return CartItem(
        producto: productoTemporal,
        quantity: itemData['cantidad'] ?? 0,
      );
    }).toList();

    return Pedido(
      id: doc.id,
      nombreCliente: data['nombreCliente'] ?? 'Sin nombre',
      telefonoCliente: data['telefonoCliente'] ?? 'No especificado', // <-- CAMPO AÑADIDO
      direccionCliente: data['direccionCliente'], // <-- CAMPO AÑADIDO
      deliveryMethod: data['deliveryMethod'] ?? 'delivery', // <-- CAMPO AÑADIDO
      clienteId: data['clienteId'] ?? '',
      productos: productosList,
      total: (data['total'] ?? 0.0).toDouble(),
      fecha: (data['fecha'] as Timestamp? ?? Timestamp.now()).toDate(),
      estado: data['estado'] ?? 'Pendiente',
      couponCode: data['couponCode'],
      discount: (data['discount'] ?? 0.0).toDouble(),
    );
  }
}