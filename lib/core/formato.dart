import 'package:intl/intl.dart';

import 'banco.dart';
import 'doses.dart';
import 'tipo.dart';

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
  final t = DateFormat(
    "EEEE, d 'de' MMMM",
    'pt_BR',
  ).format(d).replaceFirst('-feira', '');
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

String diaMes(DateTime d) => _diaMes.format(d);

String diaHoraCurto(DateTime d) => '${_diaMes.format(d)} · ${horaDe(d)}';

const _mesesCurtos = [
  'jan',
  'fev',
  'mar',
  'abr',
  'mai',
  'jun',
  'jul',
  'ago',
  'set',
  'out',
  'nov',
  'dez',
];

String acabaEm(int dias) => switch (dias) {
  0 => 'acaba hoje',
  1 => 'acaba em 1 dia',
  _ => 'acaba em $dias dias',
};

String diaMesCurto(DateTime d) => '${d.day} ${_mesesCurtos[d.month - 1]}';

String mesExtenso(DateTime d) => DateFormat('MMMM', 'pt_BR').format(d);

String numeroTexto(double n, {bool fracao = false}) {
  final inteiro = n.floor();
  final simbolo = switch (n - inteiro) {
    0.25 => '¼',
    0.5 => '½',
    0.75 => '¾',
    _ => null,
  };
  if (fracao && simbolo != null) {
    return inteiro == 0 ? simbolo : '$inteiro $simbolo';
  }
  return NumberFormat('#,##0.##', 'pt_BR').format(n);
}

// Fração (¼ ½ ¾) só no comprimido, que se parte; no resto, decimal com vírgula.
String doseTexto(double n, Tipo tipo) =>
    numeroTexto(n, fracao: tipo == Tipo.comprimido);

String quantidadeTexto(double n, Tipo tipo) =>
    '${doseTexto(n, tipo)} ${n > 0 && n <= 1 ? tipo.singular : tipo.plural}';

String detalheDose(DoseDoDia d) => [
  d.remedio.dosagem,
  quantidadeTexto(d.horario.unidadesPorDose, d.remedio.tipoRemedio),
].whereType<String>().join(' · ');
