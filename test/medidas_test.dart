import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remeder/core/banco.dart';
import 'package:remeder/core/titulo_tela.dart';
import 'package:remeder/core/widgets.dart';

import 'widget_test.dart' show abrir, assentar, fechar;

void main() {
  testWidgets('Hoje segue as medidas do mockup (docs/medidas-mockup.md)', (t) async {
    t.view.physicalSize = const Size(360, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final db = await abrir(t, semear: (db) async {
      final r = await db.into(db.remedios).insert(RemediosCompanion.insert(nome: 'Losartana', dosagem: const Value('50 mg')));
      await db.into(db.horarios).insert(HorariosCompanion.insert(remedioId: r, minutoDoDia: 23 * 60 + 58));
      await db.into(db.horarios).insert(HorariosCompanion.insert(remedioId: r, minutoDoDia: 23 * 60 + 59));
    });
    await assentar(t);

    expect(t.getSize(find.byType(AppBar)).height, 64);
    expect(t.getSize(find.byType(NavigationBar)).height, 80);

    final titulo = t.widget<Text>(find.descendant(of: find.byType(TituloTela), matching: find.text('Hoje')));
    expect(titulo.style!.fontSize ?? Theme.of(t.element(find.byType(TituloTela))).textTheme.headlineMedium!.fontSize, 30);

    final cards = find.byType(Card);
    expect(cards, findsNWidgets(2));
    final c1 = t.getRect(cards.at(0));
    final c2 = t.getRect(cards.at(1));
    expect(c1.left, 16, reason: 'margem lateral');
    expect(c1.width, 360 - 32);
    expect(c2.top - c1.bottom, 12, reason: 'espaço entre cards');

    final botao = t.getRect(find.widgetWithText(FilledButton, 'Tomei').first);
    expect(botao.height, 64);
    expect(botao.left, c1.left + 16, reason: 'padding do card');
    expect(botao.width, c1.width - 32);

    final foto = find.byType(FotoRemedio).first;
    expect(t.getSize(foto), const Size(64, 64));
    expect(t.getSize(find.descendant(of: foto, matching: find.byType(Icon))), const Size(28, 28));
    await fechar(t, db);
  });
}
