import '../models/viagem.dart';
import 'repositorio_base.dart';

class ViagemRepository extends RepositorioBase {
  ViagemRepository(super.banco, super.aoAlterar);

  @override
  String get tabela => 'viagens';

  // lista com o total gasto
  Future<List<Viagem>> listar(String usuarioId) async {
    final db = await banco.db;
    final linhas = await db.rawQuery('''
      SELECT v.*,
        COALESCE((SELECT SUM(d.valor) FROM despesas d
                  WHERE d.viagem_id = v.id AND d.excluido = 0), 0) AS total_gasto
      FROM viagens v
      WHERE v.usuario_id = ? AND v.excluido = 0
      ORDER BY v.data_inicio DESC
    ''', [usuarioId]);
    return linhas.map(Viagem.fromMap).toList();
  }

  Future<void> salvar(Viagem viagem) => gravarLocal(viagem.toMap());

  // exclui junto participantes e despesas
  Future<void> remover(String id) async {
    final db = await banco.db;
    const marcar = {'excluido': 1, 'sincronizado': 0};
    await db.transaction((txn) async {
      await txn.update('despesas', marcar, where: 'viagem_id = ?', whereArgs: [id]);
      await txn.update('participantes', marcar, where: 'viagem_id = ?', whereArgs: [id]);
      await txn.update('viagens', marcar, where: 'id = ?', whereArgs: [id]);
    });
    aoAlterar();
  }
}
