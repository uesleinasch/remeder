import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remeder/core/banco.dart';
import 'package:remeder/core/doses.dart';
import 'package:remeder/core/estoque.dart';
import 'package:remeder/core/lembretes.dart';
import 'package:remeder/core/viagem.dart';

void main() {
  late Banco db;
  // Quinta-feira, 17/12/2026, 12:05.
  final agora = DateTime(2026, 12, 17, 12, 5);
  setUp(() {
    db = Banco(NativeDatabase.memory());
    relogio = () => agora;
  });
  tearDown(() {
    relogio = DateTime.now;
    return db.close();
  });

  Future<int> horario(int r, int minuto, {int dias = 127, DateTime? desde}) =>
      db
          .into(db.horarios)
          .insert(
            HorariosCompanion.insert(
              remedioId: r,
              minutoDoDia: minuto,
              diasSemanaMascara: Value(dias),
              validoDesde: Value(desde ?? DateTime(2026, 12, 1)),
            ),
          );

  test('próximos 14 dias, só o futuro, sem dose já registrada', () async {
    final los = await db
        .into(db.remedios)
        .insert(
          RemediosCompanion.insert(
            nome: 'Losartana',
            dosagem: const Value('50 mg'),
            podePartir: const Value(true),
          ),
        );
    final h8 = await horario(los, 8 * 60);
    final h20 = await horario(los, 20 * 60);
    // Só sábado (bit 5) e começa amanhã.
    final h10 = await horario(
      los,
      10 * 60,
      dias: 1 << 5,
      desde: DateTime(2026, 12, 18),
    );
    final h9 = await db
        .into(db.horarios)
        .insert(
          HorariosCompanion.insert(
            remedioId: los,
            minutoDoDia: 9 * 60,
            ativo: const Value(false),
          ),
        );
    await db.registrarDose(h20, DateTime(2026, 12, 17, 20));

    final l = await db.lembretes();

    expect(l.first.horarioId, h8);
    expect(
      l.first.quando,
      DateTime(2026, 12, 18, 8),
      reason: '08:00 de hoje já passou',
    );
    expect(
      l.where((x) => x.quando == DateTime(2026, 12, 17, 20)),
      isEmpty,
      reason: 'dose das 20:00 de hoje já registrada',
    );
    Set<DateTime> doses(int h) => {
      for (final x in l.where((x) => x.horarioId == h)) x.previstaPara!,
    };
    expect(doses(h8).length, 13, reason: '14 dias menos hoje');
    expect(doses(h20).length, 13);
    expect(doses(h10), {
      DateTime(2026, 12, 19, 10),
      DateTime(2026, 12, 26, 10),
    }, reason: 'só aos sábados');
    expect(doses(h9), isEmpty, reason: 'inativo');
    final amanha = l
        .where((x) => x.previstaPara == DateTime(2026, 12, 18, 8))
        .toList();
    expect(amanha.map((x) => x.quando), [
      for (var m = 0; m <= 120; m += 30)
        DateTime(2026, 12, 18, 8).add(Duration(minutes: m)),
    ], reason: 'repete a cada 30 min, 4 vezes');
    expect(amanha.map((x) => x.somePor), [
      for (var i = 0; i < 4; i++) const Duration(minutes: 30),
      null,
    ], reason: 'cada aviso some quando vem o seguinte');
    expect(l.where((x) => !x.ehDose), isEmpty, reason: 'sem compra');
    expect(l.last.quando.isBefore(DateTime(2026, 12, 31)), isTrue);
    for (var i = 1; i < l.length; i++) {
      expect(l[i].quando.isBefore(l[i - 1].quando), isFalse);
    }
    expect(l.first.titulo, 'Hora do remédio: Losartana');
    expect(l.first.corpo, '50 mg · 1 comprimido · 08:00');
  });

  test(
    'relógio pula (reboot, hora mudada): a agenda recomeça no novo agora',
    () async {
      final r = await db
          .into(db.remedios)
          .insert(RemediosCompanion.insert(nome: 'Losartana'));
      await horario(r, 8 * 60);

      final antes = await db.lembretes();
      expect(antes.last.previstaPara, DateTime(2026, 12, 30, 8));

      relogio = () => DateTime(2027, 1, 9, 23, 30);
      var l = await db.lembretes();
      expect(l.first.quando, DateTime(2027, 1, 10, 8));
      expect(l.last.previstaPara, DateTime(2027, 1, 22, 8));

      relogio = () => DateTime(2026, 12, 17, 7, 50);
      l = await db.lembretes();
      expect(l.first.quando, DateTime(2026, 12, 17, 8), reason: 'hora voltou');
      expect(l.length, antes.length + 5);
    },
  );

  test(
    'notificações de dose desligadas: só fica o aviso de recompra',
    () async {
      final r = await db
          .into(db.remedios)
          .insert(RemediosCompanion.insert(nome: 'Losartana'));
      await horario(r, 8 * 60);
      expect((await db.lembretes()).where((l) => l.ehDose), isNotEmpty);
      await db.mudarNotificarDoses(false);
      expect((await db.lembretes()).where((l) => l.ehDose), isEmpty);
      expect(await db.watchDiasAviso().first, 7, reason: 'não mexe nos dias');
      await db.mudarNotificarDoses(true);
      expect((await db.lembretes()).where((l) => l.ehDose), isNotEmpty);
    },
  );

  test('viagem: véspera 20h e ida 8h a cada 30 min até Peguei tudo', () async {
    final id = await db.salvarViagem(
      destino: 'Florianópolis',
      ida: DateTime(2026, 12, 20),
      volta: DateTime(2026, 12, 27),
    );
    List<Lembrete> daViagem(List<Lembrete> l) =>
        l.where((x) => x.ehViagem).toList();

    var l = daViagem(await db.lembretes());
    expect(l.map((x) => x.quando), [
      for (final h in [20, 8])
        for (var k = 0; k <= 4; k++)
          DateTime(2026, 12, h == 20 ? 19 : 20, h, 30 * k),
    ]);
    expect(l.first.titulo, 'Pegou os remédios?');
    expect(l.first.corpo, 'Viagem para Florianópolis amanhã');
    expect(l[5].corpo, 'Viagem para Florianópolis hoje');
    expect(l.first.somePor, repetirACada);
    expect(l[4].somePor, isNull, reason: 'o último fica');
    expect(Lembrete.daViagem(l.first.payload), id);

    relogio = () => DateTime(2026, 12, 19, 20, 35);
    await db.lembrarDaViagemDepois(id);
    l = daViagem(await db.lembretes());
    expect(l.take(5).map((x) => x.quando), [
      for (var k = 0; k <= 4; k++) DateTime(2026, 12, 19, 21, 5 + 30 * k),
    ], reason: 'o adiamento recomeça a série da véspera');
    expect(l.length, 10);

    await db.conferirViagem(id);
    expect(daViagem(await db.lembretes()), isEmpty, reason: 'Peguei tudo');
  });

  test('adiar 15 min até 3 vezes; dose tomada some da agenda', () async {
    final r = await db
        .into(db.remedios)
        .insert(RemediosCompanion.insert(nome: 'Losartana'));
    final h8 = await horario(r, 8 * 60);
    final dose = DateTime(2026, 12, 17, 8);

    Future<Lembrete?> deHoje() async =>
        (await db.lembretes()).where((l) => l.previstaPara == dose).firstOrNull;

    expect(await deHoje(), isNull, reason: '08:00 já passou');
    expect(await db.adiar(h8, dose), DateTime(2026, 12, 17, 12, 20));
    var l = await deHoje();
    expect(l!.quando, DateTime(2026, 12, 17, 12, 20));
    expect(l.corpo, endsWith('· 08:00'), reason: 'mostra o horário da dose');
    expect(l.podeAdiar, isTrue);
    expect(Lembrete.daDose(l.payload), (h8, dose));

    await db.adiar(h8, dose);
    await db.adiar(h8, dose);
    expect((await deHoje())!.podeAdiar, isFalse, reason: '3 adiamentos');
    expect(await db.adiar(h8, dose), isNull);

    final antes = await db.adiamentoDe(h8, dose);
    await db.voltarAdiamento(h8, dose, null);
    expect(await deHoje(), isNull);
    await db.voltarAdiamento(h8, dose, antes);
    expect((await db.adiamentoDe(h8, dose))!.vezes, 3);

    await db.registrarDose(h8, dose);
    expect(await deHoje(), isNull, reason: 'tomada');
  });

  test('recompra: um aviso às 9h do dia em que entra nos N dias', () async {
    final r = await db
        .into(db.remedios)
        .insert(RemediosCompanion.insert(nome: 'Metformina'));
    await horario(r, 8 * 60);
    await db
        .into(db.compras)
        .insert(
          ComprasCompanion.insert(
            remedioId: r,
            quantidade: 10,
            data: DateTime(2026, 12, 1),
          ),
        );
    List<Lembrete> recompra(List<Lembrete> l) =>
        l.where((x) => !x.ehDose).toList();

    var l = recompra(await db.lembretes());
    expect(l.single.quando, DateTime(2026, 12, 20, 9), reason: '10 − 7 dias');
    expect(l.single.titulo, 'Hora de comprar: Metformina');
    expect(l.single.corpo, 'Acaba em 7 dias');
    expect(Lembrete.doRemedio(l.single.payload), r);
    expect(Lembrete.daDose(l.single.payload), isNull);

    await db.mudarDiasAviso(10);
    l = recompra(await db.lembretes());
    expect(l, isEmpty, reason: 'já está no aviso: o card do T1 mostra');
  });
}
