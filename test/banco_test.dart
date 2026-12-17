import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remeder/core/banco.dart';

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
}
