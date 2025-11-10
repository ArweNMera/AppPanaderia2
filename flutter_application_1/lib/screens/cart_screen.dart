import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Usamos un Consumer para que toda la pantalla se redibuje si cambia el cupón
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Tu Carrito'),
            actions: [
              if (cart.items.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete_sweep),
                  onPressed: () => _mostrarDialogoVaciarCarrito(context, cart),
                )
            ],
          ),
          body: cart.items.isEmpty
              ? const Center(
                  child: Text('Tu carrito está vacío.', style: TextStyle(fontSize: 20)),
                )
              : Column(
                  children: <Widget>[
                    // --- SECCIÓN DE RESUMEN DE PRECIOS ACTUALIZADA ---
                    _buildResumenPrecios(context, cart),
                    const SizedBox(height: 10),
                    // Lista de productos en el carrito
                    Expanded(
                      child: ListView.builder(
                        itemCount: cart.items.length,
                        itemBuilder: (ctx, i) {
                          final cartItem = cart.items.values.toList()[i];
                          final productId = cart.items.keys.toList()[i];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
                            child: ListTile(
                              leading: CircleAvatar(
                                child: Padding(
                                  padding: const EdgeInsets.all(5),
                                  child: FittedBox(
                                    child: Text('S/${cartItem.producto.precio.toStringAsFixed(2)}'),
                                  ),
                                ),
                              ),
                              title: Text(cartItem.producto.nombre),
                              subtitle: Text('Subtotal: S/ ${cartItem.subtotal.toStringAsFixed(2)}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  IconButton(icon: const Icon(Icons.remove), onPressed: () => cart.decrementItemQuantity(productId)),
                                  Text('${cartItem.quantity} x'),
                                  IconButton(icon: const Icon(Icons.add), onPressed: () => cart.incrementItemQuantity(productId)),
                                  IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => cart.removeItem(productId))
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    )
                  ],
                ),
        );
      },
    );
  }

  // --- NUEVO WIDGET: SECCIÓN DE CUPÓN Y RESUMEN ---
  Widget _buildResumenPrecios(BuildContext context, CartProvider cart) {
    final couponController = TextEditingController();
    final bool hasCoupon = cart.appliedCoupon != null;

    return Card(
      margin: const EdgeInsets.all(15),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // Campo para aplicar cupón
            if (!hasCoupon)
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: couponController,
                      decoration: const InputDecoration(labelText: 'Código de cupón'),
                      textCapitalization: TextCapitalization.characters,
                    ),
                  ),
                  const SizedBox(width: 10),
                  cart.isLoadingCoupon
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        child: const Text('Aplicar'),
                        onPressed: () async {
                          final code = couponController.text.trim();
                          if (code.isEmpty) return;
                          
                          final error = await cart.applyCoupon(code);
                          if (error != null && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(error), backgroundColor: Colors.red),
                            );
                          }
                        },
                      ),
                ],
              ),
            
            // --- Resumen de precios ---
            const SizedBox(height: 12),
            _buildPriceRow('Subtotal:', 'S/ ${cart.subtotal.toStringAsFixed(2)}'),
            
            if (hasCoupon)
              _buildPriceRow(
                'Descuento (${cart.appliedCoupon!.id}):', 
                '- S/ ${cart.discount.toStringAsFixed(2)}',
                color: Colors.green
              ),

            const Divider(height: 16, thickness: 1),

            _buildPriceRow(
              'Total:', 
              'S/ ${cart.totalPrice.toStringAsFixed(2)}',
              isTotal: true
            ),

            if (hasCoupon)
              TextButton.icon(
                icon: const Icon(Icons.cancel, size: 16, color: Colors.red),
                label: const Text('Quitar cupón', style: TextStyle(color: Colors.red)),
                onPressed: () {
                  cart.removeCoupon();
                },
              ),

            // Botón de Pagar
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text('PROCEDER AL PAGO', style: TextStyle(fontSize: 16)),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const CheckoutScreen()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget auxiliar para las filas de precios
  Widget _buildPriceRow(String title, String amount, {bool isTotal = false, Color? color}) {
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

  // Diálogo para vaciar carrito
  void _mostrarDialogoVaciarCarrito(BuildContext context, CartProvider cart) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Estás seguro?'),
        content: const Text('¿Quieres vaciar todos los productos del carrito?'),
        actions: <Widget>[
          TextButton(
            child: const Text('No'),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          TextButton(
            child: const Text('Sí'),
            onPressed: () {
              cart.clearCart();
              Navigator.of(ctx).pop();
            },
          )
        ],
      ),
    );
  }
}
