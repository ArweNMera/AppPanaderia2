import 'package:flutter/material.dart';
import '../utils/drive_helper.dart';

class ProductoCard extends StatelessWidget {
  final String nombre;
  final String descripcion;
  final double precio;
  final String? imageUrl;

  const ProductoCard({
    super.key,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    String? finalImageUrl;
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      if (imageUrl!.contains('drive.google.com')) {
        finalImageUrl = convertirEnlaceDriveADirecto(imageUrl!);
      } else {
        finalImageUrl = imageUrl;
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            child: (finalImageUrl != null)
                ? Image.network(
                    finalImageUrl,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 200,
                        color: const Color(0xFFF4F1ED),
                        child: const Center(child: CircularProgressIndicator()),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 200,
                        color: const Color(0xFFF4F1ED),
                        child: const Icon(Icons.bakery_dining_outlined, size: 50, color: Colors.grey),
                      );
                    },
                  )
                : Container(
                    height: 200,
                    color: const Color(0xFFF4F1ED),
                    child: const Icon(Icons.bakery_dining_outlined, size: 50, color: Colors.grey),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nombre, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(descripcion, style: Theme.of(context).textTheme.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis,),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'S/ ${precio.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E2A26),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E2A26),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      onPressed: () {},
                      child: const Text('AGREGAR'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
