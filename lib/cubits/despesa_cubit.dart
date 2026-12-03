import '../data/models/despesa.dart';
import '../data/repositories/despesa_repository.dart';
import 'crud_cubit.dart';

// despesas de uma viagem
class DespesaCubit extends CrudCubit<Despesa> {
  DespesaCubit(this._repositorio, this.viagemId);

  final DespesaRepository _repositorio;
  final String viagemId;

  @override
  Future<List<Despesa>> buscar() => _repositorio.listar(viagemId);

  Future<String?> salvar(Despesa despesa) => executar(() => _repositorio.salvar(despesa));

  Future<String?> remover(String id) => executar(() => _repositorio.remover(id));
}
