import 'package:drift/drift.dart';

import 'banco.dart';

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
