import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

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
}

class Doses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get horarioId =>
      integer().references(Horarios, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get previstaPara => dateTime()();
  DateTimeColumn get tomadaEm => dateTime().nullable()();
  BoolColumn get pulada => boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {horarioId, previstaPara},
  ];
}

@DriftDatabase(tables: [Remedios, Compras, Horarios, Doses])
class Banco extends _$Banco {
  Banco([QueryExecutor? e]) : super(e ?? driftDatabase(name: 'remeder'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (d) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
