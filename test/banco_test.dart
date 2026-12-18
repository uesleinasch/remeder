import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' show Value;
import 'package:remeder/core/banco.dart';
import 'package:remeder/core/doses.dart';
import 'package:remeder/core/estoque.dart';

void main() {
  late Banco db;
  setUp(() => db = Banco(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('apagar remédio apaga compras e impede dose duplicada', () async {
    final r = await db
        .into(db.remedios)
        .insert(RemediosCompanion.insert(nome: 'X'));
    await db
        .into(db.compras)
        .insert(
          ComprasCompanion.insert(
            remedioId: r,
            quantidade: 30,
            data: DateTime(2026),
          ),
        );
    final h = await db
        .into(db.horarios)
        .insert(HorariosCompanion.insert(remedioId: r, minutoDoDia: 480));
    final quando = DateTime(2026, 1, 1, 8);
    await db
        .into(db.doses)
        .insert(DosesCompanion.insert(horarioId: h, previstaPara: quando));
    expect(
      db
          .into(db.doses)
          .insert(DosesCompanion.insert(horarioId: h, previstaPara: quando)),
      throwsA(isA<Exception>()),
    );
    await (db.delete(db.remedios)..where((t) => t.id.equals(r))).go();
    expect(await db.select(db.compras).get(), isEmpty);
    expect(await db.select(db.doses).get(), isEmpty);
  });

  test(
    'previsão: horários + média das extras, dias, ajuste e embalagem',
    () async {
      relogio = () => DateTime(2026, 12, 17, 12);
      addTearDown(() => relogio = DateTime.now);
      final r = await db
          .into(db.remedios)
          .insert(RemediosCompanion.insert(nome: 'X'));
      await db
          .into(db.compras)
          .insert(
            ComprasCompanion.insert(
              remedioId: r,
              quantidade: 30,
              embalagem: const Value('cartela'),
              porEmbalagem: const Value(30),
              data: DateTime(2026, 12, 1),
            ),
          );
      await db
          .into(db.horarios)
          .insert(
            HorariosCompanion.insert(
              remedioId: r,
              minutoDoDia: 480,
              unidadesPorDose: const Value(1.5),
              diasSemanaMascara: const Value(0x1F),
            ),
          );
      await db
          .into(db.dosesExtras)
          .insert(
            DosesExtrasCompanion.insert(
              remedioId: r,
              quantidade: 3,
              tomadaEm: DateTime(2026, 12, 10),
            ),
          );
      await db
          .into(db.dosesExtras)
          .insert(
            DosesExtrasCompanion.insert(
              remedioId: r,
              quantidade: 9,
              tomadaEm: DateTime(2026, 10, 1),
            ),
          );
      var p = await db.previsao(r);
      expect(p.estoque, 30 - 3 - 9);
      expect(p.consumoPorDia, closeTo(1.5 * 5 / 7 + 3 / 30, 1e-9));
      expect(p.diasRestantes, (18 / (1.5 * 5 / 7 + 0.1)).floor());
      expect(p.ultimaCompra?.embalagem, 'cartela');
      expect(p.acabando, isFalse);
      await db.ajustarEstoque(r, p.estoque, 8);
      p = await db.previsao(r);
      expect(p.estoque, 8);
      expect(p.diasRestantes, 6);
      expect(p.acabando, isTrue, reason: '7 dias ou menos');
      expect(await db.watchDiasAviso().first, 7);
      await db.mudarDiasAviso(5);
      p = await db.previsao(r);
      expect(p.acabando, isFalse, reason: 'aviso com 5 dias');
      await db.mudarDiasAviso(6);
      expect(await db.watchDiasAviso().first, 6);
      expect((await db.previsao(r)).acabando, isTrue, reason: '6 dias');
    },
  );
}
