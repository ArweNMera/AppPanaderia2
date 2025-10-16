import 'package:flutter/material.dart';
import '../../models/producto_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductoFormScreen extends StatefulWidget {
  // Si el producto no es nulo, estamos editando. Si es nulo, estamos creando.
  final Producto? producto;

  const ProductoFormScreen({super.key, this.producto});

  @override
  State<ProductoFormScreen> createState() => _ProductoFormScreenState();
}

class _ProductoFormScreenState extends State<ProductoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _descripcionController;
  late TextEditingController _precioController;
  late TextEditingController _imageUrlController;
  String? _categoriaSeleccionada;
  bool _isLoading = false;

  // Lista de categorías predefinidas.
  final List<String> _categorias = ['Panes', 'Postres', 'Bebidas', 'General'];

  @override
  void initState() {
    super.initState();
    // Inicializamos los controladores con los datos del producto si estamos editando.
    _nombreController = TextEditingController(text: widget.producto?.nombre ?? '');
    _descripcionController = TextEditingController(text: widget.producto?.descripcion ?? '');
    _precioController = TextEditingController(text: widget.producto?.precio.toString() ?? '');
    _imageUrlController = TextEditingController(text: widget.producto?.imageUrl ?? '');
    _categoriaSeleccionada = widget.producto?.categoria;

    // Si estamos editando y la categoría del producto no está en nuestra lista predefinida,
    // la añadimos temporalmente para que se pueda seleccionar en el dropdown.
    if (_categoriaSeleccionada != null && !_categorias.contains(_categoriaSeleccionada)) {
      _categorias.add(_categoriaSeleccionada!);
    }

    // Si estamos creando un producto nuevo, seleccionamos la primera categoría por defecto.
    if (_categoriaSeleccionada == null) {
      _categoriaSeleccionada = _categorias.first;
    }
  }

  @override
  void dispose() {
    // Limpiamos los controladores para liberar memoria.
    _nombreController.dispose();
    _descripcionController.dispose();
    _precioController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _guardarProducto() async {
    // Validamos que el formulario cumpla con las reglas.
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final producto = Producto(
        id: widget.producto?.id, // Mantenemos el ID si estamos editando.
        nombre: _nombreController.text,
        descripcion: _descripcionController.text,
        precio: double.tryParse(_precioController.text) ?? 0.0,
        imageUrl: _imageUrlController.text,
        categoria: _categoriaSeleccionada!,
      );

      try {
        if (widget.producto == null) {
          // Si no hay producto, es uno nuevo (Agregar).
          await FirebaseFirestore.instance.collection('productos').add(producto.toFirestore());
        } else {
          // Si hay producto, lo actualizamos (Editar).
          await FirebaseFirestore.instance.collection('productos').doc(producto.id).update(producto.toFirestore());
        }
        // Si todo sale bien, cerramos la pantalla del formulario.
        if (mounted) Navigator.of(context).pop();
      } catch (e) {
        // Si hay un error, lo mostramos en un SnackBar.
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al guardar el producto: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.producto == null ? 'Agregar Producto' : 'Editar Producto'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isLoading ? null : _guardarProducto,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nombreController,
                      decoration: const InputDecoration(labelText: 'Nombre'),
                      validator: (value) => value!.isEmpty ? 'El nombre es obligatorio' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _categoriaSeleccionada,
                      decoration: const InputDecoration(labelText: 'Categoría'),
                      // --- LA CORRECCIÓN ESTÁ AQUÍ ---
                      // Usamos .toSet().toList() para garantizar que no haya valores duplicados en las opciones.
                      items: _categorias.toSet().toList().map<DropdownMenuItem<String>>((String valor) {
                        return DropdownMenuItem<String>(
                          value: valor,
                          child: Text(valor),
                        );
                      }).toList(),
                      onChanged: (String? nuevoValor) {
                        setState(() {
                          _categoriaSeleccionada = nuevoValor;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descripcionController,
                      decoration: const InputDecoration(labelText: 'Descripción'),
                      maxLines: 3,
                      validator: (value) => value!.isEmpty ? 'La descripción es obligatoria' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _precioController,
                      decoration: const InputDecoration(labelText: 'Precio'),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) {
                        if (value!.isEmpty) return 'El precio es obligatorio';
                        if (double.tryParse(value) == null) return 'Ingrese un número válido';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _imageUrlController,
                      decoration: const InputDecoration(labelText: 'URL de la Imagen'),
                      keyboardType: TextInputType.url,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

