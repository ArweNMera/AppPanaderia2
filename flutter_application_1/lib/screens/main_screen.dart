import 'package:flutter/material.dart';
import 'package:pandelicia/providers/cart_provider.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badges;
import 'tabs/catalogo_tab.dart';
import 'tabs/gestionar_tab.dart';
import 'cart_screen.dart'; // Importamos la pantalla del carrito

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // --- CAMBIO APLICADO AQUÍ ---
  // Agregamos la pantalla del carrito a nuestra lista de páginas.
  static const List<Widget> _pages = <Widget>[
    CatalogoTab(),
    CartScreen(), // Nueva pantalla del carrito en el medio
    GestionarTab(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _pages.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        // --- Y TAMBIÉN AQUÍ ---
        items: <BottomNavigationBarItem>[
          const BottomNavigationBarItem(
            icon: Icon(Icons.store),
            label: 'Catálogo',
          ),
          // Nuevo ítem para el carrito de compras
          BottomNavigationBarItem(
            icon: Consumer<CartProvider>(
              builder: (_, cart, ch) => badges.Badge(
                badgeContent: Text(
                  cart.itemCount.toString(),
                  style: const TextStyle(color: Colors.white),
                ),
                showBadge: cart.itemCount > 0,
                child: ch!,
              ),
              child: const Icon(Icons.shopping_cart),
            ),
            label: 'Carrito',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Gestionar',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}

