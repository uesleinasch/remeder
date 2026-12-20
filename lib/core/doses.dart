import 'package:drift/drift.dart';

import 'banco.dart';

enum EstadoDose { atrasada, pendente, tomada, pulada, esquecida }

enum SecaoDose { atrasadas, agora, depois }

const janelaAgora = Duration(minutes: 60);

DateTime Function() relogio = DateTime.now;

DateTime previstoNo(DateTime dia, int minutoDoDia) =>
    DateTime(dia.year, dia.month, dia.day, minutoDoDia ~/ 60, minutoDoDia % 60);

class DoseDoDia {
  DoseDoDia(this.horario, this.remedio, this.previstaPara, this.dose);
  final Horario horario;
  final Remedio remedio;
  final DateTime previstaPara;
  final Dose? dose;

  EstadoDose estado(DateTime agora) {
    if (dose case final d?) {
      if (d.tomadaEm != null) return EstadoDose.tomada;
      return d.pulada ? EstadoDose.pulada : EstadoDose.esquecida;
    }
    return agora.isAfter(previstaPara.add(janelaAgora))
        ? EstadoDose.atrasada
        : EstadoDose.pendente;
  }

  SecaoDose secao(DateTime agora) {
    if (agora.isBefore(previstaPara)) return SecaoDose.depois;
    final quando = dose == null ? agora : dose!.tomadaEm;
    return quando != null && quando.isAfter(previstaPara.add(janelaAgora))
        ? SecaoDose.atrasadas
        : SecaoDose.agora;
  }

  bool get registrada => dose != null;
}

extension DosesQueries on Banco {
  Stream<List<DoseDoDia>> watchDosesDoDia(DateTime dia) {
    final inicio = DateTime(dia.year, dia.month, dia.day);
    final fim = DateTime(dia.year, dia.month, dia.day + 1);
    final gatilho = customSelect(
      'SELECT 1',
      readsFrom: {horarios, remedios, doses},
    ).watch();
    return gatilho.asyncMap((_) async {
      final hs = await (select(horarios)..where((h) => h.ativo.equals(true)))
          .join([
            innerJoin(remedios, remedios.id.equalsExp(horarios.remedioId)),
          ])
          .get();
      final ds =
          await (select(doses)..where(
                (d) =>
                    d.previstaPara.isBiggerOrEqualValue(inicio) &
                    d.previstaPara.isSmallerThanValue(fim),
              ))
              .get();
      final porHorario = {for (final d in ds) d.horarioId: d};
      final lista = <DoseDoDia>[];
      for (final r in hs) {
        final h = r.readTable(horarios);
        if (h.diasSemanaMascara & (1 << (inicio.weekday - 1)) == 0) continue;
        final previsto = previstoNo(inicio, h.minutoDoDia);
        final dose = porHorario[h.id];
        if (dose == null && previsto.isBefore(h.validoDesde)) continue;
        lista.add(DoseDoDia(h, r.readTable(remedios), previsto, dose));
      }
      lista.sort((a, b) => a.previstaPara.compareTo(b.previstaPara));
      return lista;
    });
  }

  Future<void> registrarDose(
    int horarioId,
    DateTime previstaPara, {
    bool pulada = false,
  }) => transaction(() async {
    final h = await (select(
      horarios,
    )..where((t) => t.id.equals(horarioId))).getSingle();
    if (await _doseNoDia(horarioId, previstaPara) != null) return;
    await into(doses).insert(
      DosesCompanion.insert(
        horarioId: horarioId,
        previstaPara: previstaPara,
        tomadaEm: Value(pulada ? null : relogio()),
        pulada: Value(pulada),
        unidades: Value(h.unidadesPorDose),
      ),
    );
  });

  Future<Dose?> _doseNoDia(int horarioId, DateTime quando) {
    final dia = DateTime(quando.year, quando.month, quando.day);
    return (select(doses)..where(
          (d) =>
              d.horarioId.equals(horarioId) &
              d.previstaPara.isBiggerOrEqualValue(dia) &
              d.previstaPara.isSmallerThanValue(
                DateTime(dia.year, dia.month, dia.day + 1),
              ),
        ))
        .getSingleOrNull();
  }

  Future<void> salvarHorario(Horario antigo, HorariosCompanion novo) =>
      (update(horarios)..where((h) => h.id.equals(antigo.id))).write(novo);

  Future<void> registrarEsquecidas() => transaction(() async {
    final agora = relogio();
    final hoje = DateTime(agora.year, agora.month, agora.day);
    // shortcut: olha só 60 dias para trás; app fechado por mais tempo deixa os dias antigos sem registro.
    final limite = DateTime(hoje.year, hoje.month, hoje.day - 60);
    final hs = await (select(horarios)..where((h) => h.ativo)).get();
    for (final h in hs) {
      final desde = h.validoDesde.isAfter(limite) ? h.validoDesde : limite;
      var dia = DateTime(desde.year, desde.month, desde.day);
      final ja = {
        for (final d
            in await (select(doses)..where(
                  (d) =>
                      d.horarioId.equals(h.id) &
                      d.previstaPara.isBiggerOrEqualValue(dia),
                ))
                .get())
          DateTime(
            d.previstaPara.year,
            d.previstaPara.month,
            d.previstaPara.day,
          ),
      };
      for (
        ;
        dia.isBefore(hoje);
        dia = DateTime(dia.year, dia.month, dia.day + 1)
      ) {
        if (h.diasSemanaMascara & (1 << (dia.weekday - 1)) == 0) continue;
        final previsto = previstoNo(dia, h.minutoDoDia);
        if (previsto.isBefore(h.validoDesde) || ja.contains(dia)) continue;
        await into(doses).insert(
          DosesCompanion.insert(
            horarioId: h.id,
            previstaPara: previsto,
            unidades: Value(h.unidadesPorDose),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    }
  });

  Future<void> desfazerDose(int doseId) =>
      (delete(doses)..where((d) => d.id.equals(doseId))).go();

  Stream<List<(Dose, Horario)>> watchHistorico(
    int remedioId, {
    int limite = 10,
  }) {
    final q =
        select(doses)
            .join([innerJoin(horarios, horarios.id.equalsExp(doses.horarioId))])
          ..where(horarios.remedioId.equals(remedioId))
          ..orderBy([OrderingTerm.desc(doses.previstaPara)])
          ..limit(limite);
    return q.watch().map(
      (rows) => [
        for (final r in rows) (r.readTable(doses), r.readTable(horarios)),
      ],
    );
  }
}
