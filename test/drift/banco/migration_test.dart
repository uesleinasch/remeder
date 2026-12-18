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
}
