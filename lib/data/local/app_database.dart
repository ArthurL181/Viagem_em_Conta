import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

// banco local
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get db async => _db ??= await _abrir();

  // colunas que vão pra api, na ordem de envio
  static const colunasRemotas = <String, List<String>>{
    'categorias': ['id', 'usuario_id', 'nome', 'cor'],
    'viagens': ['id', 'usuario_id', 'nome', 'destino', 'data_inicio', 'data_fim', 'orcamento'],
    'participantes': ['id', 'viagem_id', 'nome', 'telefone'],
    'despesas': [
      'id', 'viagem_id', 'categoria_id', 'participante_id',
      'descricao', 'valor', 'data', 'comprovante_url',
    ],
  };

  // controle da sync: sincronizado, excluido e no_servidor (POST ou PATCH)
  static const _controle = '''
    sincronizado INTEGER NOT NULL DEFAULT 0,
    excluido INTEGER NOT NULL DEFAULT 0,
    no_servidor INTEGER NOT NULL DEFAULT 0''';

  Future<Database> _abrir() async {
    final caminho = join(await getDatabasesPath(), 'viagem_em_conta.db');
    return openDatabase(caminho, version: 1, onCreate: _criar);
  }

  Future<void> _criar(Database db, int versao) async {
    await db.execute('''
      CREATE TABLE categorias(
        id TEXT PRIMARY KEY,
        usuario_id TEXT NOT NULL,
        nome TEXT NOT NULL,
        cor INTEGER NOT NULL,
        $_controle)''');
    await db.execute('''
      CREATE TABLE viagens(
        id TEXT PRIMARY KEY,
        usuario_id TEXT NOT NULL,
        nome TEXT NOT NULL,
        destino TEXT NOT NULL,
        data_inicio TEXT NOT NULL,
        data_fim TEXT NOT NULL,
        orcamento REAL NOT NULL,
        $_controle)''');
    await db.execute('''
      CREATE TABLE participantes(
        id TEXT PRIMARY KEY,
        viagem_id TEXT NOT NULL,
        nome TEXT NOT NULL,
        telefone TEXT,
        $_controle)''');
    await db.execute('''
      CREATE TABLE despesas(
        id TEXT PRIMARY KEY,
        viagem_id TEXT NOT NULL,
        categoria_id TEXT NOT NULL,
        participante_id TEXT NOT NULL,
        descricao TEXT NOT NULL,
        valor REAL NOT NULL,
        data TEXT NOT NULL,
        comprovante_url TEXT,
        foto_local TEXT,
        $_controle)''');
  }

  // limpa ao sair
  Future<void> limpar() async {
    final banco = await db;
    for (final tabela in colunasRemotas.keys) {
      await banco.delete(tabela);
    }
  }
}
