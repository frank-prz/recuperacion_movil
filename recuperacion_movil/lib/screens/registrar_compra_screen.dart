import 'package:flutter/material.dart';
import '../models/compra.dart';
import '../services/compra_service.dart';

class RegistrarCompraScreen extends StatefulWidget {
  const RegistrarCompraScreen({super.key});

  @override
  State<RegistrarCompraScreen> createState() =>
      _RegistrarCompraScreenState();
}

class _RegistrarCompraScreenState
    extends State<RegistrarCompraScreen> {

  final _formKey = GlobalKey<FormState>();

  final TextEditingController productoController =
      TextEditingController();

  final TextEditingController precioController =
      TextEditingController();

  final TextEditingController cantidadController =
      TextEditingController();

  final CompraService servicio = CompraService();

  double subtotal = 0;
  double porcentajeDescuento = 0;
  double valorDescuento = 0;
  double total = 0;

  bool guardando = false;

  void calcularCompra() {
    double precio =
        double.tryParse(precioController.text) ?? 0;

    int cantidad =
        int.tryParse(cantidadController.text) ?? 0;

    subtotal = precio * cantidad;

    if (cantidad < 10) {
      porcentajeDescuento = 0;
    } else if (cantidad >= 10 && cantidad <= 29) {
      porcentajeDescuento = 15;
    } else if (cantidad >= 30 && cantidad <= 49) {
      porcentajeDescuento = 20;
    } else {
      porcentajeDescuento = 25;
    }

    valorDescuento =
        subtotal * porcentajeDescuento / 100;

    total = subtotal - valorDescuento;

    setState(() {});
  }

  String formatoMoneda(double valor) {
    return '\$${valor.toStringAsFixed(0)}';
  }

  Future<void> guardarCompra() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    calcularCompra();

    final compra = Compra(
      producto: productoController.text.trim(),
      precioUnitario: double.parse(precioController.text),
      cantidad: int.parse(cantidadController.text),
      subtotal: subtotal,
      porcentajeDescuento: porcentajeDescuento,
      valorDescuento: valorDescuento,
      total: total,
    );

    setState(() {
      guardando = true;
    });

    final resultado = await servicio.registrarCompra(compra);

    if (!mounted) return;

    setState(() {
      guardando = false;
    });

    if (resultado) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Compra registrada correctamente'),
        ),
      );

      productoController.clear();
      precioController.clear();
      cantidadController.clear();

      setState(() {
        subtotal = 0;
        porcentajeDescuento = 0;
        valorDescuento = 0;
        total = 0;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Error al registrar. Verifica que JSON Server esté activo.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    productoController.dispose();
    precioController.dispose();
    cantidadController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro de Compras'),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              const Text(
                'Formulario de compras',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              // PRODUCTO
              TextFormField(
                controller: productoController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del producto',
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Ingrese el nombre del producto';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              // PRECIO
              TextFormField(
                controller: precioController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Precio unitario',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => calcularCompra(),
                validator: (valor) {
                  double? precio = double.tryParse(valor ?? '');

                  if (valor == null || valor.isEmpty) {
                    return 'Ingrese el precio unitario';
                  }

                  if (precio == null || precio <= 0) {
                    return 'Ingrese un precio válido';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 15),

              // CANTIDAD
              TextFormField(
                controller: cantidadController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Cantidad de unidades',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => calcularCompra(),
                validator: (valor) {
                  int? cantidad = int.tryParse(valor ?? '');

                  if (valor == null || valor.isEmpty) {
                    return 'Ingrese la cantidad';
                  }

                  if (cantidad == null || cantidad <= 0) {
                    return 'Ingrese una cantidad válida';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 25),

              // RESULTADOS
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      const Text(
                        'Resumen de la compra',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const Divider(),

                      filaResultado(
                        'Subtotal:',
                        formatoMoneda(subtotal),
                      ),

                      filaResultado(
                        'Descuento:',
                        '${porcentajeDescuento.toStringAsFixed(0)} %',
                      ),

                      filaResultado(
                        'Valor del descuento:',
                        formatoMoneda(valorDescuento),
                      ),

                      const Divider(),

                      filaResultado(
                        'Total a pagar:',
                        formatoMoneda(total),
                        negrita: true,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // BOTÓN GUARDAR
              ElevatedButton.icon(
                onPressed: guardando ? null : guardarCompra,
                label: Text(
                  guardando ? 'Guardando...' : 'Registrar compra',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 0, 0, 0),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget filaResultado(
    String titulo,
    String valor, {
    bool negrita = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            titulo,
            style: TextStyle(
              fontWeight:
                  negrita ? FontWeight.bold : FontWeight.normal,
            ),
          ),

          Text(
            valor,
            style: TextStyle(
              fontWeight:
                  negrita ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}