import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/models/producto.dart';

void main() {
  group('Pruebas del modelo Producto', () {
    test('Debe convertir correctamente los datos JSON', () {
      final json = {
        'nombre': 'Arroz',
        'categoria': 'Mercado',
        'precio': 4500,
        'imagen': 'uploads/arroz.png',
      };

      final producto = Producto.fromJson(json);

      expect(producto.nombre, 'Arroz');
      expect(producto.categoria, 'Mercado');
      expect(producto.precio, 4500.0);
      expect(producto.imagen, 'assets/images/arroz.png');
    });
  });
}
