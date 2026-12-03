class Categoria {
  const Categoria({
    required this.id,
    required this.usuarioId,
    required this.nome,
    required this.cor,
  });

  final String id;
  final String usuarioId;
  final String nome;

  // ex: 0xFF43A047
  final int cor;

  factory Categoria.fromMap(Map<String, Object?> m) => Categoria(
        id: m['id'] as String,
        usuarioId: m['usuario_id'] as String,
        nome: m['nome'] as String,
        cor: (m['cor'] as num).toInt(),
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'usuario_id': usuarioId,
        'nome': nome,
        'cor': cor,
      };
}
