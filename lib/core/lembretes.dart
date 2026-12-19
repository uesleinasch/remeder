import 'package:drift/drift.dart';

import 'banco.dart';
import 'doses.dart';
import 'estoque.dart';
import 'formato.dart';
import 'viagem.dart';

const diasDeLembrete = 14;
const adiarPor = Duration(minutes: 15);
const maxAdiamentos = 3;
const repetirACada = Duration(minutes: 30);
const repeticoes = 4;
const horaDaRecompra = 9;
const horaDaVespera = 20;
const horaDaIda = 8;

class Lembrete {
  const Lembrete({
    this.horarioId,
    this.previstaPara,
    this.remedioId,
    this.viagemId,
    required this.quando,
    required this.titulo,
    required this.corpo,
    this.podeAdiar = true,
    this.somePor,
  });
  final int? horarioId;
  final DateTime? previstaPara;
  final int? remedioId;
  final int? viagemId;
  final DateTime quando;
  final String titulo;
  final String corpo;
  final bool podeAdiar;
  final Duration? somePor;

  bool get ehDose => horarioId != null;
  bool get ehViagem => viagemId != null;

  static String payloadDaDose(int horarioId, DateTime previstaPara) =>
      '$horarioId|${previstaPara.toIso8601String()}';

  String get payload => ehDose
      ? payloadDaDose(horarioId!, previstaPara!)
      : ehViagem
      ? 'viagem|$viagemId'
      : 'remedio|$remedioId';

  static int? _id(String prefixo, String? payload) {
    final partes = payload?.split('|');
    if (partes == null || partes.length != 2 || partes[0] != prefixo) {
      return null;
    }
    return int.tryParse(partes[1]);
  }

  static int? doRemedio(String? payload) => _id('remedio', payload);

  static int? daViagem(String? payload) => _id('viagem', payload);

  static (int, DateTime)? daDose(String? payload) {
    final partes = payload?.split('|');
    if (partes == null || partes.length != 2) return null;
    final id = int.tryParse(partes[0]);
    final quando = DateTime.tryParse(partes[1]);
    return id == null || quando == null ? null : (id, quando);
  }
}

List<Lembrete> proximosLembretes(
  List<(Horario, Remedio)> horarios,
  Set<(int, DateTime)> registradas,
  DateTime agora, {
  Map<(int, DateTime), Adiamento> adiados = const {},
  int dias = diasDeLembrete,
}) {
  final hoje = DateTime(agora.year, agora.month, agora.day);
  final lista = <Lembrete>[];
  for (var i = 0; i < dias; i++) {
    final dia = DateTime(hoje.year, hoje.month, hoje.day + i);
    for (final (h, r) in horarios) {
      if (!h.ativo || h.diasSemanaMascara & (1 << (dia.weekday - 1)) == 0) {
        continue;
      }
      final previsto = previstoNo(dia, h.minutoDoDia);
      if (previsto.isBefore(h.validoDesde) ||
          registradas.contains((h.id, previsto))) {
        continue;
      }
      final adiado = adiados[(h.id, previsto)];
      final inicio = adiado?.ate ?? previsto;
      // Sem registro, a dose volta a avisar; cada aviso some quando vem o seguinte.
      for (var k = 0; k <= repeticoes; k++) {
        final quando = inicio.add(repetirACada * k);
        if (!quando.isAfter(agora)) continue;
        lista.add(
          Lembrete(
            horarioId: h.id,
            previstaPara: previsto,
            quando: quando,
            titulo: 'Hora do remédio: ${r.nome}',
            corpo:
                '${detalheDose(DoseDoDia(h, r, previsto, null))} · ${horaDe(previsto)}',
            podeAdiar: (adiado?.vezes ?? 0) < maxAdiamentos,
            somePor: k < repeticoes ? repetirACada : null,
          ),
        );
      }
    }
  }
  return lista..sort((a, b) => a.quando.compareTo(b.quando));
}

Lembrete? lembreteDeRecompra(Remedio r, Previsao p, DateTime agora) {
  final dias = p.diasRestantes;
  if (dias == null) return null;
  final quando = DateTime(
    agora.year,
    agora.month,
    agora.day + dias - p.diasAviso,
    horaDaRecompra,
  );
  if (!quando.isAfter(agora)) return null;
  return Lembrete(
    remedioId: r.id,
    quando: quando,
    titulo: 'Hora de comprar: ${r.nome}',
    corpo: p.diasAviso == 1 ? 'Acaba em 1 dia' : 'Acaba em ${p.diasAviso} dias',
  );
}

