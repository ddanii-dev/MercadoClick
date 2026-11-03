import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/models/item_carrito.dart';
import 'package:mobile/models/producto.dart';

void main() {
  group('Pruebas del cálculo del carrito', () {
    test('Debe calcular correctamente el total', () {
      final carrito = [
        ItemCarrito(
          producto: Producto(
            nombre: 'Arroz',
            categoria: 'Mercado',
            precio: 4500,
            imagen: 'assets/images/arroz.png',
          ),
          cantidad: 2,
        ),
        ItemCarrito(
          producto: Producto(
            nombre: 'Leche',
            categoria: 'Lácteos',
            precio: 3000,
            imagen: 'assets/images/leche.png',
          ),
          cantidad: 3,
        ),
      ];

      final total = ItemCarrito.calcularTotal(carrito);

      expect(total, 18000.0);
    });

    test('Debe devolver cero cuando el carrito está vacío', () {
      final total = ItemCarrito.calcularTotal([]);

      expect(total, 0.0);
    });
  });
}
