import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'doses.dart' show relogio;

import 'banco.steps.dart';

part 'banco.g.dart';

class Remedios extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text()();
  TextColumn get dosagem => text().nullable()();
  TextColumn get forma => text().nullable()();
  TextColumn get codigoBarras => text().nullable()();
  TextColumn get fotoPath => text().nullable()();
}

class Compras extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get remedioId =>
      integer().references(Remedios, #id, onDelete: KeyAction.cascade)();
  IntColumn get quantidade => integer()();
  IntColumn get valorCentavos => integer().nullable()();
  DateTimeColumn get data => dateTime()();
}

class Horarios extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get remedioId =>
      integer().references(Remedios, #id, onDelete: KeyAction.cascade)();
  IntColumn get minutoDoDia => integer()();
  IntColumn get unidadesPorDose => integer().withDefault(const Constant(1))();
  IntColumn get diasSemanaMascara =>
      integer().withDefault(const Constant(127))();
  BoolColumn get ativo => boolean().withDefault(const Constant(true))();
  DateTimeColumn get validoDesde => dateTime().clientDefault(() => relogio())();
}

class Doses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get horarioId =>
      integer().references(Horarios, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get previstaPara => dateTime()();
  DateTimeColumn get tomadaEm => dateTime().nullable()();
  BoolColumn get pulada => boolean().withDefault(const Constant(false))();
  IntColumn get unidades => integer().withDefault(const Constant(1))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {horarioId, previstaPara},
  ];
}

@DriftDatabase(tables: [Remedios, Compras, Horarios, Doses])
class Banco extends _$Banco {
  Banco([QueryExecutor? e]) : super(e ?? driftDatabase(name: 'remeder'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        final hoje = relogio();
        await m.alterTable(
          TableMigration(
            schema.horarios,
            columnTransformer: {
              schema.horarios.validoDesde: Variable(
                DateTime(hoje.year, hoje.month, hoje.day),
              ),
            },
            newColumns: [schema.horarios.validoDesde],
          ),
        );
        await m.addColumn(schema.doses, schema.doses.unidades);
        await customStatement(
          'UPDATE doses SET unidades = (SELECT unidades_por_dose FROM horarios '
          'WHERE horarios.id = doses.horario_id)',
        );
      },
    ),
    beforeOpen: (d) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
