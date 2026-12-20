import 'package:drift/drift.dart';

import 'banco.dart';
import 'doses.dart' show relogio;

class RemedioEstoque {
  RemedioEstoque(this.remedio, this.estoque);
  final Remedio remedio;
  final double estoque;
}

extension EstoqueQueries on Banco {
  Stream<List<RemedioEstoque>> watchRemediosComEstoque() {
    final q = customSelect(
      '''
SELECT r.id AS id, CAST(
  COALESCE((SELECT SUM(c.quantidade) FROM compras c WHERE c.remedio_id = r.id), 0)
  + COALESCE((SELECT SUM(a.diferenca) FROM ajustes_estoque a WHERE a.remedio_id = r.id), 0)
  - COALESCE((SELECT SUM(d.unidades) FROM doses d JOIN horarios h ON h.id = d.horario_id
      WHERE h.remedio_id = r.id AND d.tomada_em IS NOT NULL), 0)
  - COALESCE((SELECT SUM(e.quantidade) FROM doses_extras e WHERE e.remedio_id = r.id), 0)
  AS REAL) AS estoque
FROM remedios r
''',
      readsFrom: {
        remedios,
        compras,
        doses,
        horarios,
        dosesExtras,
        ajustesEstoque,
      },
    );
    return q.watch().asyncMap((rows) async {
      final est = {
        for (final r in rows) r.read<int>('id'): r.read<double>('estoque'),
      };
      final lista = await (select(
        remedios,
      )..orderBy([(t) => OrderingTerm.asc(t.nome)])).get();
      return [for (final r in lista) RemedioEstoque(r, est[r.id] ?? 0)];
    });
  }

  Stream<double> watchEstoque(int remedioId) => watchRemediosComEstoque().map(
    (l) => l.firstWhere((e) => e.remedio.id == remedioId).estoque,
  );

  Future<bool> temMovimento(int remedioId) async {
    final r = await customSelect(
      '''
SELECT EXISTS (SELECT 1 FROM compras WHERE remedio_id = ?1)
  OR EXISTS (SELECT 1 FROM doses d JOIN horarios h ON h.id = d.horario_id
      WHERE h.remedio_id = ?1)
  OR EXISTS (SELECT 1 FROM doses_extras WHERE remedio_id = ?1) AS tem
''',
      variables: [Variable.withInt(remedioId)],
    ).getSingle();
    return r.read<bool>('tem');
  }

  Stream<double> watchConsumoPorDia(int remedioId) =>
      (select(
        horarios,
      )..where((h) => h.remedioId.equals(remedioId) & h.ativo)).watch().map(
        (hs) => hs.fold(
          0.0,
          (s, h) =>
              s + h.unidadesPorDose * _diasNaSemana(h.diasSemanaMascara) / 7,
        ),
      );
}

int _diasNaSemana(int mascara) =>
    [for (var d = 0; d < 7; d++) mascara >> d & 1].fold(0, (a, b) => a + b);

class Previsao {
  const Previsao({
    required this.estoque,
    required this.consumoPorDia,
    this.horariosPorDia = 0,
    this.ultimaCompra,
    this.diasAviso = 7,
  });
  final double estoque;
  final double consumoPorDia;
  final double horariosPorDia;
  final Compra? ultimaCompra;
  final int diasAviso;

  int? get diasRestantes => consumoPorDia > 0 && estoque > 0
      ? (estoque / consumoPorDia).floor()
      : null;

  bool get acabando => estoque <= 0 || (diasRestantes ?? 99) <= diasAviso;
}

extension PrevisaoQueries on Banco {
  Stream<int> watchDiasAviso() =>
      (select(preferencias))
          .watchSingleOrNull()
          .map((p) => p?.diasAvisoRecompra ?? 7);

  Future<void> mudarDiasAviso(int dias) => into(preferencias)
      .insertOnConflictUpdate(
        PreferenciasCompanion.insert(
          id: const Value(1),
          diasAvisoRecompra: Value(dias),
        ),
      );

  Stream<bool> watchNotificarDoses() =>
      (select(preferencias))
          .watchSingleOrNull()
          .map((p) => p?.notificarDoses ?? true);

  Future<void> mudarNotificarDoses(bool sim) => into(preferencias)
      .insertOnConflictUpdate(
        PreferenciasCompanion.insert(
          id: const Value(1),
          notificarDoses: Value(sim),
        ),
      );

  Stream<Previsao> watchPrevisao(int remedioId) => customSelect(
    'SELECT 1',
    readsFrom: {
      compras,
      doses,
      horarios,
      dosesExtras,
      ajustesEstoque,
      preferencias,
    },
  ).watch().asyncMap((_) => previsao(remedioId));

  Future<Previsao> previsao(int remedioId) async {
    final estoque = (await watchRemediosComEstoque().first)
        .firstWhere((e) => e.remedio.id == remedioId)
        .estoque;
    final horariosPorDia = await watchConsumoPorDia(remedioId).first;
    final desde = relogio().subtract(const Duration(days: 30));
    final extras =
        await (select(dosesExtras)..where(
              (e) =>
                  e.remedioId.equals(remedioId) &
                  e.tomadaEm.isBiggerOrEqualValue(desde),
            ))
            .get();
    final ultima =
        await (select(compras)
              ..where((c) => c.remedioId.equals(remedioId))
              ..orderBy([(c) => OrderingTerm.desc(c.data)])
              ..limit(1))
            .getSingleOrNull();
    return Previsao(
      diasAviso:
          (await select(preferencias).getSingleOrNull())?.diasAvisoRecompra ??
          7,
      estoque: estoque,
      consumoPorDia:
          horariosPorDia + extras.fold(0.0, (s, e) => s + e.quantidade) / 30,
      horariosPorDia: horariosPorDia,
      ultimaCompra: ultima,
    );
  }

  Future<void> ajustarEstoque(
    int remedioId,
    double calculado,
    double contado,
  ) => into(ajustesEstoque).insert(
    AjustesEstoqueCompanion.insert(
      remedioId: remedioId,
      diferenca: contado - calculado,
      data: relogio(),
    ),
  );

  Stream<List<(Remedio, Previsao)>> watchAcabando() =>
      customSelect(
        'SELECT 1',
        readsFrom: {
          remedios,
          compras,
          doses,
          horarios,
          dosesExtras,
          ajustesEstoque,
          preferencias,
        },
      ).watch().asyncMap((_) async {
        final lista = await (select(
          remedios,
        )..orderBy([(t) => OrderingTerm.asc(t.nome)])).get();
        return [
          for (final r in lista)
            if (await previsao(r.id) case final p
                when p.consumoPorDia > 0 && p.acabando)
              (r, p),
        ];
      });
}
