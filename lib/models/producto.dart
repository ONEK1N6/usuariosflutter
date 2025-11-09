class Producto {
  final int? id;
  final String nombre;
  final double precio;
  final String descripcion;

  Producto({
    this.id,
    required this.nombre,
    required this.precio,
    required this.descripcion,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'],
      nombre: json['nombre'],
      precio: (json['precio'] as num).toDouble(),
      descripcion: json['descripcion'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'precio': precio,
      'descripcion': descripcion,
    };
  }
}
