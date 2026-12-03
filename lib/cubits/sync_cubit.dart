import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/sync/sync_service.dart';

class SyncState {
  const SyncState({
    this.online = false,
    this.sincronizando = false,
    this.pendentes = 0,
    this.erro,
    this.ultimaSincronizacao,
  });

  final bool online;
  final bool sincronizando;
  final int pendentes;
  final String? erro;
  final DateTime? ultimaSincronizacao;

  SyncState copyWith({
    bool? online,
    bool? sincronizando,
    int? pendentes,
    String? erro,
    bool limparErro = false,
    DateTime? ultimaSincronizacao,
  }) =>
      SyncState(
        online: online ?? this.online,
        sincronizando: sincronizando ?? this.sincronizando,
        pendentes: pendentes ?? this.pendentes,
        erro: limparErro ? null : (erro ?? this.erro),
        ultimaSincronizacao: ultimaSincronizacao ?? this.ultimaSincronizacao,
      );
}

// controla a conexão e a sincronização
class SyncCubit extends Cubit<SyncState> {
  SyncCubit(this._servico, this._conectividade) : super(const SyncState());

  final SyncService _servico;
  final Connectivity _conectividade;

  StreamSubscription<List<ConnectivityResult>>? _inscricao;
  String? _usuarioId;
  bool _repetirAoTerminar = false;

  Future<void> iniciar(String usuarioId) async {
    _usuarioId = usuarioId;
    _atualizarConexao(await _conectividade.checkConnectivity());
    _inscricao ??= _conectividade.onConnectivityChanged.listen(_atualizarConexao);
    // offline: só conta os pendentes
    if (!state.online) await sincronizar();
  }

  void _atualizarConexao(List<ConnectivityResult> resultado) {
    final online = resultado.any((r) => r != ConnectivityResult.none);
    final reconectou = online && !state.online;
    emit(state.copyWith(online: online));
    if (reconectou) sincronizar();
  }

  Future<void> sincronizar() async {
    final usuarioId = _usuarioId;
    if (usuarioId == null) return;

    // se já está rodando, repete no final
    if (state.sincronizando) {
      _repetirAoTerminar = true;
      return;
    }

    final pendentes = await _servico.contarPendentes();
    if (!state.online) {
      emit(state.copyWith(pendentes: pendentes));
      return;
    }

    emit(state.copyWith(sincronizando: true, pendentes: pendentes, limparErro: true));
    try {
      await _servico.sincronizar(usuarioId);
      emit(state.copyWith(
        sincronizando: false,
        pendentes: await _servico.contarPendentes(),
        limparErro: true,
        ultimaSincronizacao: DateTime.now(),
      ));
    } catch (e) {
      emit(state.copyWith(
        sincronizando: false,
        pendentes: await _servico.contarPendentes(),
        erro: _mensagemErro(e),
      ));
    }

    if (_repetirAoTerminar) {
      _repetirAoTerminar = false;
      await sincronizar();
    }
  }

  String _mensagemErro(Object e) {
    if (e is SocketException || e is TimeoutException) {
      return 'Sem resposta do servidor. Os dados continuam salvos no aparelho.';
    }
    return 'Falha na sincronização: $e';
  }

  void parar() {
    _inscricao?.cancel();
    _inscricao = null;
    _usuarioId = null;
    emit(const SyncState());
  }

  @override
  Future<void> close() {
    _inscricao?.cancel();
    return super.close();
  }
}
