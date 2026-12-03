import '../data/models/participante.dart';
import '../data/repositories/participante_repository.dart';
import 'crud_cubit.dart';

// participantes de uma viagem
class ParticipanteCubit extends CrudCubit<Participante> {
  ParticipanteCubit(this._repositorio, this.viagemId);

  final ParticipanteRepository _repositorio;
  final String viagemId;

  @override
  Future<List<Participante>> buscar() => _repositorio.listar(viagemId);

  Future<String?> salvar(Participante participante) =>
      executar(() => _repositorio.salvar(participante));

  Future<String?> remover(String id) => executar(() => _repositorio.remover(id));
}