List<Lembrete> lembretesDaViagem(Viagem v, DateTime agora) {
  if (v.conferidaEm != null) return const [];
  final janela = repetirACada * repeticoes;
  final fixos = [
    DateTime(v.ida.year, v.ida.month, v.ida.day - 1, horaDaVespera),
    DateTime(v.ida.year, v.ida.month, v.ida.day, horaDaIda),
  ];
  final d = v.lembrarDepois;
  bool cobre(DateTime s) =>
      d != null && !d.isBefore(s) && !d.isAfter(s.add(janela));
  // O adiamento recomeça a série em que caiu, para não avisar duas vezes.
  final inicios = [
    for (final s in fixos) cobre(s) ? d! : s,
    if (d != null && !fixos.any(cobre)) d,
  ];
  final destino = v.destino == null ? '' : ' para ${v.destino}';
  return [
    for (final inicio in inicios)
      for (var k = 0; k <= repeticoes; k++)
        if (inicio.add(repetirACada * k) case final quando
            when quando.isAfter(agora))
          Lembrete(
            viagemId: v.id,
            quando: quando,
            titulo: 'Pegou os remédios?',
            corpo: diasEntre(quando, v.ida) == 0
                ? 'Viagem$destino hoje'
                : 'Viagem$destino amanhã',
            somePor: k < repeticoes ? repetirACada : null,
          ),
  ];
}

extension LembretesQueries on Banco {
  Stream<List<Lembrete>> watchLembretes() => customSelect(
    'SELECT 1',
    readsFrom: {
      horarios,
      remedios,
      doses,
      adiamentos,
      compras,
      ajustesEstoque,
      dosesExtras,
      preferencias,
      viagens,
    },
  ).watch().asyncMap((_) => lembretes());

  Future<List<Lembrete>> lembretes() async {
    final agora = relogio();
    final hoje = DateTime(agora.year, agora.month, agora.day);
    final hs = await (select(horarios)..where((h) => h.ativo.equals(true)))
        .join([innerJoin(remedios, remedios.id.equalsExp(horarios.remedioId))])
        .get();
    final ds = await (select(
      doses,
    )..where((d) => d.previstaPara.isBiggerOrEqualValue(hoje))).get();
    final as = await (select(
      adiamentos,
    )..where((a) => a.previstaPara.isBiggerOrEqualValue(hoje))).get();
    final recompra = [
      for (final r in await select(remedios).get())
        ?lembreteDeRecompra(r, await previsao(r.id), agora),
    ];
    final notificar =
        (await select(preferencias).getSingleOrNull())?.notificarDoses ?? true;
    return [
      if (notificar)
        ...proximosLembretes(
          [for (final r in hs) (r.readTable(horarios), r.readTable(remedios))],
          {for (final d in ds) (d.horarioId, d.previstaPara)},
          agora,
          adiados: {for (final a in as) (a.horarioId, a.previstaPara): a},
        ),
      ...recompra,
      for (final v in await viagensFuturas()) ...lembretesDaViagem(v, agora),
    ]..sort((a, b) => a.quando.compareTo(b.quando));
  }

  SimpleSelectStatement<$AdiamentosTable, Adiamento> _adiamento(
    int horarioId,
    DateTime previstaPara,
  ) => select(adiamentos)
    ..where(
      (a) =>
          a.horarioId.equals(horarioId) & a.previstaPara.equals(previstaPara),
    );

  Future<Adiamento?> adiamentoDe(int horarioId, DateTime previstaPara) =>
      _adiamento(horarioId, previstaPara).getSingleOrNull();

  Stream<int> watchVezesAdiada(int horarioId, DateTime previstaPara) =>
      _adiamento(
        horarioId,
        previstaPara,
      ).watchSingleOrNull().map((a) => a?.vezes ?? 0);

  Future<void> voltarAdiamento(
    int horarioId,
    DateTime previstaPara,
    Adiamento? antes,
  ) => antes == null
      ? (delete(adiamentos)..where(
              (a) =>
                  a.horarioId.equals(horarioId) &
                  a.previstaPara.equals(previstaPara),
            ))
            .go()
      : into(adiamentos).insertOnConflictUpdate(antes);

  Future<DateTime?> adiar(int horarioId, DateTime previstaPara) =>
      transaction(() async {
        final vezes = (await adiamentoDe(horarioId, previstaPara))?.vezes ?? 0;
        if (vezes >= maxAdiamentos) return null;
        final ate = relogio().add(adiarPor);
        await into(adiamentos).insert(
          AdiamentosCompanion.insert(
            horarioId: horarioId,
            previstaPara: previstaPara,
            vezes: vezes + 1,
            ate: ate,
          ),
          onConflict: DoUpdate(
            (_) =>
                AdiamentosCompanion(vezes: Value(vezes + 1), ate: Value(ate)),
            target: [adiamentos.horarioId, adiamentos.previstaPara],
          ),
        );
        return ate;
      });
}
