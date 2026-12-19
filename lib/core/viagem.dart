import 'package:drift/drift.dart';

import 'banco.dart';
import 'doses.dart';
import 'estoque.dart';

const margemDeViagem = 2;
const lembrarViagemPor = Duration(minutes: 30);

DateTime _dia(DateTime d) => DateTime.utc(d.year, d.month, d.day);

int diasEntre(DateTime de, DateTime ate) =>
    _dia(ate).difference(_dia(de)).inDays;

int diasDeViagem(Viagem v) => diasEntre(v.ida, v.volta) + 1;

double paraCima(double n, double passo) => (n / passo - 1e-9).ceil() * passo;

class ItemMala {
  const ItemMala({
    required this.remedio,
    required this.levar,
    required this.temNaIda,
    required this.naMala,
  });
  final Remedio remedio;
  final double levar;
  final double temNaIda;
  final bool naMala;

  bool get faltaComprar => temNaIda < levar;
}

ItemMala? itemDaMala(
  Remedio r,
  Previsao p,
  Viagem v,
  DateTime hoje, {
  bool naMala = false,
}) {
  if (p.consumoPorDia <= 0) return null;
  final passo = r.tipoRemedio.passo(podePartir: r.podePartir);
  final ateIda = diasEntre(hoje, v.ida).clamp(0, 1 << 30);
  return ItemMala(
    remedio: r,
    levar: paraCima(
      p.consumoPorDia * (diasDeViagem(v) + margemDeViagem),
      passo,
    ),
    temNaIda: p.estoque - p.consumoPorDia * ateIda,
    naMala: naMala,
  );
}

bool passou(Viagem v, DateTime agora) => diasEntre(agora, v.volta) < 0;

extension ViagemQueries on Banco {
  Stream<List<Viagem>> watchViagens() =>
      (select(viagens)..orderBy([(v) => OrderingTerm.asc(v.ida)])).watch();

  Future<List<Viagem>> viagensFuturas() async => [
    for (final v in await select(viagens).get())
      if (!passou(v, relogio())) v,
  ];

  Stream<Viagem?> watchViagem(int id) =>
      (select(viagens)..where((v) => v.id.equals(id))).watchSingleOrNull();

  Future<Viagem?> viagem(int id) =>
      (select(viagens)..where((v) => v.id.equals(id))).getSingleOrNull();

  Stream<Viagem?> watchProximaViagem({int dias = 7}) =>
      watchViagens().map((todas) {
        final agora = relogio();
        return todas
            .where((v) => !passou(v, agora) && diasEntre(agora, v.ida) <= dias)
            .firstOrNull;
      });

  Future<int> salvarViagem({
    int? id,
    String? destino,
    required DateTime ida,
    required DateTime volta,
    String? anotacoes,
  }) => transaction(() async {
    final antes = id == null ? null : await viagem(id);
    final mesmas =
        antes != null &&
        diasEntre(antes.ida, ida) == 0 &&
        diasEntre(antes.volta, volta) == 0;
    final dados = ViagensCompanion(
      destino: Value(destino),
      ida: Value(ida),
      volta: Value(volta),
      anotacoes: Value(anotacoes),
    );
    if (antes == null) return into(viagens).insert(dados);
    await (update(viagens)..where((v) => v.id.equals(antes.id))).write(
      mesmas
          ? dados
          : dados.copyWith(
              conferidaEm: const Value(null),
              lembrarDepois: const Value(null),
            ),
    );
    if (!mesmas) {
      await (delete(malas)..where((m) => m.viagemId.equals(antes.id))).go();
    }
    return antes.id;
  });

  Future<void> apagarViagem(int id) =>
      (delete(viagens)..where((v) => v.id.equals(id))).go();

  Future<void> conferirViagem(int id) =>
      (update(viagens)..where((v) => v.id.equals(id))).write(
        ViagensCompanion(conferidaEm: Value(relogio())),
      );

  Future<void> lembrarDaViagemDepois(int id) =>
      (update(viagens)..where((v) => v.id.equals(id))).write(
        ViagensCompanion(lembrarDepois: Value(relogio().add(lembrarViagemPor))),
      );

  Future<void> marcarNaMala(int viagemId, int remedioId, bool sim) =>
      into(malas).insertOnConflictUpdate(
        MalasCompanion.insert(
          viagemId: viagemId,
          remedioId: remedioId,
          naMala: Value(sim),
        ),
      );

  Stream<List<ItemMala>> watchMala(int viagemId) => customSelect(
    'SELECT 1',
    readsFrom: {
      viagens,
      malas,
      remedios,
      compras,
      doses,
      horarios,
      dosesExtras,
      ajustesEstoque,
    },
  ).watch().asyncMap((_) => mala(viagemId));

  Future<List<ItemMala>> mala(int viagemId) async {
    final v = await viagem(viagemId);
    if (v == null) return const [];
    final marcados = {
      for (final m in await (select(
        malas,
      )..where((m) => m.viagemId.equals(viagemId))).get())
        if (m.naMala) m.remedioId,
    };
    final hoje = relogio();
    return [
      for (final r in await (select(
        remedios,
      )..orderBy([(r) => OrderingTerm.asc(r.nome)])).get())
        ?itemDaMala(
          r,
          await previsao(r.id),
          v,
          hoje,
          naMala: marcados.contains(r.id),
        ),
    ];
  }
}
