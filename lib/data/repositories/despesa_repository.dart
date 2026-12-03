import '../models/despesa.dart';
import 'repositorio_base.dart';

class DespesaRepository extends RepositorioBase {
  DespesaRepository(super.banco, super.aoAlterar);

  @override
  String get tabela => 'despesas';

  // mais recentes primeiro
  Future<List<Despesa>> listar(String viagemId) async {
    final db = await banco.db;
    final linhas = await db.rawQuery('''
      SELECT d.*,
        c.nome AS categoria_nome, c.cor AS categoria_cor,
        p.nome AS participante_nome
      FROM despesas d
      LEFT JOIN categorias c ON c.id = d.categoria_id
      LEFT JOIN participantes p ON p.id = d.participante_id
      WHERE d.viagem_id = ? AND d.excluido = 0
      ORDER BY d.data DESC, d.rowid DESC
    ''', [viagemId]);
    return linhas.map(Despesa.fromMap).toList();
  }

  Future<void> salvar(Despesa despesa) => gravarLocal(despesa.toMap());

  Future<void> remover(String id) => marcarExcluido(id);
}
