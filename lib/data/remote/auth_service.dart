import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config.dart';

class Sessao {
  const Sessao({
    required this.accessToken,
    required this.refreshToken,
    required this.usuarioId,
    required this.email,
    required this.expiraEm,
  });

  final String accessToken;
  final String refreshToken;
  final String usuarioId;
  final String email;
  final DateTime expiraEm;

  Map<String, dynamic> toJson() => {
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'usuarioId': usuarioId,
        'email': email,
        'expiraEm': expiraEm.toIso8601String(),
      };

  factory Sessao.fromJson(Map<String, dynamic> j) => Sessao(
        accessToken: j['accessToken'] as String,
        refreshToken: j['refreshToken'] as String,
        usuarioId: j['usuarioId'] as String,
        email: j['email'] as String,
        expiraEm: DateTime.parse(j['expiraEm'] as String),
      );
}

class AuthException implements Exception {
  AuthException(this.mensagem);
  final String mensagem;

  @override
  String toString() => mensagem;
}

// login e cadastro no supabase
class AuthService {
  AuthService({http.Client? cliente}) : _http = cliente ?? http.Client();

  final http.Client _http;
  static const _chave = 'sessao_supabase';
  static const _tempoLimite = Duration(seconds: 15);

  Sessao? _sessao;
  Sessao? get sessao => _sessao;

  Map<String, String> get _cabecalhos => {
        'apikey': SupabaseConfig.anonKey,
        'Content-Type': 'application/json',
      };

  Future<Sessao?> carregarSessao() async {
    final prefs = await SharedPreferences.getInstance();
    final texto = prefs.getString(_chave);
    if (texto == null) return null;
    _sessao = Sessao.fromJson(jsonDecode(texto) as Map<String, dynamic>);
    return _sessao;
  }

  // login
  Future<Sessao> entrar(String email, String senha) =>
      _token('password', {'email': email, 'password': senha});

  // cadastro
  Future<Sessao> cadastrar(String email, String senha) async {
    final resposta = await _http
        .post(
          Uri.parse('${SupabaseConfig.url}/auth/v1/signup'),
          headers: _cabecalhos,
          body: jsonEncode({'email': email, 'password': senha}),
        )
        .timeout(_tempoLimite);
    final json = _decodificar(resposta);
    if (json['access_token'] == null) {
      throw AuthException('Cadastro feito. Confirme o e-mail recebido e depois entre.');
    }
    return _salvar(json);
  }

  // renova o token se estiver vencendo
  Future<String> tokenValido() async {
    final atual = _sessao;
    if (atual == null) throw AuthException('Usuário não autenticado.');
    if (DateTime.now().isAfter(atual.expiraEm.subtract(const Duration(minutes: 1)))) {
      await _token('refresh_token', {'refresh_token': atual.refreshToken});
    }
    return _sessao!.accessToken;
  }

  Future<void> sair() async {
    _sessao = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chave);
  }

  Future<Sessao> _token(String grantType, Map<String, String> corpo) async {
    final resposta = await _http
        .post(
          Uri.parse('${SupabaseConfig.url}/auth/v1/token?grant_type=$grantType'),
          headers: _cabecalhos,
          body: jsonEncode(corpo),
        )
        .timeout(_tempoLimite);
    return _salvar(_decodificar(resposta));
  }

  Map<String, dynamic> _decodificar(http.Response resposta) {
    final json = resposta.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(resposta.body) as Map<String, dynamic>;
    if (resposta.statusCode >= 400) {
      final msg = json['error_description'] ?? json['msg'] ?? json['message'] ??
          'Erro ${resposta.statusCode}';
      throw AuthException(_traduzir(msg.toString()));
    }
    return json;
  }

  String _traduzir(String msg) {
    if (msg.contains('Invalid login credentials')) return 'E-mail ou senha inválidos.';
    if (msg.contains('already registered')) return 'Este e-mail já está cadastrado.';
    if (msg.toLowerCase().contains('password')) return 'Senha inválida (mínimo de 6 caracteres).';
    return msg;
  }

  Future<Sessao> _salvar(Map<String, dynamic> json) async {
    final usuario = json['user'] as Map<String, dynamic>;
    final nova = Sessao(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      usuarioId: usuario['id'] as String,
      email: (usuario['email'] ?? '') as String,
      expiraEm: DateTime.now().add(Duration(seconds: (json['expires_in'] as num).toInt())),
    );
    _sessao = nova;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_chave, jsonEncode(nova.toJson()));
    return nova;
  }
}
