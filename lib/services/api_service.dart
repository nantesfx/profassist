import 'dart:convert';
import 'package:http/http.dart' as http;

/// Camada de acesso às APIs públicas usadas pelo app.
class ApiService {
  static dynamic _decode(http.Response r) {
    if (r.statusCode != 200) {
      throw Exception('Falha na requisição (${r.statusCode})');
    }
    return jsonDecode(utf8.decode(r.bodyBytes));
  }

  /// API 1 - ViaCEP: endereço da escola a partir do CEP.
  static Future<Map<String, dynamic>> buscarCep(String cep) async {
    final limpo = cep.replaceAll(RegExp(r'\D'), '');
    if (limpo.length != 8) throw Exception('O CEP deve ter 8 dígitos.');
    final r = await http.get(Uri.parse('https://viacep.com.br/ws/$limpo/json/'));
    final data = _decode(r) as Map<String, dynamic>;
    if (data['erro'] == true) throw Exception('CEP não encontrado.');
    return data;
  }

  /// API 2 - BrasilAPI: feriados nacionais para planejar o calendário letivo.
  static Future<List<Map<String, dynamic>>> buscarFeriados(int ano) async {
    final r = await http
        .get(Uri.parse('https://brasilapi.com.br/api/feriados/v1/$ano'));
    return (_decode(r) as List).cast<Map<String, dynamic>>();
  }

  /// API 3 - Open Library: sugestões de livros/leituras para as aulas.
  static Future<List<Map<String, dynamic>>> buscarLivros(String termo) async {
    final uri = Uri.https('openlibrary.org', '/search.json', {
      'q': termo,
      'limit': '20',
      'fields': 'title,author_name,first_publish_year',
    });
    final data = _decode(await http.get(uri)) as Map<String, dynamic>;
    return (data['docs'] as List).cast<Map<String, dynamic>>();
  }
}
