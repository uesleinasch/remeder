import 'package:drift/drift.dart';

import 'banco.dart';

enum EstadoDose { atrasada, pendente, tomada, pulada }

class DoseDoDia {
  DoseDoDia(this.horario, this.remedio, this.previstaPara, this.dose);
  final Horario horario;
  final Remedio remedio;
  final DateTime previstaPara;
  final Dose? dose;

  EstadoDose estado(DateTime agora) {
    if (dose?.tomadaEm != null) return EstadoDose.tomada;
    if (dose?.pulada ?? false) return EstadoDose.pulada;
    return previstaPara.isBefore(agora)
        ? EstadoDose.atrasada
        : EstadoDose.pendente;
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
      final porChave = {for (final d in ds) (d.horarioId, d.previstaPara): d};
      final lista = <DoseDoDia>[];
      for (final r in hs) {
        final h = r.readTable(horarios);
        if (h.diasSemanaMascara & (1 << (inicio.weekday - 1)) == 0) continue;
        final previsto = inicio.add(Duration(minutes: h.minutoDoDia));
        lista.add(
          DoseDoDia(
            h,
            r.readTable(remedios),
            previsto,
            porChave[(h.id, previsto)],
          ),
        );
      }
      lista.sort((a, b) => a.previstaPara.compareTo(b.previstaPara));
      return lista;
    });
  }

  Future<void> registrarDose(
    int horarioId,
    DateTime previstaPara, {
    bool pulada = false,
  }) => into(doses).insert(
    DosesCompanion.insert(
      horarioId: horarioId,
      previstaPara: previstaPara,
      tomadaEm: Value(pulada ? null : DateTime.now()),
      pulada: Value(pulada),
    ),
    mode: InsertMode.insertOrIgnore,
  );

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
