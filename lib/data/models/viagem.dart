import '../../core/formatadores.dart';

class Viagem {
  const Viagem({
    required this.id,
    required this.usuarioId,
    required this.nome,
    required this.destino,
    required this.dataInicio,
    required this.dataFim,
    required this.orcamento,
    this.totalGasto = 0,
  });

  final String id;
  final String usuarioId;
  final String nome;
  final String destino;
  final DateTime dataInicio;
  final DateTime dataFim;
  final double orcamento;

  // soma das despesas
  final double totalGasto;

  double get percentualGasto => orcamento <= 0 ? 0 : totalGasto / orcamento;
  bool get excedeuOrcamento => totalGasto > orcamento;

  factory Viagem.fromMap(Map<String, Object?> m) => Viagem(
        id: m['id'] as String,
        usuarioId: m['usuario_id'] as String,
        nome: m['nome'] as String,
        destino: m['destino'] as String,
        dataInicio: DateTime.parse(m['data_inicio'] as String),
        dataFim: DateTime.parse(m['data_fim'] as String),
        orcamento: (m['orcamento'] as num).toDouble(),
        totalGasto: (m['total_gasto'] as num?)?.toDouble() ?? 0,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'usuario_id': usuarioId,
        'nome': nome,
        'destino': destino,
        'data_inicio': dataIso(dataInicio),
        'data_fim': dataIso(dataFim),
        'orcamento': orcamento,
      };
}
