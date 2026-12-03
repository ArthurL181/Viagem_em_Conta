import 'package:intl/intl.dart';

final _moeda = NumberFormat.currency(locale: 'pt_BR', symbol: r'R$');
final _data = DateFormat('dd/MM/yyyy', 'pt_BR');

String formatarMoeda(double valor) => _moeda.format(valor);

String formatarData(DateTime data) => _data.format(data);

// yyyy-MM-dd
String dataIso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

// aceita 12,50 e 12.5
double? lerValor(String texto) {
  var t = texto.trim().replaceAll(r'R$', '').replaceAll(' ', '');
  if (t.contains(',')) t = t.replaceAll('.', '').replaceAll(',', '.');
  return double.tryParse(t);
}
