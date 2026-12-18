import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remeder/core/banco.dart';
import 'package:remeder/core/doses.dart';

DoseDoDia _dose(DateTime previsto, {DateTime? tomadaEm, bool pulada = false}) =>
    DoseDoDia(
      const Horario(
        id: 1,
        remedioId: 1,
        minutoDoDia: 480,
        unidadesPorDose: 1,
        diasSemanaMascara: 127,
        ativo: true,
      ),
      const Remedio(id: 1, nome: 'Losartana'),
      previsto,
      tomadaEm == null && !pulada
          ? null
          : Dose(
              id: 1,
              horarioId: 1,
              previstaPara: previsto,
              tomadaEm: tomadaEm,
              pulada: pulada,
            ),
    );

void main() {
  final oito = DateTime(2026, 12, 17, 8);

  test(
    'janela: Depois antes do horário, Agora até 60 min, depois Atrasada',
    () {
      final d = _dose(oito);
      expect(
        d.secao(oito.subtract(const Duration(minutes: 1))),
        SecaoDose.depois,
      );
      expect(
        d.estado(oito.subtract(const Duration(minutes: 1))),
        EstadoDose.pendente,
      );
      expect(d.secao(oito), SecaoDose.agora);
      expect(d.secao(oito.add(janelaAgora)), SecaoDose.agora);
      expect(d.estado(oito.add(janelaAgora)), EstadoDose.pendente);
      final depois = oito.add(janelaAgora + const Duration(minutes: 1));
      expect(d.secao(depois), SecaoDose.atrasadas);
      expect(d.estado(depois), EstadoDose.atrasada);
    },
  );

  test('dose registrada fica na seção em que foi tomada', () {
    final tarde = DateTime(2026, 12, 17, 15);
    final tomada = _dose(oito, tomadaEm: oito);
    expect(tomada.estado(tarde), EstadoDose.tomada);
    expect(tomada.secao(tarde), SecaoDose.agora);
    expect(_dose(oito, pulada: true).secao(tarde), SecaoDose.agora);
    final atrasada = _dose(oito, tomadaEm: DateTime(2026, 12, 17, 12, 5));
    expect(atrasada.estado(tarde), EstadoDose.tomada);
    expect(atrasada.secao(tarde), SecaoDose.atrasadas);
  });

  group('salvarHorario', () {
    late Banco db;
    late int remedio;
    late Horario antigo;
    final hoje = DateTime(2026, 12, 17, 12);
    setUp(() async {
      relogio = () => hoje;
      db = Banco(NativeDatabase.memory());
      remedio = await db
          .into(db.remedios)
          .insert(RemediosCompanion.insert(nome: 'Losartana'));
      antigo = await db
          .into(db.horarios)
          .insertReturning(
            HorariosCompanion.insert(remedioId: remedio, minutoDoDia: 480),
          );
    });
    tearDown(() async {
      relogio = DateTime.now;
      await db.close();
    });

    HorariosCompanion novo(int minuto, [int unidades = 1]) => HorariosCompanion(
      remedioId: Value(remedio),
      minutoDoDia: Value(minuto),
      unidadesPorDose: Value(unidades),
      diasSemanaMascara: const Value(127),
    );

    test('sem dose registrada, altera no lugar', () async {
      await db.salvarHorario(antigo, novo(510));
      final hs = await db.select(db.horarios).get();
      expect(hs.single.id, antigo.id);
      expect(hs.single.minutoDoDia, 510);
    });

    test(
      'com dose de hoje, não libera dose dupla e guarda o histórico',
      () async {
        final ontem = DateTime(2026, 12, 16, 8);
        await db.registrarDose(antigo.id, ontem);
        await db.registrarDose(antigo.id, oito);

        await db.salvarHorario(antigo, novo(510, 2));

        final hs = await db.select(db.horarios).get();
        expect(hs.firstWhere((h) => h.id == antigo.id).ativo, isFalse);
        final atual = hs.firstWhere((h) => h.ativo);
        expect(atual.minutoDoDia, 510);

        final doHoje = (await db.watchDosesDoDia(hoje).first).single;
        expect(doHoje.horario.id, atual.id);
        expect(doHoje.estado(hoje), EstadoDose.tomada);

        final doses = await db.select(db.doses).get();
        expect(
          doses.firstWhere((d) => d.previstaPara == ontem).horarioId,
          antigo.id,
        );
      },
    );
  });
}
