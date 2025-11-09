import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../services/api_service.dart';

class FormPage extends StatefulWidget {
  final Producto? producto;
  const FormPage({super.key, this.producto});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  final ApiService api = ApiService();

  late TextEditingController nombreController;
  late TextEditingController precioController;
  late TextEditingController descripcionController;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    nombreController = TextEditingController(
      text: widget.producto?.nombre ?? '',
    );
    precioController = TextEditingController(
      text: widget.producto?.precio.toString() ?? '',
    );
    descripcionController = TextEditingController(
      text: widget.producto?.descripcion ?? '',
    );
  }

  @override
  void dispose() {
    nombreController.dispose();
    precioController.dispose();
    descripcionController.dispose();
    super.dispose();
  }

  Future<void> guardarProducto() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    final producto = Producto(
      id: widget.producto?.id,
      nombre: nombreController.text,
      precio: double.parse(precioController.text),
      descripcion: descripcionController.text,
    );

    try {
      if (widget.producto == null) {
        await api.createProducto(producto);
      } else {
        await api.updateProducto(producto);
      }

      // 👇 Verifica si el widget sigue montado antes de usar el contexto
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.producto == null
                ? 'Producto creado exitosamente'
                : 'Producto actualizado correctamente',
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.producto == null ? 'Nuevo Producto' : 'Editar Producto',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: nombreController,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (v) => v!.isEmpty ? 'Campo obligatorio' : null,
              ),
              TextFormField(
                controller: precioController,
                decoration: const InputDecoration(labelText: 'Precio'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return 'Campo obligatorio';
                  }
                  final num? value = num.tryParse(v);
                  if (value == null || value <= 0) {
                    return 'Ingrese un precio válido';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: descripcionController,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
              const SizedBox(height: 25),
              ElevatedButton.icon(
                icon: isLoading
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save),
                label: Text(widget.producto == null ? 'Guardar' : 'Actualizar'),
                onPressed: isLoading ? null : guardarProducto,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
