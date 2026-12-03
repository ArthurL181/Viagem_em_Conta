import 'package:uuid/uuid.dart';

import '../../core/erros.dart';
import '../models/categoria.dart';
import 'repositorio_base.dart';

class CategoriaRepository extends RepositorioBase {
  CategoriaRepository(super.banco, super.aoAlterar);

  @override
  String get tabela => 'categorias';

  Future<List<Categoria>> listar(String usuarioId) async {
    final db = await banco.db;
    final linhas = await db.query(
      tabela,
      where: 'usuario_id = ? AND excluido = 0',
      whereArgs: [usuarioId],
      orderBy: 'nome COLLATE NOCASE',
    );
    return linhas.map(Categoria.fromMap).toList();
  }

  Future<void> salvar(Categoria categoria) => gravarLocal(categoria.toMap());

  // não deixa excluir se tiver despesa
  Future<void> remover(String id) async {
    final despesas = await contarDespesasPor('categoria_id', id);
    if (despesas > 0) {
      throw RegraNegocioException(
        'Não é possível remover: existem $despesas despesa(s) nesta categoria.',
      );
    }
    await marcarExcluido(id);
  }

  // categorias padrão do cadastro
  Future<void> criarPadroes(String usuarioId) async {
    const padroes = {
      'Alimentação': 0xFFFB8C00,
      'Transporte': 0xFF1E88E5,
      'Hospedagem': 0xFF8E24AA,
    };
    for (final entrada in padroes.entries) {
      await salvar(Categoria(
        id: const Uuid().v4(),
        usuarioId: usuarioId,
        nome: entrada.key,
        cor: entrada.value,
      ));
    }
  }
}
