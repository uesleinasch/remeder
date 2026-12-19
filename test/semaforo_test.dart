import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart' show Icons;
import 'package:flutter_test/flutter_test.dart';
import 'package:remeder/core/banco.dart';
import 'package:remeder/core/doses.dart';
import 'package:remeder/core/formato.dart';
import 'package:remeder/core/lembretes.dart';
import 'package:remeder/core/semaforo.dart';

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

  Future<int> horario(int r, int minuto) => db
      .into(db.horarios)
      .insert(
        HorariosCompanion.insert(
          remedioId: r,
          minutoDoDia: minuto,
          validoDesde: Value(DateTime(2026, 12, 1)),
        ),
      );

  test('hora da dose por 60 min, depois atrasada até o fim do dia', () async {
    final los = await db
        .into(db.remedios)
        .insert(RemediosCompanion.insert(nome: 'Losartana'));
    final met = await db
        .into(db.remedios)
        .insert(RemediosCompanion.insert(nome: 'Metformina'));
    final h8 = await horario(los, 8 * 60);
    final h12 = await horario(met, 12 * 60);
    await db.registrarDose(h8, DateTime(2026, 12, 17, 8));

    final l = await db.semaforo();
    String resumo(Sinal s) =>
        '${s.desde.day} ${horaDe(s.desde)} ${s.estado.name} ${s.horarioId}';
    expect(l.take(6).map(resumo), [
      '17 12:05 horaDaDose $h12',
      '17 13:00 atrasada $h12',
      '18 00:00 emDia null',
      '18 08:00 horaDaDose $h8',
      '18 09:00 atrasada $h8',
      '19 00:00 emDia null',
    ], reason: 'às 12:00 a Losartana atrasada vence a Metformina');
    expect(
      l[1].payload,
      Lembrete.payloadDaDose(h12, DateTime(2026, 12, 17, 12)),
    );
    expect(
      l.where((s) => s.estado == Semaforo.atrasada).map((s) => s.horarioId),
      everyElement(isNotNull),
    );
    expect(l.last.estado, Semaforo.emDia, reason: 'meia-noite do último dia');

    await db.registrarDose(h12, DateTime(2026, 12, 17, 12));
    expect((await db.semaforo()).first.estado, Semaforo.emDia);
  });

  test('json para o serviço: rótulo, ícone, cores e payload', () {
    final s = Sinal(
      DateTime(2026, 12, 17, 13),
      Semaforo.atrasada,
      3,
      DateTime(2026, 12, 17, 12),
    );
    expect(s.toJson(), {
      'desde': DateTime(2026, 12, 17, 13).millisecondsSinceEpoch,
      'rotulo': 'Dose atrasada',
      'icone': Icons.sentiment_dissatisfied_outlined.codePoint,
      'fundo': 0xFFB3261E,
      'frente': 0xFFFFFFFF,
      'payload': '3|2026-12-17T12:00:00.000',
    });
    expect(Sinal(DateTime(2026), Semaforo.emDia).toJson()['payload'], isNull);
  });
}
