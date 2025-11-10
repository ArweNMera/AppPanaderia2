import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pandelicia/providers/cart_provider.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badges;
import 'package:shimmer/shimmer.dart';
import '../../models/producto_model.dart';
import '../../widgets/producto_card.dart';
import '../cart_screen.dart';

class CatalogoTab extends StatefulWidget {
  const CatalogoTab({super.key});

  @override
  State<CatalogoTab> createState() => _CatalogoTabState();
}

class _CatalogoTabState extends State<CatalogoTab> {
  String _searchQuery = '';
  String _selectedCategory = 'Todos';
  final GlobalKey _cartIconKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PANADERÍA DELICIA'),
        actions: [
          Consumer<CartProvider>(
            builder: (_, cart, ch) => badges.Badge(
              position: badges.BadgePosition.topEnd(top: 0, end: 3),
              showBadge: cart.itemCount > 0,
              badgeContent: Text(
                cart.itemCount.toString(),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              child: ch!,
            ),
            child: IconButton(
              key: _cartIconKey,
              icon: const Icon(Icons.shopping_cart),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const CartScreen()),
                );
              },
            ),
          ),
          const SizedBox(width: 10),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Buscar pan, postres...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[200],
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          _buildCategoryFilter(),
          Expanded(child: _buildProductList()),
        ],
      ),
    );
  }

  // --- FILTRO DE CATEGORÍAS ---
  Widget _buildCategoryFilter() {
    const categories = ['Todos', 'Panes', 'Postres', 'Bebidas', 'Especialidades'];
    return SizedBox(
      height: 60,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: categories.map((c) => _buildCategoryChip(c, c)).toList(),
      ),
    );
  }

  Widget _buildCategoryChip(String category, String label) {
    final isSelected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedCategory = category;
          });
        },
        selectedColor: const Color(0xFF2E2A26),
        labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
        backgroundColor: Colors.white,
        shape: StadiumBorder(side: BorderSide(color: Colors.grey.shade300)),
      ),
    );
  }

  // --- LISTA DE PRODUCTOS ---
  Widget _buildProductList() {
    Query query = FirebaseFirestore.instance.collection('productos').orderBy('nombre');

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildShimmerLoading();
        }
        if (snapshot.hasError) {
          return const Center(child: Text('Error al cargar productos.'));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No hay productos disponibles.'));
        }

        var allProducts = snapshot.data!.docs.map((doc) => Producto.fromFirestore(doc)).toList();

        // --- Filtro de búsqueda ---
        final searchFiltered = _searchQuery.isEmpty
            ? allProducts
            : allProducts.where((p) => p.nombre.toLowerCase().contains(_searchQuery)).toList();

        // --- Filtro por categoría ---
        if (_searchQuery.isNotEmpty || _selectedCategory != 'Todos') {
          final finalFilteredList = _selectedCategory == 'Todos'
              ? searchFiltered
              : searchFiltered.where((p) => p.categoria == _selectedCategory).toList();

          if (finalFilteredList.isEmpty) {
            return const Center(child: Text('No se encontraron productos.'));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16.0,
              mainAxisSpacing: 16.0,
              childAspectRatio: 0.70,
            ),
            itemCount: finalFilteredList.length,
            itemBuilder: (context, index) {
              return ProductoCard(
                producto: finalFilteredList[index],
                cartIconKey: _cartIconKey,
              );
            },
          );
        }

        // --- Vista general por secciones ---
        final destacados = searchFiltered.where((p) => p.isNew || p.isOnSale).toList();
        final panes = searchFiltered.where((p) => p.categoria == 'Panes').toList();
        final postres = searchFiltered.where((p) => p.categoria == 'Postres').toList();
        final bebidas = searchFiltered.where((p) => p.categoria == 'Bebidas').toList();
        final especialidades = searchFiltered.where((p) => p.categoria == 'Especialidades').toList();

        return ListView(
          padding: const EdgeInsets.only(top: 16.0),
          children: [
            if (destacados.isNotEmpty) _buildHorizontalSection("Destacados", destacados),
            if (panes.isNotEmpty) _buildGridSection("Nuestros Panes", panes),
            if (postres.isNotEmpty) _buildGridSection("Nuestros Postres", postres),
            if (bebidas.isNotEmpty) _buildGridSection("Bebidas", bebidas),
            if (especialidades.isNotEmpty) _buildGridSection("Especialidades", especialidades),
          ],
        );
      },
    );
  }

  // --- SECCIONES ---
  Widget _buildHorizontalSection(String title, List<Producto> products) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 250,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            itemCount: products.length,
            itemBuilder: (context, index) {
              return SizedBox(
                width: 180,
                child: Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: ProductoCard(
                    producto: products[index],
                    cartIconKey: _cartIconKey,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildGridSection(String title, List<Producto> products) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16.0,
            mainAxisSpacing: 16.0,
            childAspectRatio: 0.70,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            return ProductoCard(
              producto: products[index],
              cartIconKey: _cartIconKey,
            );
          },
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  // --- CARGA CON SHIMMER ---
  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: GridView.builder(
        padding: const EdgeInsets.all(16.0),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16.0,
          mainAxisSpacing: 16.0,
          childAspectRatio: 0.70,
        ),
        itemCount: 8,
        itemBuilder: (context, index) {
          return Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 120, color: Colors.white),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(height: 16, width: 100, color: Colors.white),
                      const SizedBox(height: 4),
                      Container(height: 12, width: 60, color: Colors.white),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
