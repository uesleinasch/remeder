import 'package:drift/drift.dart';

import 'banco.dart';

class RemedioEstoque {
  RemedioEstoque(this.remedio, this.estoque);
  final Remedio remedio;
  final int estoque;
}

extension EstoqueQueries on Banco {
  Stream<List<RemedioEstoque>> watchRemediosComEstoque() {
    final q = customSelect(
      '''
SELECT r.id AS id,
  COALESCE((SELECT SUM(c.quantidade) FROM compras c WHERE c.remedio_id = r.id), 0)
  - COALESCE((SELECT SUM(h.unidades_por_dose) FROM doses d JOIN horarios h ON h.id = d.horario_id
      WHERE h.remedio_id = r.id AND d.tomada_em IS NOT NULL), 0) AS estoque
FROM remedios r
''',
      readsFrom: {remedios, compras, doses, horarios},
    );
    return q.watch().asyncMap((rows) async {
      final est = {
        for (final r in rows) r.read<int>('id'): r.read<int>('estoque'),
      };
      final lista = await (select(
        remedios,
      )..orderBy([(t) => OrderingTerm.asc(t.nome)])).get();
      return [for (final r in lista) RemedioEstoque(r, est[r.id] ?? 0)];
    });
  }

  Stream<int> watchEstoque(int remedioId) => watchRemediosComEstoque().map(
    (l) => l.firstWhere((e) => e.remedio.id == remedioId).estoque,
  );
}
