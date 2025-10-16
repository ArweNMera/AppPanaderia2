import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/producto_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PIDE AQUÍ'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_basket_outlined),
            onPressed: () { /* Lógica para el carrito */ },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Mantenemos StreamBuilder para actualizaciones en tiempo real
        stream: FirebaseFirestore.instance.collection('productos').orderBy('nombre').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No hay productos disponibles.'),
            );
          }

          final productos = snapshot.data!.docs;

          return ListView.builder(
            itemCount: productos.length,
            itemBuilder: (context, index) {
              final data = productos[index].data() as Map<String, dynamic>;
              
              return ProductoCard(
                nombre: data['nombre'] ?? 'Sin nombre',
                descripcion: data['descripcion'] ?? 'Sin descripción',
                precio: (data['precio'] ?? 0.0).toDouble(),
                imageUrl: data['imageUrl'],
              );
            },
          );
        },
      ),
    );
  }
}
