import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/backup.dart';
import '../../core/banco_scope.dart';
import '../../core/widgets.dart';

class BackupPage extends StatefulWidget {
  const BackupPage({super.key});

  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  late final _ultimo = BancoScope.of(context).watchUltimoBackup();
  var _ocupado = false;

  Future<void> _uma(Future<void> Function() acao) async {
    if (_ocupado) return;
    _ocupado = true;
    try {
      await acao();
    } finally {
      _ocupado = false;
    }
  }

  Future<void> _fazer() async {
    final banco = BancoScope.of(context);
    await banco.fazerBackup(await pastaDoBackup());
  }

  Future<void> _restaurar() async {
    final banco = BancoScope.of(context);
    final msg = ScaffoldMessenger.of(context);
    void avisar(String texto) {
      msg.hideCurrentSnackBar();
      msg.showSnackBar(SnackBar(content: Text(texto)));
    }

    final copia = File('${await pastaDoBackup()}/restaurar.db');
    try {
      String? escolhido;
      try {
        escolhido = await escolherArquivo(copia.path);
      } on PlatformException {
        escolhido = '';
      }
      if (escolhido == null) return;
      final data = escolhido.isEmpty ? null : await dataDoBackup(copia.path);
      if (data == null) {
        avisar('Este arquivo não é um backup do Remeder.');
        return;
      }
      if (!mounted) return;
      final dia = DateFormat('dd/MM').format(data);
      final ok = await dialogoPadrao(
        context,
        titulo: 'Restaurar o backup de $dia?',
        texto: 'Os dados atuais serão trocados.',
        acao: 'Restaurar',
      );
      if (!ok) return;
      await banco.restaurar(copia.path);
      avisar('Backup de $dia restaurado.');
    } finally {
      if (copia.existsSync()) copia.deleteSync();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Backup')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                spacing: 12,
                children: [
                  const Icon(Icons.backup_outlined),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Último backup',
                          style: tema.textTheme.bodyMedium?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        StreamBuilder<DateTime?>(
                          stream: _ultimo,
                          builder: (context, snap) => Text(switch (snap) {
                            AsyncSnapshot(
                              connectionState: ConnectionState.waiting,
                            ) =>
                              '',
                            AsyncSnapshot(data: final d?) => DateFormat(
                              "dd/MM/yyyy 'às' HH:mm",
                            ).format(d),
                            _ => 'Nenhum ainda',
                          }, style: tema.textTheme.titleMedium),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              FilledButton.icon(
                icon: const Icon(Icons.backup_outlined),
                label: const Text('Fazer backup agora'),
                onPressed: () => _uma(_fazer),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.settings_backup_restore),
                label: const Text('Restaurar backup'),
                onPressed: () => _uma(_restaurar),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
