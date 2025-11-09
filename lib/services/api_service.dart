import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/producto.dart';

class ApiService {
  final String baseUrl = 'http://10.0.2.2:8080/api/productos';

  Future<List<Producto>> getProductos() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final List jsonData = json.decode(response.body);
      return jsonData.map((item) => Producto.fromJson(item)).toList();
    } else {
      throw Exception('Error al obtener productos');
    }
  }

  Future<Producto> createProducto(Producto producto) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(producto.toJson()),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return Producto.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al crear producto');
    }
  }

  Future<void> updateProducto(Producto producto) async {
    final response = await http.put(
      Uri.parse('$baseUrl/${producto.id}'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(producto.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception('Error al actualizar producto');
    }
  }

  Future<void> deleteProducto(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    if (response.statusCode != 204) {
      throw Exception('Error al eliminar producto');
    }
  }
}
