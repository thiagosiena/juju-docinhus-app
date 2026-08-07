import 'dart:async';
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

  // Usado quando nada foi configurado, em QUALQUER modo (release e debug).
  //
  // Antes esse padrão só valia em release; no debug o código caía em
  // http://10.0.2.2:8000, que é o loopback do emulador Android. Rodando pelo
  // Android Studio num celular de verdade — ou no emulador sem o backend local
  // de pé — isso nunca responde, e o app só dizia "Falha na conexão" sem pista
  // nenhuma. Apontar para a API hospedada é o padrão que sempre funciona.
  //
  // Quem quiser backend local sobrescreve, sem tocar neste arquivo:
  //   flutter run --dart-define=API_URL=http://10.0.2.2:8000
  //
  // ATENÇÃO ao trocar esta URL: api.thiagosiena.com NÃO serve esta API.
  // Aquele domínio responde /api/health, mas devolve 404 em /categorias e nos
  // demais endpoints do Juju — é outro serviço. Só o host abaixo atende o app.
  static const String _defaultApiUrl = 'https://juju-docinhus-api.onrender.com';

  String get baseUrl {
    for (final raw in [_dartDefineUrl, _dotenvUrl()]) {
      final cleaned = raw
          .replaceAll('"', '')
          .replaceAll("'", '')
          .trim()
          .replaceAll(RegExp(r'/+$'), ''); // evita ".com//categorias"
      if (cleaned.isNotEmpty) return cleaned;
    }

    debugPrint(
      '[ApiService] API_URL não configurada. Usando o padrão $_defaultApiUrl. '
      'Para apontar para outro backend: --dart-define=API_URL=...',
    );
    return _defaultApiUrl;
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

  /// O plano free do Render derruba o serviço por inatividade e o primeiro
  /// request depois disso paga o custo de acordar a instância (dezenas de
  /// segundos). Por isso o timeout é folgado: apertado demais transforma um
  /// cold start normal em erro na cara do cliente.
  static const Duration _timeout = Duration(seconds: 60);

  Future<List<dynamic>> getCategorias() async {
    final targetUrl = '$baseUrl/categorias';

    // Falha de REDE e falha do SERVIDOR são coisas diferentes e ficam em
    // blocos separados de propósito. Juntar as duas num "Falha na conexão"
    // genérico foi o que escondeu um 404 (URL errada) e um APK sem permissão
    // de INTERNET — sintoma idêntico, causas completamente distintas.
    final http.Response response;
    try {
      response = await http.get(Uri.parse(targetUrl)).timeout(_timeout);
    } on TimeoutException {
      debugPrint('[ApiService] timeout ($_timeout) em GET $targetUrl');
      throw Exception('O servidor demorou demais para responder. Tente de novo.');
    } catch (e) {
      debugPrint('[ApiService] erro de rede em GET $targetUrl -> $e');
      throw Exception('Falha na conexão com o servidor.');
    }

    if (response.statusCode != 200) {
      debugPrint('[ApiService] GET $targetUrl -> HTTP ${response.statusCode}');
      throw Exception('O servidor respondeu ${response.statusCode}.');
    }

    try {
      return jsonDecode(response.body) as List<dynamic>;
    } catch (e) {
      debugPrint('[ApiService] resposta ilegível de $targetUrl -> $e');
      throw Exception('O servidor devolveu uma resposta inesperada.');
    }
  }

  Future<void> finalizarPedido(String cliente, int mesa, List<Map<String, dynamic>> itens) async {
    final targetUrl = '$baseUrl/pedidos';

    final http.Response response;
    try {
      response = await http
          .post(
            Uri.parse(targetUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'cliente': cliente,
              'mesa': mesa,
              'itens': itens,
            }),
          )
          .timeout(_timeout);
    } on TimeoutException {
      // Num POST o timeout é ambíguo: o pedido pode ter sido gravado e só a
      // resposta se perdeu. Não afirme que falhou — mandar o cliente refazer
      // pode gerar pedido duplicado na cozinha.
      debugPrint('[ApiService] timeout ($_timeout) em POST $targetUrl');
      throw Exception(
        'Não deu para confirmar o pedido. Antes de repetir, verifique se ele já entrou.',
      );
    } catch (e) {
      debugPrint('[ApiService] erro de rede em POST $targetUrl -> $e');
      throw Exception('Falha ao enviar o pedido para o servidor.');
    }

    if (response.statusCode != 200 && response.statusCode != 201) {
      debugPrint(
        '[ApiService] POST $targetUrl -> HTTP ${response.statusCode} ${response.body}',
      );
      throw Exception('Erro ao processar o pedido (${response.statusCode}).');
    }
  }
}