import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/models/item_carrito.dart';
import 'package:mobile/models/producto.dart';

void main() {
  group('Pruebas del modelo ItemCarrito', () {
    test('Debe convertir un elemento del carrito a JSON', () {
      final producto = Producto(
        nombre: 'Arroz',
        categoria: 'Mercado',
        precio: 4500,
        imagen: 'assets/images/arroz.png',
      );

      final item = ItemCarrito(producto: producto, cantidad: 2);

      final json = item.toJson();

      expect(json['producto']['nombre'], 'Arroz');
      expect(json['producto']['precio'], 4500.0);
      expect(json['cantidad'], 2);
    });

    test('Debe recuperar un elemento del carrito desde JSON', () {
      final json = {
        'producto': {
          'nombre': 'Leche',
          'categoria': 'Lácteos',
          'precio': 3800.0,
          'imagen': 'assets/images/leche.png',
        },
        'cantidad': 3,
      };

      final item = ItemCarrito.fromJson(json);

      expect(item.producto.nombre, 'Leche');
      expect(item.producto.categoria, 'Lácteos');
      expect(item.producto.precio, 3800.0);
      expect(item.cantidad, 3);
    });
  });
}
