import 'package:flutter/material.dart';
import '../models/producto_model.dart';
import '../models/cart_item_model.dart';

class CartProvider with ChangeNotifier {
  final Map<String, CartItem> _items = {};

  Map<String, CartItem> get items => {..._items};

  int get itemCount => _items.length;

  double get totalPrice {
    var total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.subtotal;
    });
    return total;
  }

  void addItem(Producto producto) {
    // Verificación de seguridad para evitar errores si el ID es nulo.
    if (producto.id == null) return;

    if (_items.containsKey(producto.id)) {
      _items.update(
        producto.id!,
        (existingCartItem) => CartItem(
          producto: existingCartItem.producto,
          quantity: existingCartItem.quantity + 1,
        ),
      );
    } else {
      _items.putIfAbsent(
        producto.id!,
        () => CartItem(producto: producto),
      );
    }
    //UI que se actualice.
    notifyListeners();
  }

  void incrementItemQuantity(String productoId) {
    if (_items.containsKey(productoId)) {
      _items.update(productoId, (item) => CartItem(producto: item.producto, quantity: item.quantity + 1));
      notifyListeners();
    }
  }

  void decrementItemQuantity(String productoId) {
    if (!_items.containsKey(productoId)) return;
    if (_items[productoId]!.quantity > 1) {
       _items.update(productoId, (item) => CartItem(producto: item.producto, quantity: item.quantity - 1));
    } else {
      _items.remove(productoId);
    }
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}

