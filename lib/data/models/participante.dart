class Participante {
  const Participante({
    required this.id,
    required this.viagemId,
    required this.nome,
    this.telefone,
    this.totalPago = 0,
  });

  final String id;
  final String viagemId;
  final String nome;
  final String? telefone;

  // soma do que pagou
  final double totalPago;

  factory Participante.fromMap(Map<String, Object?> m) => Participante(
        id: m['id'] as String,
        viagemId: m['viagem_id'] as String,
        nome: m['nome'] as String,
        telefone: m['telefone'] as String?,
        totalPago: (m['total_pago'] as num?)?.toDouble() ?? 0,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'viagem_id': viagemId,
        'nome': nome,
        'telefone': telefone,
      };
}
