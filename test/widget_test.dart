import 'package:flutter_test/flutter_test.dart';
import 'package:viagem_em_conta/core/formatadores.dart';

// Mantido simples de propósito: o teste padrão do "flutter create"
// usaria a tela de contador, que não existe neste app.
void main() {
  test('formata data no padrão do banco', () {
    expect(dataIso(DateTime(2026, 12, 3)), '2026-12-03');
  });
}
