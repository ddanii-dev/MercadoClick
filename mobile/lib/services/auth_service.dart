import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String url = 'http://10.0.2.2:3000/api/auth';

  // Iniciar sesión.
  Future<Map<String, dynamic>> iniciarSesion({
    required String correo,
    required String password,
    bool remember = false,
  }) async {
    final respuesta = await http.post(
      Uri.parse('$url/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'correo': correo,
        'password': password,
        'remember': remember,
      }),
    );

    final datos = jsonDecode(respuesta.body);

    if (respuesta.statusCode == 200) {
      final preferencias = await SharedPreferences.getInstance();

      await preferencias.setString('token', datos['token']);
      await preferencias.setString('usuario', jsonEncode(datos['usuario']));

      return datos;
    }

    throw Exception(datos['mensaje'] ?? 'Error al iniciar sesión');
  }

  // Registrar usuario.
  Future<Map<String, dynamic>> registrarUsuario({
    required String nombre,
    required String cedula,
    required String correo,
    required String password,
  }) async {
    final respuesta = await http.post(
      Uri.parse('$url/registro'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nombre': nombre,
        'cedula': cedula,
        'correo': correo,
        'password': password,
      }),
    );

    final datos = jsonDecode(respuesta.body);

    if (respuesta.statusCode == 201) {
      return datos;
    }

    throw Exception(datos['mensaje'] ?? 'Error al registrar el usuario');
  }

  // Solicitar recuperación de contraseña.
  Future<Map<String, dynamic>> solicitarRecuperacion({
    required String correo,
  }) async {
    final respuesta = await http.post(
      Uri.parse('$url/recuperar'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'correo': correo}),
    );

    final datos = jsonDecode(respuesta.body);

    if (respuesta.statusCode == 200) {
      return datos;
    }

    throw Exception(datos['mensaje'] ?? 'Error al solicitar la recuperación');
  }

  // Restablecer contraseña.
  Future<Map<String, dynamic>> restablecerPassword({
    required String token,
    required String password,
  }) async {
    final respuesta = await http.post(
      Uri.parse('$url/restablecer'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'token': token, 'password': password}),
    );

    final datos = jsonDecode(respuesta.body);

    if (respuesta.statusCode == 200) {
      return datos;
    }

    throw Exception(datos['mensaje'] ?? 'Error al restablecer la contraseña');
  }

  // Cerrar sesión.
  Future<void> cerrarSesion() async {
    final preferencias = await SharedPreferences.getInstance();

    await preferencias.remove('token');
    await preferencias.remove('usuario');
  }
}
