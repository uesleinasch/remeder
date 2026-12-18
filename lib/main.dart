import 'package:flutter/material.dart';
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
  final avisos = Notificacoes();
  await avisos.iniciar();
  banco.watchLembretes().listen(avisos.agendar);
  // Ao voltar ao app, a janela de dias anda e o fuso pode ter mudado.
  AppLifecycleListener(
    onResume: () async => avisos.agendar(await banco.lembretes()),
  );
}
