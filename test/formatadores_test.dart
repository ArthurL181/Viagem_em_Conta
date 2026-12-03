import 'package:flutter_test/flutter_test.dart';
import 'package:viagem_em_conta/core/formatadores.dart';

void main() {
  test('lerValor aceita vírgula e ponto', () {
    expect(lerValor('12,50'), 12.5);
    expect(lerValor('1.234,56'), 1234.56);
    expect(lerValor('12.5'), 12.5);
    expect(lerValor('abc'), isNull);
  });

  test('dataIso gera yyyy-MM-dd', () {
    expect(dataIso(DateTime(2026, 3, 7)), '2026-03-07');
  });
}
