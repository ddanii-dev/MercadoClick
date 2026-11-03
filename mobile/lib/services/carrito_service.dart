import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/item_carrito.dart';

class CarritoService {
  static const String claveCarrito = 'carrito_productos';

  // Recupera los productos guardados.
  Future<List<ItemCarrito>> cargarCarrito() async {
    final preferencias = await SharedPreferences.getInstance();

    final datos = preferencias.getString(claveCarrito);

    if (datos == null) {
      return [];
    }

    final lista = jsonDecode(datos) as List;

    return lista.map((elemento) {
      return ItemCarrito.fromJson(Map<String, dynamic>.from(elemento));
    }).toList();
  }

  // Guarda los productos del carrito.
  Future<void> guardarCarrito(List<ItemCarrito> carrito) async {
    final preferencias = await SharedPreferences.getInstance();

    final datos = jsonEncode(carrito.map((item) => item.toJson()).toList());

    await preferencias.setString(claveCarrito, datos);
  }
}
