import 'package:flutter/painting.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as fusos;
import 'package:timezone/timezone.dart' as tz;

import 'lembretes.dart';

// O Android guarda no máximo 500 alarmes por app.
const _maximo = 400;

const _detalhes = NotificationDetails(
  android: AndroidNotificationDetails(
    'doses',
    'Hora do remédio',
    channelDescription: 'Lembrete no horário de cada dose',
    importance: Importance.max,
    priority: Priority.high,
    category: AndroidNotificationCategory.reminder,
    visibility: NotificationVisibility.public,
    color: Color(0xFF0B6E4F),
  ),
);

class Notificacoes {
  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> iniciar() async {
    fusos.initializeTimeZones();
    final fuso = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(fuso.identifier));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notificacao'),
      ),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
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
        notificationDetails: _detalhes,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        title: l.titulo,
        body: l.corpo,
        payload: '${l.horarioId}|${l.quando.toIso8601String()}',
      );
    }
  }
}
