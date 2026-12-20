import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'doses.dart' show relogio;

import 'banco.steps.dart';
import 'tipo.dart';

part 'banco.g.dart';

extension TipoDoRemedio on Remedio {
  Tipo get tipoRemedio => Tipo.de(tipo);
}

class Remedios extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text()();
  TextColumn get dosagem => text().nullable()();
  TextColumn get tipo => text().withDefault(const Constant('comprimido'))();
  BoolColumn get podePartir => boolean().withDefault(const Constant(false))();
  IntColumn get gotasPorMl => integer().withDefault(const Constant(20))();
  BoolColumn get seNecessario => boolean().withDefault(const Constant(false))();
  RealColumn get doseSeNecessario => real().withDefault(const Constant(1))();
  IntColumn get intervaloMinHoras => integer().nullable()();
  IntColumn get maxPorDia => integer().nullable()();
  TextColumn get codigoBarras => text().nullable()();
  TextColumn get fotoPath => text().nullable()();
}

class Compras extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get remedioId =>
      integer().references(Remedios, #id, onDelete: KeyAction.cascade)();
  RealColumn get quantidade => real()();
  TextColumn get embalagem => text().withDefault(const Constant('caixa'))();
  IntColumn get embalagens => integer().withDefault(const Constant(1))();
  RealColumn get porEmbalagem => real().nullable()();
  IntColumn get valorCentavos => integer().nullable()();
  DateTimeColumn get data => dateTime()();
}

class Horarios extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get remedioId =>
      integer().references(Remedios, #id, onDelete: KeyAction.cascade)();
  IntColumn get minutoDoDia => integer()();
  RealColumn get unidadesPorDose => real().withDefault(const Constant(1))();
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
  RealColumn get unidades => real().withDefault(const Constant(1))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {horarioId, previstaPara},
  ];
}

class DosesExtras extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get remedioId =>
      integer().references(Remedios, #id, onDelete: KeyAction.cascade)();
  RealColumn get quantidade => real()();
  DateTimeColumn get tomadaEm => dateTime()();
  TextColumn get motivo => text().nullable()();
}

class AjustesEstoque extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get remedioId =>
      integer().references(Remedios, #id, onDelete: KeyAction.cascade)();
  RealColumn get diferenca => real()();
  DateTimeColumn get data => dateTime()();
}

class Adiamentos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get horarioId =>
      integer().references(Horarios, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get previstaPara => dateTime()();
  IntColumn get vezes => integer()();
  DateTimeColumn get ate => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {horarioId, previstaPara},
  ];
}

class Preferencias extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get diasAvisoRecompra => integer().withDefault(const Constant(7))();
  BoolColumn get notificarDoses =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get alertaSobreApps =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get ultimoBackup => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Viagem')
class Viagens extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get destino => text().nullable()();
  DateTimeColumn get ida => dateTime()();
  DateTimeColumn get volta => dateTime()();
  TextColumn get anotacoes => text().nullable()();
  DateTimeColumn get conferidaEm => dateTime().nullable()();
  DateTimeColumn get lembrarDepois => dateTime().nullable()();
}

class Malas extends Table {
  IntColumn get viagemId =>
      integer().references(Viagens, #id, onDelete: KeyAction.cascade)();
  IntColumn get remedioId =>
      integer().references(Remedios, #id, onDelete: KeyAction.cascade)();
  BoolColumn get naMala => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {viagemId, remedioId};
}

@DriftDatabase(
  tables: [
    Remedios,
    Compras,
    Horarios,
    Doses,
    DosesExtras,
    AjustesEstoque,
    Preferencias,
    Adiamentos,
    Viagens,
    Malas,
  ],
)
class Banco extends _$Banco {
  Banco([QueryExecutor? e]) : super(e ?? driftDatabase(name: 'remeder'));

  @override
  int get schemaVersion => 10;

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
      from2To3: (m, schema) async {
        // Forma era texto livre; vira o tipo, que fixa a unidade.
        await m.alterTable(
          TableMigration(
            schema.remedios,
            columnTransformer: {
              schema.remedios.tipo: const CustomExpression<String>(
                "CASE WHEN forma LIKE '%psul%' THEN 'capsula' "
                "WHEN forma LIKE '%sach%' THEN 'sache' "
                "WHEN forma LIKE '%gota%' THEN 'gotas' "
                "WHEN forma LIKE '%quid%' OR forma LIKE '%xarope%' "
                "OR forma LIKE '%susp%' OR forma LIKE '%solu%' THEN 'liquido' "
                "ELSE 'comprimido' END",
              ),
            },
            newColumns: [
              schema.remedios.tipo,
              schema.remedios.podePartir,
              schema.remedios.gotasPorMl,
              schema.remedios.seNecessario,
              schema.remedios.doseSeNecessario,
              schema.remedios.intervaloMinHoras,
              schema.remedios.maxPorDia,
            ],
          ),
        );
        await m.alterTable(
          TableMigration(
            schema.compras,
            columnTransformer: {
              schema.compras.porEmbalagem: const CustomExpression<double>(
                'CAST(quantidade AS REAL)',
              ),
            },
            newColumns: [
              schema.compras.embalagem,
              schema.compras.embalagens,
              schema.compras.porEmbalagem,
            ],
          ),
        );
        await m.alterTable(TableMigration(schema.horarios));
        await m.alterTable(TableMigration(schema.doses));
        await m.createTable(schema.dosesExtras);
        await m.createTable(schema.ajustesEstoque);
      },
      from3To4: (m, schema) => m.createTable(schema.preferencias),
      from4To5: (m, schema) => m.createTable(schema.adiamentos),
      from5To6: (m, schema) =>
          m.addColumn(schema.preferencias, schema.preferencias.notificarDoses),
      from6To7: (m, schema) async {
        await m.createTable(schema.viagens);
        await m.createTable(schema.malas);
      },
      from7To8: (m, schema) =>
          m.addColumn(schema.preferencias, schema.preferencias.alertaSobreApps),
      from8To9: (m, schema) async {
        await m.alterTable(
          TableMigration(
            schema.viagens,
            newColumns: [schema.viagens.anotacoes],
          ),
        );
        // Até a v8 havia uma viagem só, de id 1.
        await customStatement(
          'DELETE FROM malas WHERE NOT EXISTS (SELECT 1 FROM viagens WHERE id = 1)',
        );
        await m.alterTable(
          TableMigration(
            schema.malas,
            columnTransformer: {schema.malas.viagemId: const Constant(1)},
            newColumns: [schema.malas.viagemId],
          ),
        );
      },
      from9To10: (m, schema) =>
          m.addColumn(schema.preferencias, schema.preferencias.ultimoBackup),
    ),
    beforeOpen: (d) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
