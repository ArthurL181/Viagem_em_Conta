import '../data/models/categoria.dart';
import '../data/remote/auth_service.dart';
import '../data/repositories/categoria_repository.dart';
import 'crud_cubit.dart';

class CategoriaCubit extends CrudCubit<Categoria> {
  CategoriaCubit(this._repositorio, this._auth);

  final CategoriaRepository _repositorio;
  final AuthService _auth;

  @override
  Future<List<Categoria>> buscar() async {
    final usuarioId = _auth.sessao?.usuarioId;
    if (usuarioId == null) return [];
    return _repositorio.listar(usuarioId);
  }

  Future<String?> salvar(Categoria categoria) => executar(() => _repositorio.salvar(categoria));

  Future<String?> remover(String id) => executar(() => _repositorio.remover(id));
}
