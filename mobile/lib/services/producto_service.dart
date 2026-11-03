import 'dart:convert';

import 'package:http/http.dart' as http;

class ProductoService {
  // Dirección del backend desde el emulador Android.
  static const String url = 'http://10.0.2.2:3000/api';

  Future<List<dynamic>> obtenerProductos() async {
    final respuesta = await http.get(Uri.parse('$url/productos?limite=100'));

    if (respuesta.statusCode == 200) {
      final datos = jsonDecode(respuesta.body);
      return datos['productos'];
    } else {
      throw Exception('Error al cargar los productos');
    }
  }
}
