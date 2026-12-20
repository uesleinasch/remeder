import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remeder/core/banco.dart';
import 'package:remeder/core/doses.dart';
import 'package:remeder/core/extras.dart';

void main() {
  late Banco db;
  final agora = DateTime(2026, 12, 17, 14);
  setUp(() {
    db = Banco(NativeDatabase.memory());
    relogio = () => agora;
  });
  tearDown(() async {
    relogio = DateTime.now;
    await db.close();
  });

  Future<Remedio> remedio({int? intervalo, int? maximo}) async {
    final id = await db
        .into(db.remedios)
        .insert(
          RemediosCompanion.insert(
            nome: 'Dipirona',
            seNecessario: const Value(true),
            intervaloMinHoras: Value(intervalo),
            maxPorDia: Value(maximo),
          ),
        );
    return (db.select(db.remedios)..where((r) => r.id.equals(id))).getSingle();
  }

  test(
    'conta só as extras de hoje; a última vale mesmo se foi ontem',
    () async {
      final r = await remedio(intervalo: 6, maximo: 4);
      await db.registrarExtra(r.id, 1, DateTime(2026, 12, 16, 23), null);
      var hoje = await db.watchExtrasHoje(r.id).first;
      expect(hoje.quantas, 0);
      expect(hoje.ultima, DateTime(2026, 12, 16, 23));
      expect(
        avisoExtra(r, hoje, DateTime(2026, 12, 17, 4)),
        AvisoExtra.intervalo,
        reason: 'ontem às 23h + 6h = 5h de hoje',
      );
      expect(avisoExtra(r, hoje, DateTime(2026, 12, 17, 5)), isNull);

      await db.registrarExtra(r.id, 1, DateTime(2026, 12, 17, 8), null);
      await db.registrarExtra(r.id, 1, DateTime(2026, 12, 17, 6), null);
      hoje = await db.watchExtrasHoje(r.id).first;
      expect(hoje.quantas, 2);
      expect(hoje.ultima, DateTime(2026, 12, 17, 8), reason: 'a mais tarde');
    },
  );

  test('intervalo mínimo vence o máximo; no limite exato não avisa', () async {
    final r = await remedio(intervalo: 4, maximo: 2);
    final duas = ExtrasHoje(2, DateTime(2026, 12, 17, 10));
    expect(
      avisoExtra(r, duas, DateTime(2026, 12, 17, 13, 59)),
      AvisoExtra.intervalo,
    );
    expect(avisoExtra(r, duas, DateTime(2026, 12, 17, 14)), AvisoExtra.maximo);
    final uma = ExtrasHoje(1, DateTime(2026, 12, 17, 10));
    expect(avisoExtra(r, uma, DateTime(2026, 12, 17, 14)), isNull);
  });

  test('sem intervalo nem máximo, nunca avisa', () async {
    final r = await remedio();
    final muitas = ExtrasHoje(9, DateTime(2026, 12, 17, 13, 59));
    expect(avisoExtra(r, muitas, agora), isNull);
    expect(avisoExtra(r, const ExtrasHoje(0, null), agora), isNull);
  });
}
