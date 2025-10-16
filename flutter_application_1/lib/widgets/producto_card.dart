import 'package:flutter/material.dart';
import 'package:pandelicia/models/producto_model.dart';
import 'package:pandelicia/providers/cart_provider.dart';
import 'package:provider/provider.dart';
import '../utils/drive_helper.dart';

class ProductoCard extends StatelessWidget {
  final Producto producto;

  const ProductoCard({super.key, required this.producto});

  @override
  Widget build(BuildContext context) {
    // Obtenemos la instancia del CartProvider. Usamos 'listen: false' porque
    // solo vamos a llamar a un método y no necesitamos que este widget se redibuje
    // cuando cambie el estado del carrito.
    final cart = Provider.of<CartProvider>(context, listen: false);

    String? finalImageUrl;
    if (producto.imageUrl != null && producto.imageUrl!.isNotEmpty) {
      if (producto.imageUrl!.contains('drive.google.com')) {
        finalImageUrl = convertirEnlaceDriveADirecto(producto.imageUrl!);
      } else {
        finalImageUrl = producto.imageUrl;
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            child: (finalImageUrl != null)
                ? Image.network(
                    finalImageUrl,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : Container(
                    height: 200,
                    color: const Color(0xFFF4F1ED),
                    child: const Icon(Icons.bakery_dining_outlined, size: 50, color: Colors.grey),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(producto.nombre, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 24)),
                const SizedBox(height: 4),
                Text(producto.categoria, style: TextStyle(color: Colors.grey[600], fontStyle: FontStyle.italic)),
                const SizedBox(height: 8),
                Text(
                  producto.descripcion, 
                  style: Theme.of(context).textTheme.bodyMedium, 
                  maxLines: 2, 
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'S/ ${producto.precio.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E2A26),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E2A26),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      // --- LÓGICA AGREGADA AQUÍ ---
                      onPressed: () {
                        // 1. Llamamos al método addItem del provider para agregar el producto.
                        cart.addItem(producto);

                        // 2. Mostramos una notificación (SnackBar) para dar feedback al usuario.
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${producto.nombre} agregado al carrito.'),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                      child: const Text('AGREGAR'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

