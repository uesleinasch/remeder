import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/material.dart' show Color, IconData, Icons;
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'banco.dart';
import 'doses.dart';
import 'lembretes.dart';

enum Semaforo {
  emDia(
    'Em dia',
    Icons.sentiment_satisfied_outlined,
    Color(0xFF0B6E4F),
    Color(0xFFFFFFFF),
  ),
  horaDaDose(
    'Hora da dose',
    Icons.sentiment_neutral_outlined,
    Color(0xFFFFDDB3),
    Color(0xFF2A1800),
  ),
  atrasada(
    'Dose atrasada',
    Icons.sentiment_dissatisfied_outlined,
    Color(0xFFB3261E),
    Color(0xFFFFFFFF),
  );

  const Semaforo(this.rotulo, this.icone, this.fundo, this.frente);
  final String rotulo;
  final IconData icone;
  final Color fundo;
  final Color frente;
}

class Sinal {
  const Sinal(this.desde, this.estado, [this.horarioId, this.previstaPara]);
  final DateTime desde;
  final Semaforo estado;
  final int? horarioId;
  final DateTime? previstaPara;

  String? get payload => horarioId == null
      ? null
      : Lembrete.payloadDaDose(horarioId!, previstaPara!);

  Map<String, Object?> toJson() => {
    'desde': desde.millisecondsSinceEpoch,
    'rotulo': estado.rotulo,
    'icone': estado.icone.codePoint,
    'fundo': estado.fundo.toARGB32(),
    'frente': estado.frente.toARGB32(),
    'payload': payload,
  };
}

List<Sinal> linhaDoSemaforo(
  List<(Horario, Remedio)> horarios,
  Set<(int, DateTime)> registradas,
  DateTime agora, {
  int dias = diasDeLembrete,
}) {
  final hoje = DateTime(agora.year, agora.month, agora.day);
  final pendentes = <(Horario, DateTime)>[];
  final marcos = <DateTime>{agora};
  for (var i = 0; i <= dias; i++) {
    final dia = DateTime(hoje.year, hoje.month, hoje.day + i);
    marcos.add(dia);
    if (i == dias) break;
    for (final (h, _) in horarios) {
      if (!h.ativo || h.diasSemanaMascara & (1 << (dia.weekday - 1)) == 0) {
        continue;
      }
      final previsto = previstoNo(dia, h.minutoDoDia);
      if (previsto.isBefore(h.validoDesde) ||
          registradas.contains((h.id, previsto))) {
        continue;
      }
      pendentes.add((h, previsto));
      marcos
        ..add(previsto)
        ..add(previsto.add(janelaAgora));
    }
  }
  Sinal sinalEm(DateTime t) {
    (Horario, DateTime)? hora;
    for (final (h, p) in pendentes) {
      final fimDoDia = DateTime(p.year, p.month, p.day + 1);
      if (t.isBefore(p) || !t.isBefore(fimDoDia)) continue;
      if (t.isBefore(p.add(janelaAgora))) {
        hora ??= (h, p);
      } else {
        return Sinal(t, Semaforo.atrasada, h.id, p);
      }
    }
    return hora == null
        ? Sinal(t, Semaforo.emDia)
        : Sinal(t, Semaforo.horaDaDose, hora.$1.id, hora.$2);
  }

  final linha = <Sinal>[];
  for (final t in marcos.where((t) => !t.isBefore(agora)).toList()..sort()) {
    final s = sinalEm(t);
    if (linha.lastOrNull case final u?
        when u.estado == s.estado && u.payload == s.payload) {
      continue;
    }
    linha.add(s);
  }
  return linha;
}

extension SemaforoQueries on Banco {
  Future<List<Sinal>> semaforo() async {
    final agora = relogio();
    final hoje = DateTime(agora.year, agora.month, agora.day);
    final hs = await (select(horarios)..where((h) => h.ativo.equals(true)))
        .join([innerJoin(remedios, remedios.id.equalsExp(horarios.remedioId))])
        .get();
    final ds = await (select(
      doses,
    )..where((d) => d.previstaPara.isBiggerOrEqualValue(hoje))).get();
    return linhaDoSemaforo(
      [for (final r in hs) (r.readTable(horarios), r.readTable(remedios))],
      {for (final d in ds) (d.horarioId, d.previstaPara)},
      agora,
    );
  }

  Stream<bool> watchAlertaSobreApps() =>
      (select(preferencias))
          .watchSingleOrNull()
          .map((p) => p?.alertaSobreApps ?? false);

  Future<void> mudarAlertaSobreApps(bool sim) => into(preferencias)
      .insertOnConflictUpdate(
        PreferenciasCompanion.insert(
          id: const Value(1),
          alertaSobreApps: Value(sim),
        ),
      );
}

// Lido por SemaforoService.kt, que observa este arquivo.
Future<void> gravarSemaforo(List<Sinal> linha) async {
  final dir = await getApplicationSupportDirectory();
  final tmp = File('${dir.path}/semaforo.json.tmp');
  await tmp.writeAsString(jsonEncode([for (final s in linha) s.toJson()]));
  await tmp.rename('${dir.path}/semaforo.json');
}

const _canal = MethodChannel('remeder/semaforo');

Future<void> ligarSemaforo(bool sim) => _canal.invokeMethod('ligar', sim);

Future<String?> toqueQueAbriuPeloSemaforo() =>
    _canal.invokeMethod<String>('toque');

void aoTocarNoSemaforo(void Function(String? payload) acao) =>
    _canal.setMethodCallHandler((c) async => acao(c.arguments as String?));
