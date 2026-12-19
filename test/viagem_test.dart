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

    expect(await db.mala(), isEmpty, reason: 'sem viagem');
    await db.salvarViagem(
      destino: 'Florianópolis',
      ida: DateTime(2026, 12, 20),
      volta: DateTime(2026, 12, 27),
    );
    expect(diasDeViagem((await db.viagem())!), 8);

    final mala = {for (final i in await db.mala()) i.remedio.nome: i};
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
    await db.salvarViagem(ida: ida, volta: DateTime(2026, 12, 27));
    await db.marcarNaMala(los, true);
    expect((await db.mala()).single.naMala, isTrue);

    await db.salvarViagem(
      destino: 'Floripa',
      ida: ida,
      volta: DateTime(2026, 12, 27),
    );
    expect((await db.mala()).single.naMala, isTrue, reason: 'mesmas datas');
    expect((await db.viagem())!.destino, 'Floripa');

    await db.salvarViagem(ida: ida, volta: DateTime(2026, 12, 28));
    expect((await db.mala()).single.naMala, isFalse);
  });

  test('a viagem some depois da volta', () async {
    await db.salvarViagem(
      ida: DateTime(2026, 12, 20),
      volta: DateTime(2026, 12, 27),
    );
    relogio = () => DateTime(2026, 12, 27, 23);
    expect(await db.viagem(), isNotNull, reason: 'dia da volta');
    relogio = () => DateTime(2026, 12, 28, 0, 1);
    expect(await db.viagem(), isNull);
  });
}
