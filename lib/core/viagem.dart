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

extension ViagemQueries on Banco {
  Stream<Viagem?> watchViagem() =>
      select(viagens).watchSingleOrNull().map(_aindaVale);

  Future<Viagem?> viagem() async =>
      _aindaVale(await select(viagens).getSingleOrNull());

  Viagem? _aindaVale(Viagem? v) =>
      v == null || diasEntre(relogio(), v.volta) < 0 ? null : v;

  Future<void> salvarViagem({
    String? destino,
    required DateTime ida,
    required DateTime volta,
  }) => transaction(() async {
    final antes = await select(viagens).getSingleOrNull();
    final mesmas =
        antes != null &&
        diasEntre(antes.ida, ida) == 0 &&
        diasEntre(antes.volta, volta) == 0;
    if (!mesmas) await delete(malas).go();
    await into(viagens).insertOnConflictUpdate(
      ViagensCompanion.insert(
        id: const Value(1),
        destino: Value(destino),
        ida: ida,
        volta: volta,
        conferidaEm: mesmas ? Value(antes.conferidaEm) : const Value(null),
        lembrarDepois: mesmas ? Value(antes.lembrarDepois) : const Value(null),
      ),
    );
  });

  Future<void> conferirViagem() =>
      (update(viagens)).write(ViagensCompanion(conferidaEm: Value(relogio())));

  Future<void> lembrarDaViagemDepois() => (update(viagens)).write(
    ViagensCompanion(lembrarDepois: Value(relogio().add(lembrarViagemPor))),
  );

  Future<void> marcarNaMala(int remedioId, bool sim) => into(malas)
      .insertOnConflictUpdate(
        MalasCompanion.insert(remedioId: Value(remedioId), naMala: Value(sim)),
      );

  Stream<List<ItemMala>> watchMala() => customSelect(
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
  ).watch().asyncMap((_) => mala());

  Future<List<ItemMala>> mala() async {
    final v = await viagem();
    if (v == null) return const [];
    final marcados = {
      for (final m in await select(malas).get())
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
