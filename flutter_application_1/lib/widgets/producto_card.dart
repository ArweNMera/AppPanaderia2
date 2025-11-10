import 'package:flutter/material.dart';
import 'package:pandelicia/models/producto_model.dart';
import 'package:pandelicia/providers/auth_provider.dart';
import 'package:pandelicia/providers/cart_provider.dart';
import 'package:pandelicia/screens/producto_detail_screen.dart';
import 'package:provider/provider.dart';
import '../utils/drive_helper.dart';

class ProductoCard extends StatefulWidget {
  final Producto producto;
  final GlobalKey cartIconKey;

  const ProductoCard({
    super.key,
    required this.producto,
    required this.cartIconKey,
  });

  @override
  State<ProductoCard> createState() => _ProductoCardState();
}

class _ProductoCardState extends State<ProductoCard> with SingleTickerProviderStateMixin {
  late final AnimationController _bumpController;
  late final Animation<double> _bumpAnimation;
  bool _isAdded = false;
  bool _showMiniCart = false;

  @override
  void initState() {
    super.initState();
    _bumpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _bumpAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _bumpController, curve: Curves.easeOut),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _bumpController.reverse();
        }
      });
  }

  @override
  void dispose() {
    _bumpController.dispose();
    super.dispose();
  }

  void _onAddToCart(GlobalKey iconKey) {
    final cart = Provider.of<CartProvider>(context, listen: false);
    cart.addItem(widget.producto);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${widget.producto.nombre} agregado al carrito.'),
          duration: const Duration(seconds: 2),
        ),
      );

    _startFlyingCartAnimation(iconKey);

    if (_isAdded) {
      _bumpController.forward();
      setState(() => _showMiniCart = true);
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _showMiniCart = false);
      });
    } else {
      setState(() => _isAdded = true);
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) setState(() => _isAdded = false);
      });
    }
  }

  void _startFlyingCartAnimation(GlobalKey iconKey) {
    final overlay = Overlay.of(context);
    final RenderBox? startBox = iconKey.currentContext?.findRenderObject() as RenderBox?;
    final startOffset = startBox?.localToGlobal(Offset.zero) ?? Offset.zero;
    final RenderBox? endBox = widget.cartIconKey.currentContext?.findRenderObject() as RenderBox?;
    final endOffset = endBox?.localToGlobal(Offset.zero) ?? Offset.zero;

    final entry = OverlayEntry(builder: (context) {
      return _FlyingCart(
        start: startOffset,
        end: endOffset,
      );
    });
    overlay.insert(entry);
    Future.delayed(const Duration(milliseconds: 800), () => entry.remove());
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? firstImageUrl = widget.producto.imageUrls.isNotEmpty
        ? widget.producto.imageUrls.first
        : null;

    String? finalImageUrl;
    if (firstImageUrl != null && firstImageUrl.isNotEmpty) {
      if (firstImageUrl.contains('drive.google.com')) {
        finalImageUrl = convertirEnlaceDriveADirecto(firstImageUrl);
      } else {
        finalImageUrl = firstImageUrl;
      }
    }

    final heroTag = widget.producto.id ?? widget.producto.nombre;
    final iconKey = GlobalKey();

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProductoDetailScreen(producto: widget.producto),
          ),
        );
      },
      child: Card(
        elevation: 2,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Hero(
                  tag: heroTag,
                  child: (finalImageUrl != null && finalImageUrl.isNotEmpty)
                      ? Image.network(
                          finalImageUrl,
                          height: 120,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox(
                            height: 120,
                            child: Icon(Icons.bakery_dining_outlined, size: 40, color: Colors.grey),
                          ),
                        )
                      : const SizedBox(
                          height: 120,
                          child: Icon(Icons.bakery_dining_outlined, size: 40, color: Colors.grey),
                        ),
                ),
                Positioned(
                  top: 8,
                  left: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.producto.isOnSale)
                        _buildBadge('OFERTA', Colors.redAccent),
                      if (widget.producto.isNew) ...[
                        if (widget.producto.isOnSale) const SizedBox(height: 4),
                        _buildBadge('NUEVO', Colors.blueAccent),
                      ],
                    ],
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: Consumer<AuthProvider>(
                    builder: (context, auth, child) {
                      final bool isFav = widget.producto.id != null ? auth.isFavorite(widget.producto.id!) : false;
                      return IconButton(
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? Colors.red : Colors.white,
                        ),
                        onPressed: () {
                          if (widget.producto.id != null) {
                            auth.toggleFavorite(widget.producto.id!);
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
            
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.producto.nombre,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    widget.producto.categoria,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  
                  // --- FILA DE PRECIO Y BOTÓN ACTUALIZADA ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // --- PRECIO ACTUALIZADO ---
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'S/ ${widget.producto.precio.toStringAsFixed(2)} / ${widget.producto.unit}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Color(0xFF2E2A26),
                            ),
                          ),
                        ),
                      ),
                      
                      // --- BOTÓN DE CARRITO (sin cambios) ---
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          ScaleTransition(
                            scale: _bumpAnimation,
                            child: IconButton(
                              key: iconKey,
                              onPressed: () => _onAddToCart(iconKey),
                              icon: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                transitionBuilder: (child, animation) =>
                                    ScaleTransition(scale: animation, child: child),
                                child: Icon(
                                  _isAdded ? Icons.check : Icons.add_shopping_cart,
                                  key: ValueKey<bool>(_isAdded),
                                  color: _isAdded ? Colors.green : Theme.of(context).primaryColor,
                                ),
                              ),
                            ),
                          ),
                          if (_showMiniCart)
                            Positioned(
                              right: 0,
                              top: -10,
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 500),
                                opacity: _showMiniCart ? 1.0 : 0.0,
                                child: AnimatedSlide(
                                  offset: _showMiniCart
                                      ? const Offset(-0.6, -0.4)
                                      : Offset.zero,
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.easeOut,
                                  child: Transform.scale(
                                    scale: 0.6,
                                    child: Icon(
                                      Icons.add_shopping_cart,
                                      color: Theme.of(context)
                                          .primaryColor
                                          .withOpacity(0.8),
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Widget auxiliar: carrito volador (sin cambios) ---
class _FlyingCart extends StatefulWidget {
  final Offset start;
  final Offset end;
  const _FlyingCart({required this.start, required this.end});
  @override
  State<_FlyingCart> createState() => _FlyingCartState();
}
class _FlyingCartState extends State<_FlyingCart> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _position;
  late final Animation<double> _opacity;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    final curve = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);
    _position = Tween<Offset>(begin: widget.start, end: widget.end).animate(curve);
    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 80),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 20),
    ]).animate(_controller);
    _controller.forward();
  }
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return Positioned(
          left: _position.value.dx,
          top: _position.value.dy,
          child: Opacity(
            opacity: _opacity.value,
            child: Icon(Icons.shopping_cart, color: Colors.orangeAccent, size: 24),
          ),
        );
      },
    );
  }
}