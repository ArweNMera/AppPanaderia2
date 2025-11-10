import 'package:flutter/material.dart';
import 'package:pandelicia/models/producto_model.dart';
import 'package:pandelicia/providers/auth_provider.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:intl/intl.dart';
import '../models/review_model.dart';
import '../providers/cart_provider.dart';
import '../utils/drive_helper.dart';
import 'add_review_screen.dart';
import '../widgets/related_products_list.dart';

class ProductoDetailScreen extends StatefulWidget {
  final Producto producto;
  const ProductoDetailScreen({super.key, required this.producto});
  @override
  State<ProductoDetailScreen> createState() => _ProductoDetailScreenState();
}

class _ProductoDetailScreenState extends State<ProductoDetailScreen> {
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final producto = widget.producto;
    final heroTag = producto.id ?? producto.nombre;

    return Scaffold(
      appBar: AppBar(
        title: Text(producto.nombre),
        actions: [
          Consumer<AuthProvider>(
            builder: (context, auth, child) {
              final bool isFav = producto.id != null ? auth.isFavorite(producto.id!) : false;
              return IconButton(
                icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.red : null),
                onPressed: () {
                  if (producto.id != null) auth.toggleFavorite(producto.id!);
                },
              );
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Sección del Carrusel de Imágenes ---
            Stack(
              alignment: Alignment.bottomCenter,
              children: [
                SizedBox(
                  height: 300,
                  child: Hero(
                    tag: heroTag,
                    child: PageView.builder(
                      itemCount: producto.imageUrls.isEmpty ? 1 : producto.imageUrls.length,
                      onPageChanged: (index) => setState(() => _currentPage = index),
                      itemBuilder: (context, index) {
                        if (producto.imageUrls.isEmpty) {
                          return Container(
                            color: const Color(0xFFF4F1ED),
                            child: const Icon(Icons.bakery_dining_outlined, size: 100, color: Colors.grey),
                          );
                        }
                        
                        String? finalImageUrl;
                        final url = producto.imageUrls[index];
                        if (url.contains('drive.google.com')) {
                          finalImageUrl = convertirEnlaceDriveADirecto(url);
                        } else {
                          finalImageUrl = url;
                        }

                        return Image.network(
                          finalImageUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              color: const Color(0xFFF4F1ED),
                              child: const Center(child: CircularProgressIndicator()),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: const Color(0xFFF4F1ED),
                              child: const Icon(Icons.broken_image, size: 100, color: Colors.grey),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
                if (producto.imageUrls.length > 1)
                  Positioned(
                    bottom: 10,
                    child: _buildPageIndicator(producto.imageUrls.length),
                  ),
              ],
            ),
            
            // --- Sección de Detalles y Botón de Compra ---
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.nombre,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Chip(
                    label: Text(producto.categoria),
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // --- PRECIO ACTUALIZADO ---
                      Text(
                        'S/ ${producto.precio.toStringAsFixed(2)} / ${producto.unit}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2E2A26),
                        ),
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.add_shopping_cart),
                        label: const Text('AGREGAR'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E2A26),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        onPressed: () {
                          cart.addItem(producto);
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${producto.nombre} agregado al carrito.'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  
                  // --- DESCRIPCIÓN ESTRUCTURADA ---
                  if(producto.descripcion.isNotEmpty)
                    _buildDetailSection('Descripción', producto.descripcion),
                ],
              ),
            ),

            // --- Sección de Reseñas ---
            const Divider(thickness: 8.0, height: 32.0),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'Calificaciones y Reseñas',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            _buildReviewsSection(context, producto.id!),

            // --- Sección de Productos Relacionados ---
            const Divider(thickness: 8.0, height: 32.0),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'También te podría interesar',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            if (producto.id != null)
              RelatedProductsList(
                category: producto.categoria,
                currentProductId: producto.id!,
              ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // --- WIDGET AUXILIAR PARA SECCIONES DE DETALLE ---
  Widget _buildDetailSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const Divider(height: 20),
        Text(
          content,
          style: const TextStyle(fontSize: 16, height: 1.5),
        ),
      ],
    );
  }

  // --- WIDGET PARA LOS "PUNTITOS" ---
  Widget _buildPageIndicator(int pageCount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(pageCount, (index) {
        return Container(
          width: 8.0,
          height: 8.0,
          margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _currentPage == index
                ? Colors.white
                : Colors.white.withOpacity(0.4),
          ),
        );
      }),
    );
  }

  // --- WIDGET PARA MOSTRAR RESEÑAS ---
  Widget _buildReviewsSection(BuildContext context, String productId) {
    final reviewsStream = FirebaseFirestore.instance
        .collection('reviews')
        .where('productId', isEqualTo: productId)
        .orderBy('timestamp', descending: true)
        .snapshots();

    return StreamBuilder<QuerySnapshot>(
      stream: reviewsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: Padding(
            padding: EdgeInsets.all(16.0),
            child: CircularProgressIndicator(),
          ));
        }
        if (snapshot.hasError) {
          return const Center(child: Text('Error al cargar reseñas.'));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const Text('Este producto aún no tiene reseñas.'),
                const SizedBox(height: 16),
                ElevatedButton(
                  child: const Text('Sé el primero en opinar'),
                  onPressed: () {
                    final authProvider = Provider.of<AuthProvider>(context, listen: false);
                    if (authProvider.isAuthenticated) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => AddReviewScreen(productId: productId),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Debes iniciar sesión para opinar.'), backgroundColor: Colors.red),
                      );
                    }
                  },
                ),
              ],
            ),
          );
        }

        final reviews = snapshot.data!.docs
            .map((doc) => Review.fromFirestore(doc))
            .toList();
        
        final double avgRating = reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(avgRating.toStringAsFixed(1), style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RatingBar.builder(
                        initialRating: avgRating,
                        minRating: 1,
                        direction: Axis.horizontal,
                        allowHalfRating: true,
                        itemCount: 5,
                        itemSize: 20.0,
                        ignoreGestures: true,
                        itemBuilder: (context, _) => const Icon(Icons.star, color: Colors.amber),
                        onRatingUpdate: (rating) {},
                      ),
                      Text('Basado en ${reviews.length} reseña(s)'),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  child: const Text('Escribe tu opinión'),
                  onPressed: () {
                    final authProvider = Provider.of<AuthProvider>(context, listen: false);
                    if (authProvider.isAuthenticated) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => AddReviewScreen(productId: productId),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Debes iniciar sesión para opinar.'), backgroundColor: Colors.red),
                      );
                    }
                  },
                ),
              ),
              const Divider(height: 32),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: reviews.length,
                itemBuilder: (context, index) {
                  final review = reviews[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12.0),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RatingBar.builder(
                            initialRating: review.rating,
                            itemCount: 5,
                            itemSize: 16.0,
                            ignoreGestures: true,
                            itemBuilder: (context, _) => const Icon(Icons.star, color: Colors.amber),
                            onRatingUpdate: (rating) {},
                          ),
                          const SizedBox(height: 8),
                          if (review.comment.isNotEmpty)
                            Text(review.comment, style: const TextStyle(fontSize: 15)),
                          const SizedBox(height: 8),
                          Text(
                            'Por: ${review.userEmail.split('@')[0]} - ${DateFormat('dd/MM/yyyy').format(review.timestamp.toDate())}',
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}