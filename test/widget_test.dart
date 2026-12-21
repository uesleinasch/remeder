import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/material.dart'
    show
        BackButton,
        OutlinedButton,
        DropdownButtonFormField,
        Scrollable,
        SizedBox,
        TextFormField;
import 'package:remeder/app.dart';
import 'package:remeder/core/banco.dart';
import 'package:remeder/core/widgets.dart';
import 'package:remeder/core/banco_scope.dart';
import 'package:remeder/core/doses.dart';
import 'package:remeder/core/estoque.dart';
import 'package:remeder/core/lembretes.dart';

Future<void> assentar(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await t.pump(const Duration(milliseconds: 400));
  }
}

Future<void> fechar(WidgetTester t, Banco db) async {
  await t.pumpWidget(const SizedBox());
  await t.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await t.pump(const Duration(seconds: 1));
  await t.runAsync(db.close);
}

Future<Banco> abrir(
  WidgetTester t, {
  Future<void> Function(Banco)? semear,
}) async {
  await initializeDateFormatting('pt_BR');
  final db = Banco(NativeDatabase.memory());
  if (semear != null) await t.runAsync(() => semear(db));
  await t.pumpWidget(BancoScope(banco: db, child: const RemederApp()));
  await assentar(t);
  return db;
}

void main() {
  doseTests();
  testWidgets('navega entre as abas', (t) async {
    final db = await abrir(t);
    expect(find.text('Hoje'), findsWidgets);
    await t.tap(find.text('Remédios'));
    await assentar(t);
    expect(find.text('Nenhum remédio ainda'), findsOneWidget);
    await fechar(t, db);
  });

  testWidgets('cadastra remédio, registra compra e mostra estoque e gasto', (
    t,
  ) async {
    final db = await abrir(t);
    await t.tap(find.text('Remédios'));
    await assentar(t);
    await t.tap(find.text('Adicionar remédio'));
    await assentar(t);
    await t.tap(find.text('Salvar'));
    await assentar(t);
    expect(find.text('Digite o nome'), findsOneWidget);
    await t.enterText(_campo('Nome'), 'Losartana');
    await t.scrollUntilVisible(
      find.byTooltip('Mais'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await assentar(t);
    for (var i = 0; i < 4; i++) {
      await t.tap(find.byTooltip('Mais'));
    }
    await t.pump();
    await t.tap(find.text('Salvar'));
    await assentar(t);
    expect(find.text('Horários'), findsOneWidget, reason: 'T5 → T6');
    await t.tap(find.text('Salvar'));
    await assentar(t);
    expect(find.text('Losartana'), findsOneWidget);
    expect(
      find.text('4 comprimidos'),
      findsOneWidget,
      reason: 'estoque inicial',
    );

    await t.tap(find.text('Losartana'));
    await assentar(t);
    await t.tap(find.text('Comprar'));
    await assentar(t);
    await t.tap(find.byTooltip('Mais'));
    await t.enterText(_campo('Comprimidos por caixa'), '15');
    await assentar(t);
    expect(
      find.textContaining('30 comprimidos', findRichText: true),
      findsOneWidget,
      reason: '2 × 15',
    );
    await t.enterText(_campo('Valor pago'), '24,90');
    await t.tap(find.text('Salvar compra'));
    await assentar(t);
    expect(find.text('34 comprimidos'), findsOneWidget);

    await t.tap(find.byType(BackButton));
    await assentar(t);
    await t.tap(find.text('Compras'));
    await assentar(t);
    expect(find.textContaining('24,90'), findsWidgets);
    expect(find.textContaining('Gasto em'), findsOneWidget);
    expect(
      find.text('1 compra'),
      findsOneWidget,
      reason: 'estoque inicial não é compra',
    );
    await fechar(t, db);
  });
}

void doseTests() {
  testWidgets('T5b: apagar pede confirmação com o nome e volta ao início', (
    t,
  ) async {
    final db = await abrir(
      t,
      semear: (db) async {
        await db
            .into(db.remedios)
            .insert(RemediosCompanion.insert(nome: 'Losartana'));
      },
    );
    await t.tap(find.text('Remédios'));
    await assentar(t);
    await t.tap(find.text('Losartana'));
    await assentar(t);
    expect(find.text('Apagar remédio'), findsNothing);
    await t.tap(find.text('Editar remédio'));
    await assentar(t);
    expect(find.text('Ler código da caixa'), findsNothing);
    await t.scrollUntilVisible(
      find.text('Apagar remédio'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.tap(find.text('Apagar remédio'));
    await assentar(t);
    expect(find.text('Apagar Losartana?'), findsOneWidget);
    await t.tap(find.text('Apagar'));
    await assentar(t);
    expect(find.text('Nenhum remédio ainda'), findsOneWidget);
    expect(await t.runAsync(() => db.select(db.remedios).get()), isEmpty);
    await fechar(t, db);
  });

  testWidgets('T6: adiciona horário com dias e unidades', (t) async {
    final db = await abrir(
      t,
      semear: (db) async {
        await db
            .into(db.remedios)
            .insert(RemediosCompanion.insert(nome: 'Losartana'));
      },
    );
    await t.tap(find.text('Remédios'));
    await assentar(t);
    await t.tap(find.text('Losartana'));
    await assentar(t);
    await t.ensureVisible(find.text('Adicionar horários'));
    await t.pumpAndSettle();
    await t.tap(find.text('Adicionar horários'));
    await assentar(t);
    await t.tap(find.text('Adicionar horário'));
    await assentar(t);
    await t.tap(find.text('OK'));
    await assentar(t);
    expect(find.text('08:00'), findsOneWidget);
    await t.tap(find.byTooltip('Mais'));
    await t.scrollUntilVisible(
      find.text('Ao salvar, a data de recompra é recalculada.'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pump();
    await t.tap(find.text('sáb'));
    await t.tap(find.text('dom'));
    await t.pump();
    await t.tap(find.text('Salvar'));
    await assentar(t);
    expect(find.text('08:00 · seg, ter, qua, qui, sex'), findsOneWidget);
    expect(find.text('2 comp.'), findsOneWidget);
    await fechar(t, db);
  });

  testWidgets(
    'horário aparece em Hoje; Tomei desconta estoque e Desfazer devolve',
    (t) async {
      relogio = () => DateTime(2026, 12, 17, 12, 5);
      addTearDown(() => relogio = DateTime.now);
      final db = await abrir(
        t,
        semear: (db) async {
          final r = await db
              .into(db.remedios)
              .insert(RemediosCompanion.insert(nome: 'Losartana'));
          await db
              .into(db.compras)
              .insert(
                ComprasCompanion.insert(
                  remedioId: r,
                  quantidade: 30,
                  porEmbalagem: const Value(30),
                  data: DateTime(2026),
                ),
              );
          await db
              .into(db.horarios)
              .insert(
                HorariosCompanion.insert(remedioId: r, minutoDoDia: 20 * 60),
              );
        },
      );
      Future<double> estoque() => t
          .runAsync(
            () async =>
                (await db.watchRemediosComEstoque().first).single.estoque,
          )
          .then((v) => v!);
      expect(find.text('Losartana'), findsOneWidget);
      expect(find.text('Pendente'), findsOneWidget);
      expect(find.text('Depois'), findsOneWidget);
      expect(await estoque(), 30);
      await t.tap(find.text('Tomei'));
      await assentar(t);
      expect(find.text('Tomada'), findsOneWidget);
      expect(find.text('Losartana tomada'), findsOneWidget);
      expect(find.text('Tomei'), findsNothing);
      expect(await estoque(), 29);
      await t.tap(find.text('Desfazer'));
      await assentar(t);
      expect(find.text('Pendente'), findsOneWidget);
      expect(await estoque(), 30);
      await fechar(t, db);
    },
  );

  testWidgets('toque na notificação abre o T2 da dose certa', (t) async {
    relogio = () => DateTime(2026, 12, 17, 12, 5);
    addTearDown(() => relogio = DateTime.now);
    late int h20;
    final db = await abrir(
      t,
      semear: (db) async {
        final r = await db
            .into(db.remedios)
            .insert(RemediosCompanion.insert(nome: 'Losartana'));
        await db
            .into(db.horarios)
            .insert(HorariosCompanion.insert(remedioId: r, minutoDoDia: 480));
        h20 = await db
            .into(db.horarios)
            .insert(
              HorariosCompanion.insert(remedioId: r, minutoDoDia: 20 * 60),
            );
      },
    );
    final l = Lembrete(
      horarioId: h20,
      previstaPara: DateTime(2026, 12, 17, 20),
      quando: DateTime(2026, 12, 17, 20),
      titulo: '',
      corpo: '',
    );
    final (h, quando) = Lembrete.daDose(l.payload)!;
    abrirDose(h, quando);
    await assentar(t);
    expect(find.text('Dose'), findsOneWidget);
    expect(find.text('Hoje, 20:00'), findsOneWidget);
    expect(find.text('Hoje, 08:00'), findsNothing);
    await fechar(t, db);
  });

  testWidgets('T2: Adiar 15 min avisa, desfaz e para na 3ª vez', (t) async {
    relogio = () => DateTime(2026, 12, 17, 12, 5);
    addTearDown(() => relogio = DateTime.now);
    final db = await abrir(
      t,
      semear: (db) async {
        final r = await db
            .into(db.remedios)
            .insert(RemediosCompanion.insert(nome: 'Losartana'));
        await db
            .into(db.horarios)
            .insert(
              HorariosCompanion.insert(remedioId: r, minutoDoDia: 20 * 60),
            );
      },
    );
    Future<int> vezes() => t
        .runAsync(() => db.select(db.adiamentos).get())
        .then((v) => v!.isEmpty ? 0 : v.single.vezes);
    await t.tap(find.text('Losartana'));
    await assentar(t);
    final adiar = find.widgetWithText(OutlinedButton, 'Adiar 15 min');
    await t.tap(adiar);
    await assentar(t);
    expect(find.text('Lembrete às 12:20'), findsOneWidget);
    expect(await vezes(), 1);
    await t.tap(find.text('Desfazer'));
    await assentar(t);
    expect(await vezes(), 0);
    for (var i = 0; i < 3; i++) {
      await t.tap(adiar);
      await assentar(t);
    }
    expect(await vezes(), 3);
    expect(t.widget<OutlinedButton>(adiar).onPressed, isNull);
    await fechar(t, db);
  });

  testWidgets('T2: Pular e Desfazer registro avisam com Desfazer', (t) async {
    relogio = () => DateTime(2026, 12, 17, 12, 5);
    addTearDown(() => relogio = DateTime.now);
    final db = await abrir(
      t,
      semear: (db) async {
        final r = await db
            .into(db.remedios)
            .insert(RemediosCompanion.insert(nome: 'Losartana'));
        await db
            .into(db.horarios)
            .insert(
              HorariosCompanion.insert(remedioId: r, minutoDoDia: 20 * 60),
            );
      },
    );
    Future<List<Dose>> doses() =>
        t.runAsync(() => db.select(db.doses).get()).then((v) => v!);
    await t.tap(find.text('Losartana'));
    await assentar(t);
    await t.tap(find.text('Pular dose'));
    await assentar(t);
    expect(find.text('Losartana pulada'), findsOneWidget);
    expect((await doses()).single.pulada, isTrue);
    await t.tap(find.text('Desfazer'));
    await assentar(t);
    expect(await doses(), isEmpty);

    await t.tap(find.text('Tomei'));
    await assentar(t);
    final tomada = (await doses()).single;
    await t.tap(find.text('Desfazer registro'));
    await assentar(t);
    expect(find.text('Registro desfeito'), findsOneWidget);
    expect(await doses(), isEmpty);
    await t.tap(find.text('Desfazer'));
    await assentar(t);
    final volta = (await doses()).single;
    expect(volta.tomadaEm, tomada.tomadaEm);
    expect(volta.id, tomada.id);
    await fechar(t, db);
  });

  test(
    'tomar desconta estoque, pular não, e dose duplicada é ignorada',
    () async {
      final db = Banco(NativeDatabase.memory());
      addTearDown(db.close);
      final r = await db
          .into(db.remedios)
          .insert(RemediosCompanion.insert(nome: 'Metformina'));
      await db
          .into(db.compras)
          .insert(
            ComprasCompanion.insert(
              remedioId: r,
              quantidade: 10,
              data: DateTime(2026),
            ),
          );
      final h = await db
          .into(db.horarios)
          .insert(
            HorariosCompanion.insert(
              remedioId: r,
              minutoDoDia: 480,
              unidadesPorDose: const Value(2),
            ),
          );
      final d1 = DateTime(2026, 5, 1, 8);
      final d2 = DateTime(2026, 5, 2, 8);

      await db.registrarDose(h, d1, pulada: true);
      await db.registrarDose(h, d1);
      expect((await db.select(db.doses).get()).single.pulada, isTrue);
      expect((await db.watchRemediosComEstoque().first).single.estoque, 10);

      await db.registrarDose(h, d2);
      expect((await db.watchRemediosComEstoque().first).single.estoque, 8);

      final hist = await db.watchHistorico(r).first;
      expect(hist.map((e) => e.$1.previstaPara), [d2, d1]);

      await db.desfazerDose(hist.first.$1.id);
      expect((await db.watchRemediosComEstoque().first).single.estoque, 10);
    },
  );

  testWidgets('Hoje se atualiza sozinha: Pendente vira Atrasada', (t) async {
    var agora = DateTime(2026, 12, 17, 8, 30);
    relogio = () => agora;
    addTearDown(() => relogio = DateTime.now);
    final db = await abrir(
      t,
      semear: (db) async {
        final r = await db
            .into(db.remedios)
            .insert(RemediosCompanion.insert(nome: 'Losartana'));
        await db
            .into(db.horarios)
            .insert(
              HorariosCompanion.insert(
                remedioId: r,
                minutoDoDia: 480,
                validoDesde: Value(DateTime(2026, 12, 1)),
              ),
            );
      },
    );
    expect(find.text('Pendente'), findsOneWidget);
    agora = DateTime(2026, 12, 17, 9, 31);
    await t.pump(const Duration(seconds: 31));
    await assentar(t);
    expect(find.text('Atrasada'), findsOneWidget);
    await fechar(t, db);
  });

  testWidgets('apagar e recriar o mesmo horário não libera a dose de novo', (
    t,
  ) async {
    relogio = () => DateTime(2026, 12, 17, 9);
    addTearDown(() => relogio = DateTime.now);
    final db = await abrir(
      t,
      semear: (db) async {
        final r = await db
            .into(db.remedios)
            .insert(RemediosCompanion.insert(nome: 'Losartana'));
        final h = await db
            .into(db.horarios)
            .insert(HorariosCompanion.insert(remedioId: r, minutoDoDia: 480));
        await db.registrarDose(h, DateTime(2026, 12, 17, 8));
      },
    );
    expect(find.text('Tomada'), findsOneWidget);
    await t.tap(find.text('Remédios'));
    await assentar(t);
    await t.tap(find.text('Losartana'));
    await assentar(t);
    await t.ensureVisible(find.text('Mudar horários'));
    await t.pumpAndSettle();
    await t.tap(find.text('Mudar horários'));
    await assentar(t);
    await t.tap(find.byTooltip('Apagar horário'));
    await assentar(t);
    await t.tap(find.text('Apagar'));
    await assentar(t);
    await t.tap(find.text('Adicionar horário'));
    await assentar(t);
    await t.tap(find.text('OK'));
    await assentar(t);
    await t.tap(find.text('Salvar'));
    await t.tap(find.text('Salvar'), warnIfMissed: false);
    await assentar(t);
    final hs = await t.runAsync(() => db.select(db.horarios).get());
    expect(hs!.where((h) => h.ativo), hasLength(1));
    await t.tap(find.byType(BackButton));
    await assentar(t);
    await t.tap(find.text('Hoje'));
    await assentar(t);
    expect(find.text('Tomada'), findsOneWidget);
    expect(find.text('Tomei'), findsNothing);
    await fechar(t, db);
  });

  testWidgets('T7b: editar e apagar compra mudam o estoque', (t) async {
    final db = await abrir(
      t,
      semear: (db) async {
        final r = await db
            .into(db.remedios)
            .insert(RemediosCompanion.insert(nome: 'Losartana'));
        await db
            .into(db.compras)
            .insert(
              ComprasCompanion.insert(
                remedioId: r,
                quantidade: 30,
                porEmbalagem: const Value(30),
                valorCentavos: const Value(2490),
                data: DateTime(2026, 12, 2),
              ),
            );
      },
    );
    Future<double> estoque() => t
        .runAsync(
          () async => (await db.watchRemediosComEstoque().first).single.estoque,
        )
        .then((v) => v!);
    await t.tap(find.text('Compras'));
    await assentar(t);
    await t.tap(find.text('30 comprimidos'));
    await assentar(t);
    expect(find.text('Editar compra'), findsOneWidget);
    expect(find.text('24,90'), findsOneWidget);
    await t.enterText(find.byType(TextFormField).at(0), '20');
    await t.tap(find.text('Salvar compra'));
    await assentar(t);
    expect(await estoque(), 20);
    expect(
      (await t.runAsync(() => db.select(db.compras).get()))!
          .single
          .valorCentavos,
      2490,
    );

    await t.tap(find.text('20 comprimidos'));
    await assentar(t);
    await t.scrollUntilVisible(
      find.text('Apagar compra'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.tap(find.text('Apagar compra'));
    await assentar(t);
    expect(find.text('Apagar a compra de 02/12?'), findsOneWidget);
    await t.tap(find.text('Apagar'));
    await assentar(t);
    expect(await t.runAsync(() => db.select(db.compras).get()), isEmpty);
    expect(find.text('Nenhuma compra registrada'), findsOneWidget);
    await fechar(t, db);
  });

  testWidgets('T7b: remédio de nome longo cabe no campo e na lista', (t) async {
    const nome = 'Losartana Potássica 50 mg Comprimido Revestido Genérico';
    final db = await abrir(
      t,
      semear: (db) async {
        final r = await db
            .into(db.remedios)
            .insert(RemediosCompanion.insert(nome: nome));
        await db
            .into(db.compras)
            .insert(
              ComprasCompanion.insert(
                remedioId: r,
                quantidade: 30,
                porEmbalagem: const Value(30),
                data: DateTime(2026, 12, 2),
              ),
            );
      },
    );
    await t.tap(find.text('Compras'));
    await assentar(t);
    await t.tap(find.text('30 comprimidos'));
    await assentar(t);
    expect(t.takeException(), isNull);
    final campo = t.getRect(find.byType(DropdownButtonFormField<int>));
    final texto = t.getRect(find.text(nome).first);
    expect(texto.right, lessThanOrEqualTo(campo.right));
    await t.tap(find.text(nome).first);
    await assentar(t);
    expect(t.takeException(), isNull);
    await fechar(t, db);
  });
}

Finder _campo(String rotulo) => find.descendant(
  of: find.widgetWithText(CampoRotulado, rotulo),
  matching: find.byType(TextFormField),
);
