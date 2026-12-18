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

// O Android guarda no máximo 500 alarmes por app.
const _maximo = 400;
const acaoTomei = 'tomei';
const acaoAdiar = 'adiar';

NotificationDetails _detalhes({required bool podeAdiar}) => NotificationDetails(
  android: AndroidNotificationDetails(
    'doses',
    'Hora do remédio',
    channelDescription: 'Lembrete no horário de cada dose',
    importance: Importance.max,
    priority: Priority.high,
    category: AndroidNotificationCategory.reminder,
    visibility: NotificationVisibility.public,
    color: const Color(0xFF0B6E4F),
    actions: [
      const AndroidNotificationAction(acaoTomei, 'Tomei'),
      if (podeAdiar) const AndroidNotificationAction(acaoAdiar, 'Adiar 15 min'),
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
    await avisos.iniciar(pedirPermissao: false);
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

  Future<(int, DateTime)?> doseQueAbriuOApp() async {
    final abriu = await _plugin.getNotificationAppLaunchDetails();
    final r = abriu?.notificationResponse;
    if (abriu?.didNotificationLaunchApp != true || r?.actionId != null) {
      return null;
    }
    return Lembrete.daDose(r?.payload);
  }

  Future<void> iniciar({bool pedirPermissao = true}) async {
    fusos.initializeTimeZones();
    final fuso = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(fuso.identifier));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notificacao'),
      ),
      onDidReceiveNotificationResponse: responder,
      onDidReceiveBackgroundNotificationResponse: respostaEmSegundoPlano,
    );
    if (!pedirPermissao) return;
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  Future<void> responder(NotificationResponse resposta) async {
    final dose = Lembrete.daDose(resposta.payload);
    if (dose == null) return;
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
    await _plugin.cancelAllPendingNotifications();
    for (final (i, l) in lembretes.take(_maximo).indexed) {
      await _plugin.zonedSchedule(
        id: i,
        scheduledDate: tz.TZDateTime.from(l.quando, tz.local),
        notificationDetails: _detalhes(podeAdiar: l.podeAdiar),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        title: l.titulo,
        body: l.corpo,
        payload: l.payload,
      );
    }
  }
}
