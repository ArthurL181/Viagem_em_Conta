import '../../core/erros.dart';
import '../models/participante.dart';
import 'repositorio_base.dart';

class ParticipanteRepository extends RepositorioBase {
  ParticipanteRepository(super.banco, super.aoAlterar);

  @override
  String get tabela => 'participantes';

  // lista com o total pago
  Future<List<Participante>> listar(String viagemId) async {
    final db = await banco.db;
    final linhas = await db.rawQuery('''
      SELECT p.*,
        COALESCE((SELECT SUM(d.valor) FROM despesas d
                  WHERE d.participante_id = p.id AND d.excluido = 0), 0) AS total_pago
      FROM participantes p
      WHERE p.viagem_id = ? AND p.excluido = 0
      ORDER BY p.nome COLLATE NOCASE
    ''', [viagemId]);
    return linhas.map(Participante.fromMap).toList();
  }

  Future<void> salvar(Participante participante) => gravarLocal(participante.toMap());

  // não deixa excluir se tiver despesa
  Future<void> remover(String id) async {
    final despesas = await contarDespesasPor('participante_id', id);
    if (despesas > 0) {
      throw RegraNegocioException(
        'Não é possível remover: este participante pagou $despesas despesa(s).',
      );
    }
    await marcarExcluido(id);
  }
}
