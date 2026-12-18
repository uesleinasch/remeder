import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remeder/core/banco.dart';
import 'package:remeder/core/doses.dart';
import 'package:remeder/core/estoque.dart';

DoseDoDia _dose(DateTime previsto, {DateTime? tomadaEm, bool pulada = false}) =>
    DoseDoDia(
      Horario(
        id: 1,
        remedioId: 1,
        minutoDoDia: 480,
        unidadesPorDose: 1,
        diasSemanaMascara: 127,
        ativo: true,
        validoDesde: DateTime(2026),
      ),
      const Remedio(
        id: 1,
        nome: 'Losartana',
        tipo: 'comprimido',
        podePartir: false,
        gotasPorMl: 20,
        seNecessario: false,
        doseSeNecessario: 1,
      ),
      previsto,
      tomadaEm == null && !pulada
          ? null
          : Dose(
              id: 1,
              horarioId: 1,
              previstaPara: previsto,
              tomadaEm: tomadaEm,
              pulada: pulada,
              unidades: 1,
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

    HorariosCompanion novo(int minuto, [double unidades = 1]) =>
        HorariosCompanion(
          remedioId: Value(remedio),
          minutoDoDia: Value(minuto),
          unidadesPorDose: Value(unidades),
          diasSemanaMascara: const Value(127),
        );

    test('mudar a dose não muda o estoque do que já foi tomado', () async {
      await db
          .into(db.compras)
          .insert(
            ComprasCompanion.insert(
              remedioId: remedio,
              quantidade: 30,
              data: DateTime(2026, 12, 1),
            ),
          );
      await db.registrarDose(antigo.id, DateTime(2026, 12, 17, 8));
      Future<double> estoque() async =>
          (await db.watchRemediosComEstoque().first).single.estoque;
      expect(await estoque(), 29);
      final antes = await db.previsao(remedio);
      await db.salvarHorario(antigo, novo(480, 2));
      expect(await estoque(), 29, reason: 'a dose de hoje gravou 1');
      final depois = await db.previsao(remedio);
      expect(depois.consumoPorDia, antes.consumoPorDia * 2);
      expect(depois.diasRestantes, 14, reason: 'previsão recalcula');
    });

    test('sem dose registrada, altera no lugar', () async {
      await db.salvarHorario(antigo, novo(510));
      final hs = await db.select(db.horarios).get();
      expect(hs.single.id, antigo.id);
      expect(hs.single.minutoDoDia, 510);
    });

    test('mudar hora e unidades: dose de hoje continua tomada e o estoque não muda', () async {
      await db
          .into(db.compras)
          .insert(
            ComprasCompanion.insert(
              remedioId: remedio,
              quantidade: 30,
              data: DateTime(2026),
            ),
          );
      final ontem = DateTime(2026, 12, 16, 8);
      await db.registrarDose(antigo.id, ontem);
      await db.registrarDose(antigo.id, oito);

      await db.salvarHorario(antigo, novo(510, 2));

      final h = (await db.select(db.horarios).get()).single;
      expect(h.minutoDoDia, 510);
      final doHoje = (await db.watchDosesDoDia(hoje).first).single;
      expect(doHoje.estado(hoje), EstadoDose.tomada);
      final doses = await db.select(db.doses).get();
      expect(doses.map((d) => d.unidades), [1, 1]);
      expect(
        doses.firstWhere((d) => d.previstaPara == ontem).previstaPara,
        ontem,
      );
      expect((await db.watchRemediosComEstoque().first).single.estoque, 28);
    });
  });

  group('v2', () {
    late Banco db;
    late int remedio;
    setUp(() async {
      relogio = () => DateTime(2026, 12, 17, 15);
      db = Banco(NativeDatabase.memory());
      remedio = await db
          .into(db.remedios)
          .insert(RemediosCompanion.insert(nome: 'Losartana'));
    });
    tearDown(() async {
      relogio = DateTime.now;
      await db.close();
    });

    test('horário criado depois da hora não aparece hoje', () async {
      await db
          .into(db.horarios)
          .insert(
            HorariosCompanion.insert(remedioId: remedio, minutoDoDia: 480),
          );
      await db
          .into(db.horarios)
          .insert(
            HorariosCompanion.insert(remedioId: remedio, minutoDoDia: 1200),
          );
      final lista = await db.watchDosesDoDia(relogio()).first;
      expect(lista.map((d) => d.horario.minutoDoDia), [1200]);
      final amanha = await db.watchDosesDoDia(DateTime(2026, 12, 18)).first;
      expect(amanha.map((d) => d.horario.minutoDoDia), [480, 1200]);
    });

    test('dose casa pelo dia, não pelo instante (fuso)', () async {
      final h = await db
          .into(db.horarios)
          .insert(
            HorariosCompanion.insert(
              remedioId: remedio,
              minutoDoDia: 480,
              validoDesde: Value(DateTime(2026, 12, 1)),
            ),
          );
      await db
          .into(db.doses)
          .insert(
            DosesCompanion.insert(
              horarioId: h,
              previstaPara: DateTime(2026, 12, 17, 7),
              tomadaEm: Value(DateTime(2026, 12, 17, 7, 5)),
            ),
          );
      final d = (await db.watchDosesDoDia(relogio()).first).single;
      expect(d.estado(relogio()), EstadoDose.tomada);
      await db.registrarDose(h, DateTime(2026, 12, 17, 8));
      expect(await db.select(db.doses).get(), hasLength(1));
    });

    test('esquecidas: um registro por dia passado sem dose, respeitando dias e início', () async {
      final h = await db
          .into(db.horarios)
          .insert(
            HorariosCompanion.insert(
              remedioId: remedio,
              minutoDoDia: 480,
              diasSemanaMascara: const Value(0x1F),
              unidadesPorDose: const Value(2),
              validoDesde: Value(DateTime(2026, 12, 10, 9)),
            ),
          );
      await db.registrarDose(h, DateTime(2026, 12, 15, 8));
      await db.registrarEsquecidas();
      await db.registrarEsquecidas();
      final doses = await (db.select(
        db.doses,
      )..orderBy([(d) => OrderingTerm.asc(d.previstaPara)])).get();
      expect(doses.map((d) => d.previstaPara.day), [11, 14, 15, 16]);
      final esquecidas = doses.where((d) => d.tomadaEm == null);
      expect(esquecidas.every((d) => !d.pulada && d.unidades == 2), isTrue);
      expect(
        DoseDoDia(
          (await db.select(db.horarios).get()).single,
          const Remedio(
            id: 1,
            nome: 'Losartana',
            tipo: 'comprimido',
            podePartir: false,
            gotasPorMl: 20,
            seNecessario: false,
            doseSeNecessario: 1,
          ),
          doses.first.previstaPara,
          doses.first,
        ).estado(relogio()),
        EstadoDose.esquecida,
      );
    });
  });
}
