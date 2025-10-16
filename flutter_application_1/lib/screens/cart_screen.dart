import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tu Carrito'),
        // Usamos un Consumer aquí también para que el botón solo aparezca cuando hay items.
        actions: [
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              if (cart.items.isEmpty) {
                return const SizedBox.shrink(); // No muestra nada si el carrito está vacío.
              }
              return IconButton(
                icon: const Icon(Icons.delete_sweep),
                onPressed: () {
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
                            Provider.of<CartProvider>(context, listen: false).clearCart();
                            Navigator.of(ctx).pop();
                          },
                        )
                      ],
                    ),
                  );
                },
              );
            },
          )
        ],
      ),
      // --- CAMBIO PRINCIPAL APLICADO AQUÍ ---
      // Usamos un widget Consumer que escucha específicamente a CartProvider.
      // El 'builder' se volverá a ejecutar cada vez que llames a notifyListeners() en el provider.
      body: Consumer<CartProvider>(
        builder: (context, cart, child) {
          if (cart.items.isEmpty) {
            // 'child' es el widget que definimos abajo, para no reconstruirlo innecesariamente.
            return child!;
          } else {
            return Column(
              children: <Widget>[
                Card(
                  margin: const EdgeInsets.all(15),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        const Text('Total', style: TextStyle(fontSize: 20)),
                        const Spacer(),
                        Chip(
                          label: Text(
                            'S/ ${cart.totalPrice.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: Theme.of(context).primaryTextTheme.titleLarge?.color,
                            ),
                          ),
                          backgroundColor: Theme.of(context).primaryColor,
                        ),
                        TextButton(
                          child: const Text('PROCEDER AL PAGO'),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const CheckoutScreen(),
                              ),
                            );
                          },
                        )
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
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
                              IconButton(
                                icon: const Icon(Icons.remove),
                                onPressed: () => cart.decrementItemQuantity(productId),
                              ),
                              Text('${cartItem.quantity} x'),
                              IconButton(
                                icon: const Icon(Icons.add),
                                onPressed: () => cart.incrementItemQuantity(productId),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => cart.removeItem(productId),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                )
              ],
            );
          }
        },
        // Este widget se pasa al 'builder' como 'child'. Es útil para widgets
        // que no necesitan cambiar cuando el estado cambia, optimizando el rendimiento.
        child: const Center(
          child: Text(
            'Tu carrito está vacío.',
            style: TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }
}

