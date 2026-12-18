import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remeder/core/banco.dart';
import 'package:remeder/core/doses.dart';
import 'package:remeder/core/lembretes.dart';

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
    await horario(los, 10 * 60, dias: 1 << 5, desde: DateTime(2026, 12, 18));
    await db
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
    expect(
      l.where((x) => x.horarioId == h8).length,
      13,
      reason: '14 dias menos hoje',
    );
    expect(l.where((x) => x.horarioId == h20).length, 13);
    expect(l.where((x) => x.quando.hour == 10).map((x) => x.quando), [
      DateTime(2026, 12, 19, 10),
      DateTime(2026, 12, 26, 10),
    ], reason: 'só aos sábados');
    expect(l.where((x) => x.quando.hour == 9), isEmpty, reason: 'inativo');
    expect(l.last.quando.isBefore(DateTime(2026, 12, 31)), isTrue);
    for (var i = 1; i < l.length; i++) {
      expect(l[i].quando.isBefore(l[i - 1].quando), isFalse);
    }
    expect(l.first.titulo, 'Hora do remédio: Losartana');
    expect(l.first.corpo, '50 mg · 1 comprimido · 08:00');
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
}
