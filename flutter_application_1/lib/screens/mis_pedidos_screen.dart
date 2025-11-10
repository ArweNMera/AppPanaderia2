import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:timeline_tile/timeline_tile.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/auth_provider.dart';
import '../models/pedido_model.dart';
import 'mapa_tracking_screen.dart'; 

class MisPedidosScreen extends StatelessWidget {
  const MisPedidosScreen({super.key});

  // --- ¡FUNCIÓN ACTUALIZADA! ---
  Future<void> _launchGoogleMaps() async {
    const String latitud = "-12.045"; // <-- Latitud de tu Panadería
    const String longitud = "-77.042"; // <-- Longitud de tu Panadería

    // Esta URL abre Google Maps en modo "Direcciones".
    // Automáticamente usará el GPS del usuario como el origen.
    final Uri directionsUrl = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$latitud,$longitud'
    );

    try {
      // Intenta abrir la URL. url_launcher es lo suficientemente inteligente
      // para abrir la app de Google Maps si está instalada.
      if (await canLaunchUrl(directionsUrl)) {
        await launchUrl(directionsUrl, mode: LaunchMode.externalApplication);
      } else {
        // Fallback por si algo sale mal
        throw 'No se pudo abrir Google Maps';
      }
    } catch (e) {
      debugPrint('No se pudo abrir el mapa: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = Provider.of<AuthProvider>(context).user?.uid;

    if (userId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mis Pedidos')),
        body: const Center(child: Text('Inicia sesión para ver tus pedidos.')),
      );
    }

    final pedidosStream = FirebaseFirestore.instance
        .collection('pedidos')
        .where('clienteId', isEqualTo: userId)
        .orderBy('fecha', descending: true)
        .snapshots();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Pedidos'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: pedidosStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error al cargar pedidos: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('Aún no has realizado ningún pedido.', style: TextStyle(fontSize: 18, color: Colors.grey)),
            );
          }

          final pedidos = snapshot.data!.docs
              .map((doc) => Pedido.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>))
              .toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: pedidos.length,
            itemBuilder: (context, index) {
              return _buildPedidoCard(context, pedidos[index]);
            },
          );
        },
      ),
    );
  }

  Widget _buildPedidoCard(BuildContext context, Pedido pedido) {
    final formatFecha = DateFormat('dd/MM/yyyy - hh:mm a');
    final allSteps = ['Pendiente', 'En preparación', 'En camino', 'Completado'];
    
    int currentStep = allSteps.indexOf(pedido.estado);
    if (currentStep == -1) currentStep = 0;
    
    bool isCancelado = pedido.estado == 'Cancelado';

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        title: Text(
          'Pedido #${pedido.id!.substring(0, 6)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('Total: S/ ${pedido.total.toStringAsFixed(2)}'),
        trailing: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(formatFecha.format(pedido.fecha), style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            Chip(
              label: Text(pedido.estado, style: const TextStyle(color: Colors.white, fontSize: 12)),
              backgroundColor: isCancelado ? Colors.red : Colors.blue,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
            ),
          ],
        ),
        children: [
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isCancelado)
                  const ListTile(
                    leading: Icon(Icons.cancel, color: Colors.red),
                    title: Text('Pedido Cancelado', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                  )
                else
                  ..._buildTimeline(context, allSteps, currentStep),

                // Este widget de botón ahora llama a la función _launchGoogleMaps actualizada
                _buildContextualMapButton(context, pedido),
                
                const SizedBox(height: 16),
                const Text('Productos:', style: TextStyle(fontWeight: FontWeight.bold)),
                ...pedido.productos.map((item) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Text('${item.quantity}x'),
                  title: Text(item.producto.nombre),
                  trailing: Text('S/ ${item.subtotal.toStringAsFixed(2)}'),
                )).toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET DE BOTÓN INTELIGENTE (Sin cambios) ---
  Widget _buildContextualMapButton(BuildContext context, Pedido pedido) {
    // Caso 1: Es un delivery y está "En camino"
    if (pedido.deliveryMethod == 'delivery' && pedido.estado == 'En camino') {
      return Padding(
        padding: const EdgeInsets.only(top: 16.0),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.delivery_dining),
            label: const Text('Seguir mi Pedido en Vivo'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => MapaTrackingScreen(pedidoId: pedido.id!),
                ),
              );
            },
          ),
        ),
      );
    }
    
    // Caso 2: Es para recoger y está "Pendiente" o "En preparación"
    if (pedido.deliveryMethod == 'pickup' && (pedido.estado == 'Pendiente' || pedido.estado == 'En preparación')) {
      return Padding(
        padding: const EdgeInsets.only(top: 16.0),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.storefront),
            label: const Text('Cómo Llegar a la Tienda'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
            onPressed: _launchGoogleMaps, // Llama a la función de Google Maps actualizada
          ),
        ),
      );
    }

    // Caso 3: El pedido está completado, cancelado, etc. No muestra nada.
    return const SizedBox.shrink();
  }

  // --- WIDGET DE LÍNEA DE TIEMPO (Sin cambios) ---
  List<Widget> _buildTimeline(BuildContext context, List<String> steps, int currentStep) {
    return List.generate(steps.length, (index) {
      final step = steps[index];
      bool isCompleted = index < currentStep;
      bool isCurrent = index == currentStep;
      bool isFirst = index == 0;
      bool isLast = index == steps.length - 1;

      Color indicatorColor = isCompleted ? Colors.green : (isCurrent ? Colors.blue : Colors.grey.shade300);
      Color lineColor = isCompleted ? Colors.green : Colors.grey.shade300;
      Widget indicatorChild = isCompleted
          ? const Icon(Icons.check, color: Colors.white, size: 12.0)
          : (isCurrent
              ? const Icon(Icons.sync, color: Colors.white, size: 12.0)
              : Container());

      return TimelineTile(
        alignment: TimelineAlign.start,
        isFirst: isFirst,
        isLast: isLast,
        beforeLineStyle: LineStyle(color: lineColor, thickness: 2.5),
        indicatorStyle: IndicatorStyle(
          width: 20,
          height: 20,
          color: indicatorColor,
          indicator: indicatorChild,
        ),
        endChild: Padding(
          padding: const EdgeInsets.only(left: 12.0, bottom: 24.0, top: 4.0),
          child: Text(
            step,
            style: TextStyle(
              fontWeight: (isCurrent || isCompleted) ? FontWeight.bold : FontWeight.normal,
              color: (isCurrent || isCompleted) ? Colors.black87 : Colors.grey,
            ),
          ),
        ),
      );
    });
  }
}