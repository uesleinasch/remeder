import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/painting.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:timezone/data/latest_all.dart' as fusos;
import 'package:timezone/timezone.dart' as tz;

import 'banco.dart';
import 'doses.dart';
import 'lembretes.dart';
import 'semaforo.dart';
import 'tela_inicial.dart';

// O Android guarda no máximo 500 alarmes por app.
const _maximo = 400;
const acaoTomei = 'tomei';
const acaoAdiar = 'adiar';

const _recompra = NotificationDetails(
  android: AndroidNotificationDetails(
    'recompra',
    'Hora de comprar',
    channelDescription: 'Aviso quando um remédio está acabando',
    importance: Importance.high,
    category: AndroidNotificationCategory.reminder,
    color: Color(0xFF0B6E4F),
  ),
);

NotificationDetails _viagem(Lembrete l) => NotificationDetails(
  android: AndroidNotificationDetails(
    'viagem',
    'Viagem',
    channelDescription: 'Lembrete de levar os remédios na viagem',
    importance: Importance.high,
    category: AndroidNotificationCategory.reminder,
    color: const Color(0xFF0B6E4F),
    timeoutAfter: l.somePor?.inMilliseconds,
  ),
);

NotificationDetails _detalhes(Lembrete l) => NotificationDetails(
  android: AndroidNotificationDetails(
    'doses',
    'Hora do remédio',
    channelDescription: 'Lembrete no horário de cada dose',
    importance: Importance.max,
    priority: Priority.high,
    category: AndroidNotificationCategory.reminder,
    visibility: NotificationVisibility.public,
    color: const Color(0xFF0B6E4F),
    timeoutAfter: l.somePor?.inMilliseconds,
    actions: [
      const AndroidNotificationAction(acaoTomei, 'Tomei'),
      if (l.podeAdiar)
        const AndroidNotificationAction(acaoAdiar, 'Adiar 15 min'),
    ],
  ),
);

@pragma('vm:entry-point')
Future<void> respostaEmSegundoPlano(NotificationResponse resposta) async {
  DartPluginRegistrant.ensureInitialized();
  await initializeDateFormatting('pt_BR');
  final banco = Banco();
  try {
    final avisos = Notificacoes(banco);
    await avisos.iniciar();
    await avisos.responder(resposta);
  } finally {
    await banco.close();
  }
}

class Notificacoes {
  Notificacoes(this.banco);
  final Banco banco;
  final _plugin = FlutterLocalNotificationsPlugin();
  void Function(int horarioId, DateTime previstaPara)? aoTocar;
  void Function(int remedioId)? aoTocarRecompra;
  void Function(int viagemId)? aoTocarViagem;

  Future<NotificationResponse?> toqueQueAbriuOApp() async {
    final abriu = await _plugin.getNotificationAppLaunchDetails();
    return abriu?.didNotificationLaunchApp == true
        ? abriu!.notificationResponse
        : null;
  }

  Future<void> iniciar() async {
    fusos.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notificacao'),
      ),
      onDidReceiveNotificationResponse: responder,
      onDidReceiveBackgroundNotificationResponse: respostaEmSegundoPlano,
    );
  }

  Future<void> responder(NotificationResponse resposta) async {
    if (Lembrete.daViagem(resposta.payload) case final viagem?) {
      return aoTocarViagem?.call(viagem);
    }
    final dose = Lembrete.daDose(resposta.payload);
    if (dose == null) {
      final remedio = Lembrete.doRemedio(resposta.payload);
      if (remedio != null) aoTocarRecompra?.call(remedio);
      return;
    }
    final (horarioId, previstaPara) = dose;
    switch (resposta.actionId) {
      case acaoTomei:
        await banco.registrarDose(horarioId, previstaPara);
      case acaoAdiar:
        await banco.adiar(horarioId, previstaPara);
      default:
        aoTocar?.call(horarioId, previstaPara);
        return;
    }
    await agendar(await banco.lembretes());
  }

  var _fila = Future<void>.value();

  Future<void> agendar(List<Lembrete> lembretes) =>
      _fila = _fila.catchError((_) {}).then((_) => _agendar(lembretes));

  Future<void> _agendar(List<Lembrete> lembretes) async {
    final fuso = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(fuso.identifier));
    await _plugin.cancelAllPendingNotifications();
    for (final (i, l) in lembretes.take(_maximo).indexed) {
      await _plugin.zonedSchedule(
        id: i,
        scheduledDate: tz.TZDateTime.from(l.quando, tz.local),
        notificationDetails: l.ehDose
            ? _detalhes(l)
            : l.ehViagem
            ? _viagem(l)
            : _recompra,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        title: l.titulo,
        body: l.corpo,
        payload: l.payload,
      );
    }
    await gravarSemaforo(await banco.semaforo());
    await gravarTelaInicial(banco);
  }
}
