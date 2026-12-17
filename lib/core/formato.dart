import 'package:intl/intl.dart';

final _moeda = NumberFormat.currency(locale: 'pt_BR', symbol: r'R$');
final _data = DateFormat('dd/MM/yyyy');
final _diaMes = DateFormat('dd/MM');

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

String horaDe(DateTime d) => horaTexto(d.hour * 60 + d.minute);

String quandoTexto(DateTime previsto, DateTime agora) {
  final dias =
      (DateTime(agora.year, agora.month, agora.day)
                  .difference(
                    DateTime(previsto.year, previsto.month, previsto.day),
                  )
                  .inHours /
              24)
          .round();
  final dia = switch (dias) {
    0 => 'Hoje',
    1 => 'Ontem',
    _ => dataBr(previsto),
  };
  return '$dia, ${horaDe(previsto)}';
}

String diaHoraCurto(DateTime d) => '${_diaMes.format(d)} · ${horaDe(d)}';

String mesExtenso(DateTime d) => DateFormat('MMMM', 'pt_BR').format(d);

String formaSingular(String? forma) {
  final f = forma?.trim().toLowerCase() ?? '';
  return f.isEmpty ? 'unidade' : f;
}

String formaPlural(String? forma) {
  final f = formaSingular(forma);
  if (RegExp(r'[aeiouáéó]$').hasMatch(f)) return '${f}s';
  if (RegExp(r'[rz]$').hasMatch(f)) return '${f}es';
  return f;
}

String quantidadeTexto(int n, String? forma) =>
    '$n ${n == 1 ? formaSingular(forma) : formaPlural(forma)}';
