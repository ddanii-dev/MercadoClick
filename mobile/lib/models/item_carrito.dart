import 'producto.dart';

class ItemCarrito {
  final Producto producto;
  int cantidad;

  ItemCarrito({required this.producto, this.cantidad = 1});

  static double calcularTotal(List<ItemCarrito> carrito) {
    return carrito.fold(
      0.0,
      (suma, item) => suma + (item.producto.precio * item.cantidad),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'producto': {
        'nombre': producto.nombre,
        'categoria': producto.categoria,
        'precio': producto.precio,
        'imagen': producto.imagen,
      },
      'cantidad': cantidad,
    };
  }

  factory ItemCarrito.fromJson(Map<String, dynamic> json) {
    final datosProducto = json['producto'];

    return ItemCarrito(
      producto: Producto(
        nombre: datosProducto['nombre'],
        categoria: datosProducto['categoria'],
        precio: (datosProducto['precio'] as num).toDouble(),
        imagen: datosProducto['imagen'],
      ),
      cantidad: json['cantidad'],
    );
  }
}
