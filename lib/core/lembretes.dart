import 'package:drift/drift.dart';

import 'banco.dart';
import 'doses.dart';
import 'formato.dart';

const diasDeLembrete = 14;
const adiarPor = Duration(minutes: 15);
const maxAdiamentos = 3;

class Lembrete {
  const Lembrete({
    required this.horarioId,
    required this.previstaPara,
    required this.quando,
    required this.titulo,
    required this.corpo,
    this.podeAdiar = true,
  });
  final int horarioId;
  final DateTime previstaPara;
  final DateTime quando;
  final String titulo;
  final String corpo;
  final bool podeAdiar;

  String get payload => '$horarioId|${previstaPara.toIso8601String()}';

  static (int, DateTime)? daDose(String? payload) {
    final partes = payload?.split('|');
    if (partes == null || partes.length != 2) return null;
    final id = int.tryParse(partes[0]);
    final quando = DateTime.tryParse(partes[1]);
    return id == null || quando == null ? null : (id, quando);
  }
}

List<Lembrete> proximosLembretes(
  List<(Horario, Remedio)> horarios,
  Set<(int, DateTime)> registradas,
  DateTime agora, {
  Map<(int, DateTime), Adiamento> adiados = const {},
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
      final previsto = previstoNo(dia, h.minutoDoDia);
      final adiado = adiados[(h.id, previsto)];
      final quando = adiado?.ate ?? previsto;
      if (!quando.isAfter(agora) ||
          previsto.isBefore(h.validoDesde) ||
          registradas.contains((h.id, previsto))) {
        continue;
      }
      lista.add(
        Lembrete(
          horarioId: h.id,
          previstaPara: previsto,
          quando: quando,
          titulo: 'Hora do remédio: ${r.nome}',
          corpo:
              '${detalheDose(DoseDoDia(h, r, previsto, null))} · ${horaDe(previsto)}',
          podeAdiar: (adiado?.vezes ?? 0) < maxAdiamentos,
        ),
      );
    }
  }
  return lista..sort((a, b) => a.quando.compareTo(b.quando));
}

extension LembretesQueries on Banco {
  Stream<List<Lembrete>> watchLembretes() => customSelect(
    'SELECT 1',
    readsFrom: {horarios, remedios, doses, adiamentos},
  ).watch().asyncMap((_) => lembretes());

  Future<List<Lembrete>> lembretes() async {
    final agora = relogio();
    final hoje = DateTime(agora.year, agora.month, agora.day);
    final hs = await (select(horarios)..where((h) => h.ativo.equals(true)))
        .join([innerJoin(remedios, remedios.id.equalsExp(horarios.remedioId))])
        .get();
    final ds = await (select(
      doses,
    )..where((d) => d.previstaPara.isBiggerOrEqualValue(hoje))).get();
    final as = await (select(
      adiamentos,
    )..where((a) => a.previstaPara.isBiggerOrEqualValue(hoje))).get();
    return proximosLembretes(
      [for (final r in hs) (r.readTable(horarios), r.readTable(remedios))],
      {for (final d in ds) (d.horarioId, d.previstaPara)},
      agora,
      adiados: {for (final a in as) (a.horarioId, a.previstaPara): a},
    );
  }

  SimpleSelectStatement<$AdiamentosTable, Adiamento> _adiamento(
    int horarioId,
    DateTime previstaPara,
  ) => select(adiamentos)
    ..where(
      (a) =>
          a.horarioId.equals(horarioId) & a.previstaPara.equals(previstaPara),
    );

  Future<Adiamento?> adiamentoDe(int horarioId, DateTime previstaPara) =>
      _adiamento(horarioId, previstaPara).getSingleOrNull();

  Stream<int> watchVezesAdiada(int horarioId, DateTime previstaPara) =>
      _adiamento(
        horarioId,
        previstaPara,
      ).watchSingleOrNull().map((a) => a?.vezes ?? 0);

  Future<void> voltarAdiamento(
    int horarioId,
    DateTime previstaPara,
    Adiamento? antes,
  ) => antes == null
      ? (delete(adiamentos)..where(
              (a) =>
                  a.horarioId.equals(horarioId) &
                  a.previstaPara.equals(previstaPara),
            ))
            .go()
      : into(adiamentos).insertOnConflictUpdate(antes);

  Future<DateTime?> adiar(int horarioId, DateTime previstaPara) =>
      transaction(() async {
        final vezes = (await adiamentoDe(horarioId, previstaPara))?.vezes ?? 0;
        if (vezes >= maxAdiamentos) return null;
        final ate = relogio().add(adiarPor);
        await into(adiamentos).insert(
          AdiamentosCompanion.insert(
            horarioId: horarioId,
            previstaPara: previstaPara,
            vezes: vezes + 1,
            ate: ate,
          ),
          onConflict: DoUpdate(
            (_) =>
                AdiamentosCompanion(vezes: Value(vezes + 1), ate: Value(ate)),
            target: [adiamentos.horarioId, adiamentos.previstaPara],
          ),
        );
        return ate;
      });
}
