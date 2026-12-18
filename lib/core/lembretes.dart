import 'package:drift/drift.dart';

import 'banco.dart';
import 'doses.dart';
import 'formato.dart';

const diasDeLembrete = 14;

class Lembrete {
  const Lembrete({
    required this.horarioId,
    required this.quando,
    required this.titulo,
    required this.corpo,
  });
  final int horarioId;
  final DateTime quando;
  final String titulo;
  final String corpo;
}

List<Lembrete> proximosLembretes(
  List<(Horario, Remedio)> horarios,
  Set<(int, DateTime)> registradas,
  DateTime agora, {
  int dias = diasDeLembrete,
}) {
  final hoje = DateTime(agora.year, agora.month, agora.day);
  final lista = <Lembrete>[];
  for (var i = 0; i < dias; i++) {
    final dia = DateTime(hoje.year, hoje.month, hoje.day + i);
    for (final (h, r) in horarios) {
      if (!h.ativo || h.diasSemanaMascara & (1 << (dia.weekday - 1)) == 0) {
        continue;
      }
      final quando = previstoNo(dia, h.minutoDoDia);
      if (!quando.isAfter(agora) ||
          quando.isBefore(h.validoDesde) ||
          registradas.contains((h.id, quando))) {
        continue;
      }
      lista.add(
        Lembrete(
          horarioId: h.id,
          quando: quando,
          titulo: 'Hora do remédio: ${r.nome}',
          corpo:
              '${detalheDose(DoseDoDia(h, r, quando, null))} · ${horaDe(quando)}',
        ),
      );
    }
  }
  return lista..sort((a, b) => a.quando.compareTo(b.quando));
}

extension LembretesQueries on Banco {
  Stream<List<Lembrete>> watchLembretes() => customSelect(
    'SELECT 1',
    readsFrom: {horarios, remedios, doses},
  ).watch().asyncMap((_) => lembretes());

  Future<List<Lembrete>> lembretes() async {
    final agora = relogio();
    final hs = await (select(horarios)..where((h) => h.ativo.equals(true)))
        .join([innerJoin(remedios, remedios.id.equalsExp(horarios.remedioId))])
        .get();
    final ds = await (select(
      doses,
    )..where((d) => d.previstaPara.isBiggerOrEqualValue(agora))).get();
    return proximosLembretes(
      [for (final r in hs) (r.readTable(horarios), r.readTable(remedios))],
      {for (final d in ds) (d.horarioId, d.previstaPara)},
      agora,
    );
  }
}
