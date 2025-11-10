import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../models/pedido_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _direccionController = TextEditingController();
  final _telefonoController = TextEditingController();
  late TextEditingController _emailController;

  bool _isLoading = false;
  bool _isLoadingLocation = false;
  
  int _deliveryMethodIndex = 0; 

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    _emailController = TextEditingController(text: authProvider.user?.email ?? '');
    _nombreController.text = authProvider.user?.displayName ?? '';
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _direccionController.dispose();
    _telefonoController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Los servicios de ubicación están desactivados.');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Los permisos de ubicación fueron denegados.');
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        throw Exception('Los permisos de ubicación están denegados permanentemente.');
      } 

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high
      );
      
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude, 
        position.longitude
      );

      if (placemarks.isNotEmpty) {
        Placemark placemark = placemarks[0];
        String address = '${placemark.street}, ${placemark.locality}, ${placemark.subAdministrativeArea}';
        _direccionController.text = address;
      } else {
        throw Exception('No se pudo encontrar una dirección.');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()), 
            backgroundColor: Colors.red
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingLocation = false);
    }
  }

  Future<void> _realizarPedido() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    final isDelivery = _deliveryMethodIndex == 0;
    if (isDelivery && _direccionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, ingresa tu dirección de entrega.'), 
          backgroundColor: Colors.red
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    
    final cart = Provider.of<CartProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.user?.uid;

    if (userId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error: Usuario no identificado.'), 
            backgroundColor: Colors.red
          ),
        );
      }
      setState(() => _isLoading = false);
      return;
    }

    final nuevoPedido = Pedido(
      nombreCliente: _nombreController.text,
      telefonoCliente: _telefonoController.text,
      deliveryMethod: isDelivery ? 'delivery' : 'pickup',
      direccionCliente: isDelivery ? _direccionController.text : null,
      productos: cart.items.values.toList(),
      total: cart.totalPrice,
      fecha: DateTime.now(),
      estado: 'Pendiente',
      clienteId: userId,
      couponCode: cart.appliedCoupon?.id,
      discount: cart.discount,
    );

    try {
      await FirebaseFirestore.instance
          .collection('pedidos')
          .add(nuevoPedido.toFirestore());
      cart.clearCart();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Pedido realizado con éxito!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No se pudo realizar el pedido: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final isDelivery = _deliveryMethodIndex == 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Finalizar Compra'),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- 1. RESUMEN DE PAGO ---
                _buildSectionTitle('Resumen de Pago'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        _buildPriceRow(
                          'Subtotal:', 
                          'S/ ${cart.subtotal.toStringAsFixed(2)}'
                        ),
                        if (cart.appliedCoupon != null)
                          _buildPriceRow(
                            'Descuento (${cart.appliedCoupon!.id}):', 
                            '- S/ ${cart.discount.toStringAsFixed(2)}',
                            color: Colors.green
                          ),
                        const Divider(height: 16),
                        _buildPriceRow(
                          'Total a Pagar:', 
                          'S/ ${cart.totalPrice.toStringAsFixed(2)}',
                          isTotal: true
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // --- 2. MÉTODO DE ENTREGA ---
                _buildSectionTitle('Método de Entrega'),
                SizedBox(
                  width: double.infinity,
                  child: ToggleButtons(
                    isSelected: [
                      _deliveryMethodIndex == 0, 
                      _deliveryMethodIndex == 1
                    ],
                    onPressed: (index) {
                      setState(() {
                        _deliveryMethodIndex = index;
                      });
                    },
                    borderRadius: BorderRadius.circular(8.0),
                    fillColor: Theme.of(context).primaryColor.withOpacity(0.1),
                    selectedColor: Theme.of(context).primaryColor,
                    constraints: const BoxConstraints(minHeight: 50.0),
                    direction: Axis.vertical,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.delivery_dining),
                            SizedBox(width: 8),
                            Text('Entrega a Domicilio'),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.storefront),
                            SizedBox(width: 8),
                            Text('Recoger en Tienda'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                // --- TARJETA DE TIEMPO ESTIMADO ---
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                  child: _buildTimeEstimateCard(isDelivery),
                ),
                
                const SizedBox(height: 24),

                // --- 3. DATOS DE CONTACTO ---
                _buildSectionTitle('Tus Datos'),
                Form(
                  key: _formKey,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _emailController,
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              prefixIcon: Icon(Icons.email),
                            ),
                            enabled: false,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _nombreController,
                            decoration: const InputDecoration(
                              labelText: 'Nombre Completo',
                              prefixIcon: Icon(Icons.person),
                            ),
                            validator: (value) => 
                              value!.isEmpty ? 'Por favor, ingresa tu nombre' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _telefonoController,
                            decoration: const InputDecoration(
                              labelText: 'Teléfono de Contacto',
                              prefixIcon: Icon(Icons.phone),
                            ),
                            keyboardType: TextInputType.phone,
                            validator: (value) => 
                              value!.isEmpty ? 'Por favor, ingresa tu teléfono' : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                // --- 4. SECCIÓN CONDICIONAL DE ENTREGA ---
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: isDelivery 
                      ? _buildDeliverySection()
                      : _buildPickupSection(),
                ),
                
                const SizedBox(height: 32),
                
                // --- 5. BOTÓN DE CONFIRMAR ---
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _realizarPedido,
                    child: const Text('CONFIRMAR PEDIDO'),
                  ),
                )
              ],
            ),
          ),
    );
  }

  // --- WIDGETS AUXILIARES ---

  Widget _buildTimeEstimateCard(bool isDelivery) {
    return Card(
      key: ValueKey(isDelivery ? 'delivery' : 'pickup'),
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Icon(Icons.timer, color: Colors.blue[800]),
            const SizedBox(width: 12),
            Text(
              isDelivery 
                ? 'Tiempo de entrega estimado: 40 min'
                : 'Tiempo de recojo estimado: 10 min',
              style: TextStyle(
                fontWeight: FontWeight.bold, 
                color: Colors.blue[800]
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title, 
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)
      ),
    );
  }

  Widget _buildDeliverySection() {
    return Column(
      key: const ValueKey('delivery_section'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Dirección de Entrega'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _direccionController,
                    decoration: const InputDecoration(
                      labelText: 'Ingresa tu dirección'
                    ),
                  ),
                ),
                _isLoadingLocation 
                  ? const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: SizedBox(
                        width: 24, 
                        height: 24, 
                        child: CircularProgressIndicator(strokeWidth: 2)
                      ),
                    )
                  : IconButton(
                      icon: const Icon(Icons.my_location),
                      tooltip: 'Usar mi ubicación actual',
                      onPressed: _getCurrentLocation,
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPickupSection() {
    return Column(
      key: const ValueKey('pickup_section'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Información de Recojo'),
        Card(
          child: ListTile(
            leading: Icon(
              Icons.storefront, 
              color: Theme.of(context).primaryColor, 
              size: 40
            ),
            title: const Text(
              'PanDelicia - Sede Principal', 
              style: TextStyle(fontWeight: FontWeight.bold)
            ),
            subtitle: const Text(
              'Av. Arequipa 123, Miraflores\nLunes a Sábado - 8:00 AM a 9:00 PM'
            ),
            isThreeLine: true,
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow(
    String title, 
    String amount, 
    {bool isTotal = false, Color? color}
  ) {
    final style = TextStyle(
      fontSize: isTotal ? 20 : 16,
      fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
      color: color,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: style),
          Text(amount, style: style),
        ],
      ),
    );
  }
}