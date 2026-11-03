class Producto {
  final String nombre;
  final String categoria;
  final double precio;
  final String imagen;

  const Producto({
    required this.nombre,
    required this.categoria,
    required this.precio,
    required this.imagen,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    final rutaImagen = json['imagen'].toString();
    final nombreArchivo = rutaImagen.split('/').last;

    return Producto(
      nombre: json['nombre'].toString(),
      categoria: json['categoria'].toString(),
      precio: double.parse(json['precio'].toString()),
      imagen: 'assets/images/$nombreArchivo',
    );
  }
}
