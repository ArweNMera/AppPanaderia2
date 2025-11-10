import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pandelicia/providers/auth_provider.dart';
import 'tabs/catalogo_tab.dart';
import 'tabs/gestionar_tab.dart';
import 'tabs/perfil_tab.dart';
import 'tabs/users_nearby_tab.dart'; // <-- Importar la nueva pestaña del mapa

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  PageController _pageController = PageController();

  // Esta función ahora llamará a 'updateUserLocation' de tu AuthProvider
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _pageController.jumpToPage(index);
    
    // --- AQUÍ ES DONDE OCURRÍA EL ERROR ---
    // Esta llamada refresca la ubicación del usuario cada vez que cambia de pestaña
    Provider.of<AuthProvider>(context, listen: false).updateUserLocation();
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
    // Actualiza la ubicación la primera vez que entra a la app
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // --- Y AQUÍ TAMBIÉN ---
      Provider.of<AuthProvider>(context, listen: false).updateUserLocation();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final bool isAdmin = authProvider.isAdmin;

    final List<Widget> tabs = [
      const CatalogoTab(),
      const UsersNearbyTab(), // <-- Pestaña "Cerca de Ti"
      if (isAdmin) const GestionarTab(),
      const PerfilTab(),
    ];

    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: tabs,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: <BottomNavigationBarItem>[
          const BottomNavigationBarItem(
            icon: Icon(Icons.storefront),
            label: 'Catálogo',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined), // <-- Ícono de la nueva pestaña
            label: 'Cerca de Ti',
          ),
          if (isAdmin)
            const BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Gestionar',
            ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
        

        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFF4E342E),
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
      ),
    );
  }
}

