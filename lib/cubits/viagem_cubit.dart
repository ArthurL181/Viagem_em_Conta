import '../data/models/viagem.dart';
import '../data/remote/auth_service.dart';
import '../data/repositories/viagem_repository.dart';
import 'crud_cubit.dart';

class ViagemCubit extends CrudCubit<Viagem> {
  ViagemCubit(this._repositorio, this._auth);

  final ViagemRepository _repositorio;
  final AuthService _auth;

  @override
  Future<List<Viagem>> buscar() async {
    final usuarioId = _auth.sessao?.usuarioId;
    if (usuarioId == null) return [];
    return _repositorio.listar(usuarioId);
  }

  Future<String?> salvar(Viagem viagem) => executar(() => _repositorio.salvar(viagem));

  Future<String?> remover(String id) => executar(() => _repositorio.remover(id));
}
