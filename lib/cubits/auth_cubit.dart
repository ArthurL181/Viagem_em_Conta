import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/local/app_database.dart';
import '../data/remote/auth_service.dart';
import '../data/repositories/categoria_repository.dart';
import 'sync_cubit.dart';

sealed class AuthState {
  const AuthState();
}

class AuthVerificando extends AuthState {
  const AuthVerificando();
}

class AuthDeslogado extends AuthState {
  const AuthDeslogado({this.erro});
  final String? erro;
}

class AuthProcessando extends AuthState {
  const AuthProcessando();
}

class AuthLogado extends AuthState {
  const AuthLogado(this.sessao);
  final Sessao sessao;
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._auth, this._banco, this._categorias, this._sync)
      : super(const AuthVerificando());

  final AuthService _auth;
  final AppDatabase _banco;
  final CategoriaRepository _categorias;
  final SyncCubit _sync;

  // usa a sessão salva se tiver
  Future<void> iniciar() async {
    final sessao = await _auth.carregarSessao();
    if (sessao == null) {
      emit(const AuthDeslogado());
    } else {
      _logado(sessao);
    }
  }

  Future<void> entrar(String email, String senha) =>
      _executar(() => _auth.entrar(email, senha));

  Future<void> cadastrar(String email, String senha) => _executar(() async {
        final sessao = await _auth.cadastrar(email, senha);
        await _categorias.criarPadroes(sessao.usuarioId);
        return sessao;
      });

  Future<void> sair() async {
    _sync.parar();
    await _banco.limpar();
    await _auth.sair();
    emit(const AuthDeslogado());
  }

  Future<void> _executar(Future<Sessao> Function() acao) async {
    emit(const AuthProcessando());
    try {
      _logado(await acao());
    } on AuthException catch (e) {
      emit(AuthDeslogado(erro: e.mensagem));
    } catch (_) {
      emit(const AuthDeslogado(
        erro: 'Sem conexão com o servidor. O primeiro acesso precisa de internet.',
      ));
    }
  }

  void _logado(Sessao sessao) {
    emit(AuthLogado(sessao));
    _sync.iniciar(sessao.usuarioId);
  }
}
