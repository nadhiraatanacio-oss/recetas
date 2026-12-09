import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/receta.dart';

// todas las llamadas a la api de mockapi
class RecetaService {
  // cambiar aqui si se crea otro proyecto en mockapi
  static const String baseUrl =
      'https://6b18d6aa024dcaf4a4c1835f.mockapi.io/recetas';

  static const Duration _espera = Duration(seconds: 15);
  static const Map<String, String> _headers = {
    'Content-Type': 'application/json; charset=UTF-8',
  };

  // GET /recetas
  Future<List<Receta>> listar() async {
    final respuesta = await _enviar(() => http.get(Uri.parse(baseUrl)));
    _revisar(respuesta, 'cargar las recetas');
    final List<dynamic> datos = jsonDecode(utf8.decode(respuesta.bodyBytes));
    return datos
        .map((item) => Receta.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // GET /recetas/:id
  Future<Receta> obtener(String id) async {
    final respuesta =
        await _enviar(() => http.get(Uri.parse('$baseUrl/$id')));
    _revisar(respuesta, 'cargar la receta');
    return Receta.fromJson(jsonDecode(utf8.decode(respuesta.bodyBytes)));
  }

  // POST /recetas
  Future<Receta> crear(Receta receta) async {
    final respuesta = await _enviar(() => http.post(
          Uri.parse(baseUrl),
          headers: _headers,
          body: jsonEncode(receta.toJson()),
        ));
    _revisar(respuesta, 'guardar la receta');
    return Receta.fromJson(jsonDecode(utf8.decode(respuesta.bodyBytes)));
  }

  // PUT /recetas/:id
  Future<Receta> actualizar(Receta receta) async {
    if (receta.id == null) {
      throw Exception('La receta no tiene id, no se puede editar.');
    }
    final respuesta = await _enviar(() => http.put(
          Uri.parse('$baseUrl/${receta.id}'),
          headers: _headers,
          body: jsonEncode(receta.toJson()),
        ));
    _revisar(respuesta, 'actualizar la receta');
    return Receta.fromJson(jsonDecode(utf8.decode(respuesta.bodyBytes)));
  }

  // DELETE /recetas/:id
  Future<void> eliminar(String id) async {
    final respuesta =
        await _enviar(() => http.delete(Uri.parse('$baseUrl/$id')));
    _revisar(respuesta, 'eliminar la receta');
  }

  // envuelve la peticion para dar mensajes claros si no hay internet
  Future<http.Response> _enviar(Future<http.Response> Function() peticion) async {
    try {
      return await peticion().timeout(_espera);
    } on SocketException {
      throw Exception('Sin conexión a internet. Revisa tu red.');
    } on TimeoutException {
      throw Exception('El servidor tardó demasiado en responder.');
    }
  }

  void _revisar(http.Response respuesta, String accion) {
    if (respuesta.statusCode == 404) {
      throw Exception('No se encontró la receta (404).');
    }
    if (respuesta.statusCode < 200 || respuesta.statusCode >= 300) {
      throw Exception('No se pudo $accion (error ${respuesta.statusCode}).');
    }
  }
}
