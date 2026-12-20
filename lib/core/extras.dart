import 'package:drift/drift.dart';

import 'banco.dart';
import 'doses.dart' show relogio;

class ExtrasHoje {
  const ExtrasHoje(this.quantas, this.ultima);
  final int quantas;
  final DateTime? ultima;
}

enum AvisoExtra { intervalo, maximo }

extension ExtrasQueries on Banco {
  Stream<List<(DosesExtra, Remedio)>> watchExtrasDoDia(DateTime dia) {
    final inicio = DateTime(dia.year, dia.month, dia.day);
    final q =
        select(dosesExtras).join([
            innerJoin(remedios, remedios.id.equalsExp(dosesExtras.remedioId)),
          ])
          ..where(
            dosesExtras.tomadaEm.isBetweenValues(
              inicio,
              inicio.add(const Duration(days: 1)),
            ),
          )
          ..orderBy([OrderingTerm.desc(dosesExtras.tomadaEm)]);
    return q.watch().map(
      (rows) => [
        for (final r in rows) (r.readTable(dosesExtras), r.readTable(remedios)),
      ],
    );
  }

  Stream<List<DosesExtra>> watchExtras(int remedioId, {int limite = 10}) =>
      (select(dosesExtras)
            ..where((e) => e.remedioId.equals(remedioId))
            ..orderBy([(e) => OrderingTerm.desc(e.tomadaEm)])
            ..limit(limite))
          .watch();

  Stream<ExtrasHoje> watchExtrasHoje(int remedioId) =>
      watchExtras(remedioId, limite: 100).map((l) => extrasDoDia(l, relogio()));

  Future<int> registrarExtra(
    int remedioId,
    double quantidade,
    DateTime tomadaEm,
    String? motivo,
  ) => into(dosesExtras).insert(
    DosesExtrasCompanion.insert(
      remedioId: remedioId,
      quantidade: quantidade,
      tomadaEm: tomadaEm,
      motivo: Value(motivo),
    ),
  );

  Future<void> desfazerExtra(int id) =>
      (delete(dosesExtras)..where((e) => e.id.equals(id))).go();
}

ExtrasHoje extrasDoDia(List<DosesExtra> extras, DateTime agora) {
  final hoje = extras.where(
    (e) =>
        e.tomadaEm.year == agora.year &&
        e.tomadaEm.month == agora.month &&
        e.tomadaEm.day == agora.day,
  );
  return ExtrasHoje(hoje.length, extras.isEmpty ? null : extras.first.tomadaEm);
}

/// Receita: avisa (não proíbe) antes do intervalo mínimo ou acima do máximo do dia.
AvisoExtra? avisoExtra(Remedio r, ExtrasHoje hoje, DateTime quando) {
  final ultima = hoje.ultima;
  final intervalo = r.intervaloMinHoras;
  if (ultima != null &&
      intervalo != null &&
      quando.isBefore(ultima.add(Duration(hours: intervalo)))) {
    return AvisoExtra.intervalo;
  }
  final maximo = r.maxPorDia;
  if (maximo != null && hoje.quantas >= maximo) return AvisoExtra.maximo;
  return null;
}
