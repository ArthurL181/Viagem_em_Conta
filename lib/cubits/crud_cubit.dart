import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/erros.dart';
import 'crud_state.dart';

// cubit base dos cruds
abstract class CrudCubit<T> extends Cubit<CrudState<T>> {
  CrudCubit() : super(CrudCarregando<T>());

  Future<List<T>> buscar();

  // carrega a lista
  Future<void> carregar({bool mostrarCarregando = false}) async {
    if (mostrarCarregando || state is! CrudCarregado<T>) {
      emit(CrudCarregando<T>());
    }
    try {
      final itens = await buscar();
      emit(itens.isEmpty ? CrudVazio<T>() : CrudCarregado<T>(itens));
    } catch (e) {
      emit(CrudErro<T>('Não foi possível carregar os dados.\n$e'));
    }
  }

  // retorna a mensagem de erro ou null
  Future<String?> executar(Future<void> Function() operacao) async {
    try {
      await operacao();
      await carregar();
      return null;
    } on RegraNegocioException catch (e) {
      return e.mensagem;
    } catch (e) {
      return 'Erro inesperado: $e';
    }
  }
}
