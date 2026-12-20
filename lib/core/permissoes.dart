import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

enum Permissao { notificacoes, alarme, bateria, sobreApps }

const _canal = MethodChannel('remeder/permissoes');

final permissoesFaltando = ValueNotifier<Set<Permissao>>({});

Future<Set<Permissao>> Function() lerFaltando = () async {
  final nomes = await _canal.invokeListMethod<String>('faltando') ?? [];
  return {for (final n in nomes) Permissao.values.byName(n)};
};

Future<void> Function(Permissao) pedirPermissao = (p) async {
  if (p == Permissao.notificacoes) {
    final ok = await FlutterLocalNotificationsPlugin()
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    if (ok ?? false) return;
  }
  await _canal.invokeMethod('ativar', p.name);
};

Future<void> Function() abrirAjustesDaCamera = () =>
    _canal.invokeMethod('ativar', 'camera');

Future<void> conferirPermissoes() async =>
    permissoesFaltando.value = await lerFaltando();
