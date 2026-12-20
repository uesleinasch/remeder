import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/banco.dart';
import 'core/banco_scope.dart';
import 'core/lembretes.dart';
import 'core/notificacoes.dart';
import 'core/permissoes.dart';
import 'core/semaforo.dart';
import 'features/ajustes/permissoes_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');
  final banco = Banco();
  runApp(BancoScope(banco: banco, child: const RemederApp()));
  final avisos = Notificacoes(banco)
    ..aoTocar = abrirDose
    ..aoTocarRecompra = abrirRemedio
    ..aoTocarViagem = abrirConferencia;
  await avisos.iniciar();
  await conferirPermissoes();
  await WidgetsBinding.instance.endOfFrame;
  aoTocarNoSemaforo(_abrirPeloSemaforo);
  if (await avisos.toqueQueAbriuOApp() case final toque?) {
    await avisos.responder(toque);
  } else if (await toqueQueAbriuPeloSemaforo() case final toque?) {
    _abrirPeloSemaforo(toque);
  } else if (permissoesFaltando.value.isNotEmpty &&
      (await banco.select(banco.remedios).get()).isEmpty) {
    // Primeiro uso: sem remédio cadastrado.
    navegador.currentState?.push(
      MaterialPageRoute<void>(builder: (_) => const PermissoesPage()),
    );
  }
  banco.watchLembretes().listen(avisos.agendar);
  var alerta = false;
  Future<void> sincronizarSemaforo() => ligarSemaforo(
    alerta && !permissoesFaltando.value.contains(Permissao.sobreApps),
  );
  banco.watchAlertaSobreApps().listen((sim) {
    alerta = sim;
    sincronizarSemaforo();
  });
  AppLifecycleListener(
    onResume: () async {
      // As ações da notificação gravam em outro isolate, que não avisa esta conexão.
      banco.markTablesUpdated([banco.doses, banco.adiamentos]);
      await conferirPermissoes();
      await sincronizarSemaforo();
      // A janela de dias anda e o fuso pode ter mudado.
      await avisos.agendar(await banco.lembretes());
    },
  );
}

void _abrirPeloSemaforo(String? payload) {
  if (Lembrete.daDose(payload) case (final horarioId, final previstaPara)?) {
    abrirDose(horarioId, previstaPara);
  } else if (Lembrete.doRemedio(payload) case final remedioId?) {
    abrirRemedio(remedioId);
  }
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
      await avisos.iniciar();
      await avisos.agendar(await banco.lembretes());
    } finally {
      await banco.close();
    }
  } finally {
    await const MethodChannel('remeder/reagendar').invokeMethod('fim');
  }
}
