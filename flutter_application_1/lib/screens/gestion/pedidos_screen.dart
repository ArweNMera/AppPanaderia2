import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../models/pedido_model.dart';
import 'pedido_detalle_screen.dart';

class PedidosScreen extends StatelessWidget {
  const PedidosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Pedidos'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        // Escuchamos la colección de pedidos, ordenados por fecha más reciente.
        stream: FirebaseFirestore.instance
            .collection('pedidos')
            .orderBy('fecha', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No hay pedidos registrados.'));
          }

          final pedidos = snapshot.data!.docs
              .map((doc) => Pedido.fromFirestore(doc))
              .toList();

          return ListView.builder(
            itemCount: pedidos.length,
            itemBuilder: (context, index) {
              final pedido = pedidos[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                child: ListTile(
                  title: Text('Cliente: ${pedido.nombreCliente}'),
                  subtitle: Text('Fecha: ${DateFormat('dd/MM/yyyy, hh:mm a').format(pedido.fecha)}'),
                  trailing: Text(
                    'S/ ${pedido.total.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onTap: () {
                    // Navegamos a la pantalla de detalle del pedido.
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => PedidoDetalleScreen(pedido: pedido),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
