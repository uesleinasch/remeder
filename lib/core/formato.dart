import 'package:intl/intl.dart';

final _moeda = NumberFormat.currency(locale: 'pt_BR', symbol: r'R$');
final _data = DateFormat('dd/MM/yyyy');

String moeda(int centavos) => _moeda.format(centavos / 100);
String dataBr(DateTime d) => _data.format(d);

int? centavosDe(String texto) {
  final t = texto.trim().replaceAll(RegExp(r'[^\d,.]'), '');
  if (t.isEmpty) return null;
  final pontoDecimal = !t.contains(',') && RegExp(r'\.\d{1,2}$').hasMatch(t);
  final normal = pontoDecimal
      ? t.replaceAll(RegExp(r'\.(?=.*\.)'), '')
      : t.replaceAll('.', '').replaceAll(',', '.');
  final n = double.tryParse(normal);
  return n == null ? null : (n * 100).round();
}

String horaTexto(int minutoDoDia) =>
    '${(minutoDoDia ~/ 60).toString().padLeft(2, '0')}:${(minutoDoDia % 60).toString().padLeft(2, '0')}';

const diasCurtos = ['seg', 'ter', 'qua', 'qui', 'sex', 'sáb', 'dom'];

String diasTexto(int mascara) {
  if (mascara == 127) return 'todos os dias';
  return [
    for (var i = 0; i < 7; i++)
      if (mascara & (1 << i) != 0) diasCurtos[i],
  ].join(', ');
}

String diaExtenso(DateTime d) {
  final t = DateFormat("EEEE, d 'de' MMMM", 'pt_BR').format(d);
  return t[0].toUpperCase() + t.substring(1);
}
