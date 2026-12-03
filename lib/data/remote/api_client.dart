import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../core/config.dart';
import 'auth_service.dart';

class ApiException implements Exception {
  ApiException(this.status, this.corpo);
  final int status;
  final String corpo;

  @override
  String toString() => 'Erro $status na API: $corpo';
}

// requisições pro supabase
class ApiClient {
  ApiClient(this._auth, {http.Client? cliente}) : _http = cliente ?? http.Client();

  final AuthService _auth;
  final http.Client _http;
  static const _tempoLimite = Duration(seconds: 15);

  Uri _rest(String tabela, [Map<String, String>? filtros]) =>
      Uri.parse('${SupabaseConfig.url}/rest/v1/$tabela').replace(queryParameters: filtros);

  Future<Map<String, String>> cabecalhos({String? tipo = 'application/json'}) async {
    final token = await _auth.tokenValido();
    return {
      'apikey': SupabaseConfig.anonKey,
      'Authorization': 'Bearer $token',
      if (tipo != null) 'Content-Type': tipo,
    };
  }

  // GET
  Future<List<Map<String, dynamic>>> listar(String tabela, List<String> colunas) async {
    final resposta = await _http
        .get(_rest(tabela, {'select': colunas.join(',')}), headers: await cabecalhos())
        .timeout(_tempoLimite);
    _verificar(resposta);
    return (jsonDecode(resposta.body) as List).cast<Map<String, dynamic>>();
  }

  // POST (merge-duplicates evita erro se enviar 2 vezes)
  Future<void> inserir(String tabela, Map<String, Object?> dados) async {
    final resposta = await _http
        .post(
          _rest(tabela),
          headers: {
            ...await cabecalhos(),
            'Prefer': 'resolution=merge-duplicates,return=minimal',
          },
          body: jsonEncode(dados),
        )
        .timeout(_tempoLimite);
    _verificar(resposta);
  }

  // PATCH
  Future<void> atualizar(String tabela, String id, Map<String, Object?> dados) async {
    final resposta = await _http
        .patch(
          _rest(tabela, {'id': 'eq.$id'}),
          headers: {...await cabecalhos(), 'Prefer': 'return=minimal'},
          body: jsonEncode(dados),
        )
        .timeout(_tempoLimite);
    _verificar(resposta);
  }

  // DELETE
  Future<void> remover(String tabela, String id) async {
    final resposta = await _http
        .delete(_rest(tabela, {'id': 'eq.$id'}), headers: await cabecalhos())
        .timeout(_tempoLimite);
    _verificar(resposta);
  }

  // upload da foto
  Future<void> enviarArquivo(String bucket, String caminho, Uint8List bytes) async {
    final resposta = await _http
        .post(
          Uri.parse('${SupabaseConfig.url}/storage/v1/object/$bucket/$caminho'),
          headers: {...await cabecalhos(tipo: 'image/jpeg'), 'x-upsert': 'true'},
          body: bytes,
        )
        .timeout(const Duration(seconds: 60));
    _verificar(resposta);
  }

  String urlComprovante(String caminho) =>
      '${SupabaseConfig.url}/storage/v1/object/authenticated/${SupabaseConfig.bucketComprovantes}/$caminho';

  void _verificar(http.Response resposta) {
    if (resposta.statusCode < 200 || resposta.statusCode >= 300) {
      throw ApiException(resposta.statusCode, resposta.body);
    }
  }
}
