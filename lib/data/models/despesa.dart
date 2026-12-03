import '../../core/formatadores.dart';

class Despesa {
  const Despesa({
    required this.id,
    required this.viagemId,
    required this.categoriaId,
    required this.participanteId,
    required this.descricao,
    required this.valor,
    required this.data,
    this.comprovanteUrl,
    this.fotoLocal,
    this.categoriaNome,
    this.categoriaCor,
    this.participanteNome,
  });

  final String id;
  final String viagemId;
  final String categoriaId;
  final String participanteId;
  final String descricao;
  final double valor;
  final DateTime data;

  // caminho no storage
  final String? comprovanteUrl;

  // caminho da foto no celular
  final String? fotoLocal;

  // vêm do join
  final String? categoriaNome;
  final int? categoriaCor;
  final String? participanteNome;

  bool get temComprovante => fotoLocal != null || comprovanteUrl != null;

  factory Despesa.fromMap(Map<String, Object?> m) => Despesa(
        id: m['id'] as String,
        viagemId: m['viagem_id'] as String,
        categoriaId: m['categoria_id'] as String,
        participanteId: m['participante_id'] as String,
        descricao: m['descricao'] as String,
        valor: (m['valor'] as num).toDouble(),
        data: DateTime.parse(m['data'] as String),
        comprovanteUrl: m['comprovante_url'] as String?,
        fotoLocal: m['foto_local'] as String?,
        categoriaNome: m['categoria_nome'] as String?,
        categoriaCor: (m['categoria_cor'] as num?)?.toInt(),
        participanteNome: m['participante_nome'] as String?,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'viagem_id': viagemId,
        'categoria_id': categoriaId,
        'participante_id': participanteId,
        'descricao': descricao,
        'valor': valor,
        'data': dataIso(data),
        'comprovante_url': comprovanteUrl,
        'foto_local': fotoLocal,
      };
}
