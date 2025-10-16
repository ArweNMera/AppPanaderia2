import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/producto_model.dart';
import 'producto_form_screen.dart';

class GestionarProductosScreen extends StatelessWidget {
  const GestionarProductosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestionar Productos'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('productos').orderBy('nombre').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              Producto producto = Producto.fromFirestore(snapshot.data!.docs[index]);
              
              return ListTile(
                leading: producto.imageUrl != null && producto.imageUrl!.isNotEmpty
                  ? Image.network(producto.imageUrl!, width: 50, height: 50, fit: BoxFit.cover, 
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image))
                  : const Icon(Icons.image_not_supported),
                title: Text(producto.nombre),
                subtitle: Text('S/ ${producto.precio.toStringAsFixed(2)} - ${producto.categoria}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (context) => ProductoFormScreen(producto: producto),
                        ));
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteProduct(context, producto.id!),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(
            builder: (context) => const ProductoFormScreen(),
          ));
        },
        backgroundColor: const Color(0xFF2E2A26),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Future<void> _deleteProduct(BuildContext context, String docId) async {
    // Diálogo de confirmación
    bool confirm = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmar Eliminación'),
          content: const Text('¿Estás seguro de que quieres eliminar este producto?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    ) ?? false;

    if (confirm) {
      try {
        await FirebaseFirestore.instance.collection('productos').doc(docId).delete();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Producto eliminado con éxito')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al eliminar el producto: $e')),
        );
      }
    }
  }
}

