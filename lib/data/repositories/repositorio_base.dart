import 'package:sqflite/sqflite.dart';

import '../local/app_database.dart';

// salva no sqlite e depois tenta enviar pra api
abstract class RepositorioBase {
  RepositorioBase(this.banco, this.aoAlterar);

  final AppDatabase banco;
  final void Function() aoAlterar;

  String get tabela;

  // insere ou atualiza
  Future<void> gravarLocal(Map<String, Object?> dados) async {
    final db = await banco.db;
    final existente = await db.query(
      tabela,
      columns: ['no_servidor'],
      where: 'id = ?',
      whereArgs: [dados['id']],
    );
    final noServidor = existente.isEmpty ? 0 : existente.first['no_servidor'] as int;

    await db.insert(
      tabela,
      {...dados, 'sincronizado': 0, 'excluido': 0, 'no_servidor': noServidor},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    aoAlterar();
  }

  // marca como excluído, o delete vai na sync
  Future<void> marcarExcluido(String id) async {
    final db = await banco.db;
    await db.update(
      tabela,
      {'excluido': 1, 'sincronizado': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
    aoAlterar();
  }

  Future<int> contarDespesasPor(String coluna, String id) async {
    final db = await banco.db;
    final resultado = await db.rawQuery(
      'SELECT COUNT(*) FROM despesas WHERE $coluna = ? AND excluido = 0',
      [id],
    );
    return Sqflite.firstIntValue(resultado) ?? 0;
  }
}
