import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remeder/core/banco.dart';
import 'package:remeder/core/doses.dart';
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

  Future<int> remedio(
    String nome, {
    String tipo = 'comprimido',
    bool partir = false,
  }) => db
      .into(db.remedios)
      .insert(
        RemediosCompanion.insert(
          nome: nome,
          tipo: Value(tipo),
          podePartir: Value(partir),
        ),
      );

  Future<void> horario(int r, int minuto, double unidades) => db
      .into(db.horarios)
      .insert(
        HorariosCompanion.insert(
          remedioId: r,
          minutoDoDia: minuto,
          unidadesPorDose: Value(unidades),
          validoDesde: Value(DateTime(2026, 12, 1)),
        ),
      );

  Future<void> compra(int r, double qtd) => db
      .into(db.compras)
      .insert(
        ComprasCompanion.insert(
          remedioId: r,
          quantidade: qtd,
          data: DateTime(2026, 12, 1),
        ),
      );

  test('arredonda para cima no passo do tipo', () {
    expect(paraCima(7.3, 0.25), 7.5);
    expect(paraCima(7.5, 0.25), 7.5);
    expect(paraCima(1.1 * 10, 1), 11, reason: 'erro de ponto flutuante');
    expect(paraCima(10.2, 1), 11);
  });

  test('levar = consumo por dia × (dias + 2), com dose fracionada', () async {
    final los = await remedio('Losartana');
    await horario(los, 8 * 60, 1);
    await horario(los, 20 * 60, 1);
    await compra(los, 12);
    final met = await remedio('Metformina', partir: true);
    await horario(met, 12 * 60, 0.75);
    await compra(met, 30);
    final xarope = await remedio('Xarope', tipo: 'liquido');
    await horario(xarope, 9 * 60, 2.5);
    await compra(xarope, 100);
    await remedio('Sem horário');

    expect(await db.mala(1), isEmpty, reason: 'sem viagem');
    final id = await db.salvarViagem(
      destino: 'Florianópolis',
      ida: DateTime(2026, 12, 20),
      volta: DateTime(2026, 12, 27),
    );
    expect(diasDeViagem((await db.viagem(id))!), 8);

    final mala = {for (final i in await db.mala(id)) i.remedio.nome: i};
    expect(mala.keys, ['Losartana', 'Metformina', 'Xarope']);
    expect(mala['Losartana']!.levar, 20);
    expect(
      mala['Losartana']!.temNaIda,
      12 - 3 * 2,
      reason: 'consome até a ida',
    );
    expect(mala['Losartana']!.faltaComprar, isTrue);
    expect(mala['Metformina']!.levar, 7.5, reason: '¾ × 10, passo ¼');
    expect(mala['Metformina']!.faltaComprar, isFalse);
    expect(mala['Xarope']!.levar, 25);
  });

  test('marcar na mala; mudar as datas limpa as marcas', () async {
    final los = await remedio('Losartana');
    await horario(los, 8 * 60, 1);
    final ida = DateTime(2026, 12, 20);
    final id = await db.salvarViagem(ida: ida, volta: DateTime(2026, 12, 27));
    await db.marcarNaMala(id, los, true);
    expect((await db.mala(id)).single.naMala, isTrue);

    await db.salvarViagem(
      id: id,
      destino: 'Floripa',
      ida: ida,
      volta: DateTime(2026, 12, 27),
    );
    expect((await db.mala(id)).single.naMala, isTrue, reason: 'mesmas datas');
    expect((await db.viagem(id))!.destino, 'Floripa');

    await db.salvarViagem(id: id, ida: ida, volta: DateTime(2026, 12, 28));
    expect((await db.mala(id)).single.naMala, isFalse);
  });

  test(
    'histórico: passada sai das futuras e do T1; apagar leva a mala',
    () async {
      final los = await remedio('Losartana');
      await horario(los, 8 * 60, 1);
      final flo = await db.salvarViagem(
        destino: 'Florianópolis',
        ida: DateTime(2026, 12, 20),
        volta: DateTime(2026, 12, 27),
      );
      final longe = await db.salvarViagem(
        ida: DateTime(2027, 3, 10),
        volta: DateTime(2027, 3, 17),
      );
      await db.marcarNaMala(flo, los, true);

      expect((await db.viagensFuturas()).map((v) => v.id), [flo, longe]);
      expect((await db.watchProximaViagem().first)?.id, flo, reason: '3 dias');

      relogio = () => DateTime(2026, 12, 27, 23);
      expect((await db.viagensFuturas()).map((v) => v.id), [flo, longe]);
      relogio = () => DateTime(2026, 12, 28, 0, 1);
      expect((await db.viagensFuturas()).map((v) => v.id), [longe]);
      expect(await db.watchProximaViagem().first, isNull, reason: 'longe');
      expect((await db.watchViagens().first).length, 2, reason: 'histórico');

      await db.apagarViagem(flo);
      expect(await db.viagem(flo), isNull);
      expect(await db.select(db.malas).get(), isEmpty);
    },
  );
}
