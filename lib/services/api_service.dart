import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  // Ordem de prioridade: --dart-define > .env (asset) > padrão do ambiente.
  //
  // NOTA DE SEGURANÇA: o .env aqui é um ASSET do Flutter. Ele vai embutido no
  // APK e sai de lá com um simples `unzip app.apk`. Serve para CONFIGURAÇÃO
  // (URL da API), nunca para segredo — nada de SECRET_KEY ou senha neste arquivo.
  static const String _dartDefineUrl = String.fromEnvironment('API_URL');

  // Usado quando nada foi configurado num build de RELEASE.
  // Antes o código caía em http://10.0.2.2:8000, que é o loopback do emulador
  // Android: no aparelho de um cliente real isso nunca responde, e o app só
  // mostrava "Falha na conexão" sem pista nenhuma do motivo.
  //
  // ATENÇÃO ao trocar esta URL: api.thiagosiena.com NÃO serve esta API.
  // Aquele domínio responde /api/health, mas devolve 404 em /categorias e nos
  // demais endpoints do Juju — é outro serviço. Só o host abaixo atende o app.
  static const String _releaseFallback = 'https://juju-docinhus-api.onrender.com';

  String get baseUrl {
    for (final raw in [_dartDefineUrl, _dotenvUrl()]) {
      final cleaned = raw
          .replaceAll('"', '')
          .replaceAll("'", '')
          .trim()
          .replaceAll(RegExp(r'/+$'), ''); // evita ".com//categorias"
      if (cleaned.isNotEmpty) return cleaned;
    }

    if (kReleaseMode) {
      debugPrint(
        '[ApiService] API_URL não configurada neste build. '
        'Usando $_releaseFallback. Passe --dart-define=API_URL=... no build.',
      );
      return _releaseFallback;
    }

    return kIsWeb ? 'http://localhost:8000' : 'http://10.0.2.2:8000';
  }

  /// dotenv.get lança se load() não rodou (ex.: .env fora do bundle).
  /// Aqui isso é esperado e não deve derrubar o app.
  static String _dotenvUrl() {
    try {
      return dotenv.get('API_URL', fallback: '');
    } catch (_) {
      return '';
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