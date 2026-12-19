import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/banco.dart';
import 'core/banco_scope.dart';
import 'core/lembretes.dart';
import 'core/notificacoes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');
  final banco = Banco();
  runApp(BancoScope(banco: banco, child: const RemederApp()));
  final avisos = Notificacoes(banco)
    ..aoTocar = abrirDose
    ..aoTocarRecompra = abrirRemedio;
  await avisos.iniciar();
  if (await avisos.toqueQueAbriuOApp() case final toque?) {
    await WidgetsBinding.instance.endOfFrame;
    await avisos.responder(toque);
  }
  banco.watchLembretes().listen(avisos.agendar);
  AppLifecycleListener(
    onResume: () async {
      // As ações da notificação gravam em outro isolate, que não avisa esta conexão.
      banco.markTablesUpdated([banco.doses, banco.adiamentos]);
      // A janela de dias anda e o fuso pode ter mudado.
      await avisos.agendar(await banco.lembretes());
    },
  );
}

// Chamada pelo ReagendarReceiver.kt (fuso, hora, reboot e atualização).
@pragma('vm:entry-point')
Future<void> reagendarEmSegundoPlano() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  try {
    await initializeDateFormatting('pt_BR');
    final banco = Banco();
    try {
      final avisos = Notificacoes(banco);
      await avisos.iniciar(pedirPermissao: false);
      await avisos.agendar(await banco.lembretes());
    } finally {
      await banco.close();
    }
  } finally {
    await const MethodChannel('remeder/reagendar').invokeMethod('fim');
  }
}
