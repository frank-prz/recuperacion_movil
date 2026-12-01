class Compra {
  final int? id;
  final String producto;
  final double precioUnitario;
  final int cantidad;
  final double subtotal;
  final double porcentajeDescuento;
  final double valorDescuento;
  final double total;

  Compra({
    this.id,
    required this.producto,
    required this.precioUnitario,
    required this.cantidad,
    required this.subtotal,
    required this.porcentajeDescuento,
    required this.valorDescuento,
    required this.total,
  });

  factory Compra.fromJson(Map<String, dynamic> json) {
    return Compra(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? ''),
      producto: json['producto'] ?? '',
      precioUnitario: (json['precioUnitario'] as num).toDouble(),
      cantidad: (json['cantidad'] as num).toInt(),
      subtotal: (json['subtotal'] as num).toDouble(),
      porcentajeDescuento:
          (json['porcentajeDescuento'] as num).toDouble(),
      valorDescuento: (json['valorDescuento'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'producto': producto,
      'precioUnitario': precioUnitario,
      'cantidad': cantidad,
      'subtotal': subtotal,
      'porcentajeDescuento': porcentajeDescuento,
      'valorDescuento': valorDescuento,
      'total': total,
    };
  }
}