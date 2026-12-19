// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:remeder/core/banco.dart';
import 'package:remeder/core/doses.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;
import 'generated/schema_v8.dart' as v8;
import 'generated/schema_v9.dart' as v9;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = Banco(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  test(
    'v1 → v2: horário vale desde hoje 0h e dose leva as unidades do horário',
    () async {
      relogio = () => DateTime(2026, 12, 17, 15);
      addTearDown(() => relogio = DateTime.now);
      int s(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;
      final ontem = s(DateTime(2026, 12, 16, 8));

      await verifier.testWithDataIntegrity(
        oldVersion: 1,
        newVersion: 2,
        createOld: v1.DatabaseAtV1.new,
        createNew: v2.DatabaseAtV2.new,
        openTestedDatabase: Banco.new,
        createItems: (batch, oldDb) {
          batch.insert(
            oldDb.remedios,
            const v1.RemediosData(id: 1, nome: 'Losartana'),
          );
          batch.insert(
            oldDb.compras,
            v1.ComprasData(id: 1, remedioId: 1, quantidade: 30, data: ontem),
          );
          batch.insert(
            oldDb.horarios,
            const v1.HorariosData(
              id: 1,
              remedioId: 1,
              minutoDoDia: 480,
              unidadesPorDose: 2,
              diasSemanaMascara: 127,
              ativo: 1,
            ),
          );
          batch.insert(
            oldDb.doses,
            v1.DosesData(
              id: 1,
              horarioId: 1,
              previstaPara: ontem,
              tomadaEm: ontem,
              pulada: 0,
            ),
          );
        },
        validateItems: (newDb) async {
          final h = await newDb.select(newDb.horarios).getSingle();
          expect(h.validoDesde, s(DateTime(2026, 12, 17)));
          expect(h.unidadesPorDose, 2);
          final d = await newDb.select(newDb.doses).getSingle();
          expect(d.unidades, 2);
          expect(d.tomadaEm, ontem);
          expect(await newDb.select(newDb.compras).get(), hasLength(1));
        },
      );
    },
  );

  test(
    'v2 → v3: forma vira tipo, compra vira 1 caixa e quantidades viram REAL',
    () async {
      const ontem = 1765958400;
      await verifier.testWithDataIntegrity(
        oldVersion: 2,
        newVersion: 3,
        createOld: v2.DatabaseAtV2.new,
        createNew: v3.DatabaseAtV3.new,
        openTestedDatabase: Banco.new,
        createItems: (batch, oldDb) {
          for (final (id, forma) in [
            (1, 'Comprimido'),
            (2, 'Cápsula'),
            (3, 'gotas'),
            (4, 'Xarope'),
            (5, null),
          ]) {
            batch.insert(
              oldDb.remedios,
              v2.RemediosData(
                id: id,
                nome: 'R$id',
                dosagem: '50 mg',
                forma: forma,
              ),
            );
          }
          batch.insert(
            oldDb.compras,
            const v2.ComprasData(
              id: 1,
              remedioId: 1,
              quantidade: 42,
              valorCentavos: 1850,
              data: ontem,
            ),
          );
          batch.insert(
            oldDb.horarios,
            const v2.HorariosData(
              id: 1,
              remedioId: 1,
              minutoDoDia: 480,
              unidadesPorDose: 2,
              diasSemanaMascara: 127,
              ativo: 1,
              validoDesde: ontem,
            ),
          );
          batch.insert(
            oldDb.doses,
            const v2.DosesData(
              id: 1,
              horarioId: 1,
              previstaPara: ontem,
              tomadaEm: ontem,
              pulada: 0,
              unidades: 2,
            ),
          );
        },
        validateItems: (newDb) async {
          final tipos = {
            for (final r in await newDb.select(newDb.remedios).get())
              r.id: r.tipo,
          };
          expect(tipos, {
            1: 'comprimido',
            2: 'capsula',
            3: 'gotas',
            4: 'liquido',
            5: 'comprimido',
          });
          final r = await (newDb.select(
            newDb.remedios,
          )..where((t) => t.id.equals(1))).getSingle();
          expect(r.dosagem, '50 mg');
          expect(r.podePartir, 0);
          expect(r.gotasPorMl, 20);
          expect(r.seNecessario, 0);
          final c = await newDb.select(newDb.compras).getSingle();
          expect(c.quantidade, 42.0);
          expect(c.embalagem, 'caixa');
          expect(c.embalagens, 1);
          expect(c.porEmbalagem, 42.0);
          expect(c.valorCentavos, 1850);
          expect(
            (await newDb.select(newDb.horarios).getSingle()).unidadesPorDose,
            2.0,
          );
          expect((await newDb.select(newDb.doses).getSingle()).unidades, 2.0);
          expect(await newDb.select(newDb.dosesExtras).get(), isEmpty);
          expect(await newDb.select(newDb.ajustesEstoque).get(), isEmpty);
        },
      );
    },
  );

  test(
    'v8 → v9: a viagem única vira a de id 1 e leva as marcas da mala',
    () async {
      await verifier.testWithDataIntegrity(
        oldVersion: 8,
        newVersion: 9,
        createOld: v8.DatabaseAtV8.new,
        createNew: v9.DatabaseAtV9.new,
        openTestedDatabase: Banco.new,
        createItems: (batch, oldDb) {
          batch.insert(
            oldDb.remedios,
            const v8.RemediosData(
              id: 1,
              nome: 'Losartana',
              tipo: 'comprimido',
              podePartir: 0,
              gotasPorMl: 20,
              seNecessario: 0,
              doseSeNecessario: 1,
            ),
          );
          batch.insert(
            oldDb.viagens,
            const v8.ViagensData(
              id: 1,
              destino: 'Florianópolis',
              ida: 1797735600,
              volta: 1798340400,
            ),
          );
          batch.insert(
            oldDb.malas,
            const v8.MalasData(remedioId: 1, naMala: 1),
          );
        },
        validateItems: (newDb) async {
          final v = await newDb.select(newDb.viagens).getSingle();
          expect(v.id, 1);
          expect(v.destino, 'Florianópolis');
          expect(v.anotacoes, null);
          final m = await newDb.select(newDb.malas).getSingle();
          expect((m.viagemId, m.remedioId, m.naMala), (1, 1, 1));
        },
      );
    },
  );
}
