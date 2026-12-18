import 'package:drift/drift.dart';

import 'banco.dart';

enum EstadoDose { atrasada, pendente, tomada, pulada }

enum SecaoDose { atrasadas, agora, depois }

const janelaAgora = Duration(minutes: 60);

DateTime Function() relogio = DateTime.now;

class DoseDoDia {
  DoseDoDia(this.horario, this.remedio, this.previstaPara, this.dose);
  final Horario horario;
  final Remedio remedio;
  final DateTime previstaPara;
  final Dose? dose;

  EstadoDose estado(DateTime agora) {
    if (dose?.tomadaEm != null) return EstadoDose.tomada;
    if (dose?.pulada ?? false) return EstadoDose.pulada;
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
      tomadaEm: Value(pulada ? null : relogio()),
      pulada: Value(pulada),
    ),
    mode: InsertMode.insertOrIgnore,
  );

  Future<void> salvarHorario(Horario antigo, HorariosCompanion novo) =>
      transaction(() async {
        final mudouDose =
            novo.minutoDoDia.value != antigo.minutoDoDia ||
            novo.unidadesPorDose.value != antigo.unidadesPorDose;
        final temDose = await (select(
          doses,
        )..where((d) => d.horarioId.equals(antigo.id))).get();
        if (!mudouDose || temDose.isEmpty) {
          await (update(
            horarios,
          )..where((h) => h.id.equals(antigo.id))).write(novo);
          return;
        }
        await (update(horarios)..where((h) => h.id.equals(antigo.id))).write(
          const HorariosCompanion(ativo: Value(false)),
        );
        final id = await into(horarios).insert(novo);
        final hoje = relogio();
        final inicio = DateTime(hoje.year, hoje.month, hoje.day);
        for (final d in temDose.where(
          (d) => !d.previstaPara.isBefore(inicio),
        )) {
          final dia = DateTime(
            d.previstaPara.year,
            d.previstaPara.month,
            d.previstaPara.day,
          );
          await (update(doses)..where((x) => x.id.equals(d.id))).write(
            DosesCompanion(
              horarioId: Value(id),
              previstaPara: Value(
                dia.add(Duration(minutes: novo.minutoDoDia.value)),
              ),
            ),
          );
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
