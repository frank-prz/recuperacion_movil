import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/compra.dart';

class CompraService {
  static const String url = 'http://localhost:3000/compras';

  Future<bool> registrarCompra(Compra compra) async {
    try {
      final respuesta = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(compra.toJson()),
      );

      return respuesta.statusCode == 201 ||
          respuesta.statusCode == 200;
    } catch (e) {
      print('Error al registrar compra: $e');
      return false;
    }
  }
}