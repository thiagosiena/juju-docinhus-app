import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  String get baseUrl {
    String envUrl = dotenv.get('API_URL', fallback: '');
    
    envUrl = envUrl.replaceAll('"', '').replaceAll("'", '').trim();
    
    if (envUrl.isNotEmpty) {
      return envUrl;
    }

    if (kIsWeb) {
      return 'http://localhost:8000';
    } else {
      return 'http://10.0.2.2:8000';
    }
  }

  Future<List<dynamic>> getCategorias() async {
    try {
      final targetUrl = '$baseUrl/categorias';
      final response = await http.get(Uri.parse(targetUrl));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Erro HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Falha na conexão com o servidor.');
    }
  }

  Future<void> finalizarPedido(String cliente, int mesa, List<Map<String, dynamic>> itens) async {
    try {
      final targetUrl = '$baseUrl/pedidos';
      
      final response = await http.post(
        Uri.parse(targetUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'cliente': cliente,
          'mesa': mesa,
          'itens': itens,
        }),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Erro ao processar pedido. Status: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Falha ao enviar o pedido para o servidor.');
    }
  }
}