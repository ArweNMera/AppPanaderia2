import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/pedido_model.dart';

class PedidoDetalleScreen extends StatelessWidget {
  final Pedido pedido;

  const PedidoDetalleScreen({super.key, required this.pedido});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del Pedido'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sección de Datos del Cliente
            Card(
              child: ListTile(
                title: Text(pedido.nombreCliente),
                subtitle: Text(pedido.direccionCliente),
                leading: const Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),
            // Sección de Datos del Pedido
            Card(
              child: ListTile(
                title: Text('Pedido #${pedido.id?.substring(0, 6) ?? ''}'),
                subtitle: Text('Realizado el ${DateFormat('dd/MM/yyyy').format(pedido.fecha)} a las ${DateFormat('hh:mm a').format(pedido.fecha)}'),
                leading: const Icon(Icons.receipt_long),
              ),
            ),
            const SizedBox(height: 24),
            // Lista de Productos
            const Text('Productos Comprados', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: pedido.productos.length,
              itemBuilder: (context, index) {
                final item = pedido.productos[index];
                return ListTile(
                  title: Text(item.producto.nombre),
                  subtitle: Text('${item.quantity} x S/ ${item.producto.precio.toStringAsFixed(2)}'),
                  trailing: Text('S/ ${item.subtotal.toStringAsFixed(2)}'),
                );
              },
            ),
            const Divider(),
            // Total
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  'Total: S/ ${pedido.total.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
