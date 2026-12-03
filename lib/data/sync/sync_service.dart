import 'dart:io';

import 'package:sqflite/sqflite.dart';

import '../../core/config.dart';
import '../local/app_database.dart';
import '../remote/api_client.dart';

// envia os pendentes e depois baixa do servidor
class SyncService {
  SyncService(this._banco, this._api);

  final AppDatabase _banco;
  final ApiClient _api;

  Iterable<String> get _tabelas => AppDatabase.colunasRemotas.keys;

  Future<int> contarPendentes() async {
    final db = await _banco.db;
    var total = 0;
    for (final tabela in _tabelas) {
      total += Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM $tabela WHERE sincronizado = 0'),
          ) ??
          0;
    }
    return total;
  }

  Future<void> sincronizar(String usuarioId) async {
    await _enviarPendentes(usuarioId);
    await _baixarDoServidor();
  }

  Future<void> _enviarPendentes(String usuarioId) async {
    final db = await _banco.db;

    // deletes (filhos primeiro)
    for (final tabela in _tabelas.toList().reversed) {
      final excluidos = await db.query(tabela, where: 'sincronizado = 0 AND excluido = 1');
      for (final linha in excluidos) {
        final id = linha['id'] as String;
        // se nunca foi pro servidor, só apaga local
        if (linha['no_servidor'] == 1) {
          await _api.remover(tabela, id);
        }
        await db.delete(tabela, where: 'id = ?', whereArgs: [id]);
      }
    }

    // inserts e updates (pais primeiro)
    for (final tabela in _tabelas) {
      final colunas = AppDatabase.colunasRemotas[tabela]!;
      final pendentes = await db.query(tabela, where: 'sincronizado = 0 AND excluido = 0');
      for (final linha in pendentes) {
        final id = linha['id'] as String;
        final dados = <String, Object?>{for (final c in colunas) c: linha[c]};

        if (tabela == 'despesas') {
          final caminho = await _enviarComprovante(linha, usuarioId);
          if (caminho != null) dados['comprovante_url'] = caminho;
        }

        if (linha['no_servidor'] == 1) {
          await _api.atualizar(tabela, id, dados);
        } else {
          await _api.inserir(tabela, dados);
        }

        await db.update(
          tabela,
          {
            'sincronizado': 1,
            'no_servidor': 1,
            if (tabela == 'despesas') 'comprovante_url': dados['comprovante_url'],
          },
          where: 'id = ?',
          whereArgs: [id],
        );
      }
    }
  }

  // envia a foto e retorna o caminho
  Future<String?> _enviarComprovante(Map<String, Object?> despesa, String usuarioId) async {
    final caminhoLocal = despesa['foto_local'] as String?;
    if (caminhoLocal == null) return null;
    final arquivo = File(caminhoLocal);
    if (!await arquivo.exists()) return null;

    final caminhoRemoto = '$usuarioId/${despesa['id']}.jpg';
    await _api.enviarArquivo(
      SupabaseConfig.bucketComprovantes,
      caminhoRemoto,
      await arquivo.readAsBytes(),
    );
    return caminhoRemoto;
  }

  Future<void> _baixarDoServidor() async {
    final db = await _banco.db;

    for (final entrada in AppDatabase.colunasRemotas.entries) {
      final tabela = entrada.key;
      final colunas = entrada.value;
      final remotos = await _api.listar(tabela, colunas);

      await db.transaction((txn) async {
        final locais = await txn.query(
          tabela,
          columns: ['id', 'sincronizado', if (tabela == 'despesas') 'foto_local'],
        );
        final locaisPorId = {for (final l in locais) l['id'] as String: l};
        final idsRemotos = <String>{};

        for (final remoto in remotos) {
          final id = remoto['id'] as String;
          idsRemotos.add(id);
          final local = locaisPorId[id];

          // não sobrescreve o que está pendente
          if (local != null && local['sincronizado'] == 0) continue;

          await txn.insert(
            tabela,
            {
              for (final c in colunas) c: remoto[c],
              'sincronizado': 1,
              'excluido': 0,
              'no_servidor': 1,
              if (tabela == 'despesas') 'foto_local': local?['foto_local'],
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // apagado em outro aparelho
        for (final local in locais) {
          if (local['sincronizado'] == 1 && !idsRemotos.contains(local['id'])) {
            await txn.delete(tabela, where: 'id = ?', whereArgs: [local['id']]);
          }
        }
      });
    }
  }
}
