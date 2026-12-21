import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remeder/core/banco.dart';
import 'package:remeder/core/doses.dart';
import 'package:remeder/core/estoque.dart';
import 'package:remeder/core/tela_inicial.dart';

void main() {
  late Banco db;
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
    double estoque = 0,
    double porDia = 0,
    String tipo = 'comprimido',
    bool seNecessario = false,
  }) async {
    final id = await db
        .into(db.remedios)
        .insert(
          RemediosCompanion.insert(
            nome: nome,
            tipo: Value(tipo),
            seNecessario: Value(seNecessario),
          ),
        );
    if (estoque != 0) await db.ajustarEstoque(id, 0, estoque);
    if (porDia > 0) {
      await db
          .into(db.horarios)
          .insert(
            HorariosCompanion.insert(
              remedioId: id,
              minutoDoDia: 8 * 60,
              unidadesPorDose: Value(porDia),
              validoDesde: Value(DateTime(2026, 12, 1)),
            ),
          );
    }
    return id;
  }

  test('ordena pelo que acaba antes e monta os textos do widget', () async {
    await remedio('Sinvastatina', estoque: 60, porDia: 1);
    final los = await remedio('Losartana', estoque: 7.5, porDia: 1.5);
    await remedio('Dipirona', estoque: 340, tipo: 'gotas', seNecessario: true);
    await remedio('Metformina', porDia: 1);
    await remedio('Vitamina D', estoque: 30);

    final itens = await db.itensDaTelaInicial();
    expect(itens.map((i) => i['nome']), [
      'Metformina',
      'Losartana',
      'Sinvastatina',
      'Dipirona',
      'Vitamina D',
    ]);
    expect(itens[0], containsPair('situacao', 'Acabou'));
    expect(itens[0], containsPair('nivel', 0));
    expect(itens[0], containsPair('alerta', true));
    expect(itens[1], {
      'id': los,
      'nome': 'Losartana',
      'numero': '7 ½',
      'unidade': 'comp.',
      'situacao': '5 dias restantes',
      'curto': '5 dias',
      'nivel': 17,
      'alerta': true,
    });
    expect(itens[2], containsPair('nivel', 100));
    expect(itens[2], containsPair('alerta', false));
    expect(itens[2], containsPair('situacao', '60 dias restantes'));
    expect(itens[3], containsPair('situacao', 'Só quando precisa'));
    expect(itens[3], containsPair('curto', '340 gotas'));
    expect(itens[3], containsPair('nivel', null));
    expect(itens[3], containsPair('alerta', false));
    expect(itens[4], containsPair('situacao', 'Sem horário'));
  });
}
