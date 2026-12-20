import 'package:flutter/material.dart';

import '../../core/permissoes.dart';
import '../../core/tema.dart';

const _linhas = [
  (Permissao.notificacoes, Icons.notifications_outlined, 'Notificações'),
  (Permissao.alarme, Icons.alarm_outlined, 'Alarme no horário exato'),
  (Permissao.bateria, Icons.battery_full_outlined, 'Sem limite de bateria'),
  (Permissao.sobreApps, Icons.layers_outlined, 'Mostrar sobre outros apps'),
];

class PermissoesPage extends StatefulWidget {
  const PermissoesPage({super.key});

  @override
  State<PermissoesPage> createState() => _PermissoesPageState();
}

class _PermissoesPageState extends State<PermissoesPage> {
  late final AppLifecycleListener _volta;

  @override
  void initState() {
    super.initState();
    _volta = AppLifecycleListener(onResume: conferirPermissoes);
    conferirPermissoes();
  }

  @override
  void dispose() {
    _volta.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final c = tema.colorScheme;
    final sm = tema.textTheme.bodyMedium?.copyWith(color: c.onSurfaceVariant);
    return Scaffold(
      appBar: AppBar(title: const Text('Permissões')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Para os lembretes tocarem na hora certa.',
              style: tema.textTheme.titleSmall?.copyWith(
                color: c.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: permissoesFaltando,
              builder: (context, faltando, _) => ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                children: [
                  for (final (i, (p, icone, nome)) in _linhas.indexed) ...[
                    if (i > 0) const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 16,
                          children: [
                            Row(
                              spacing: 12,
                              children: [
                                Icon(icone),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        nome,
                                        style: tema.textTheme.titleMedium,
                                      ),
                                      Row(
                                        spacing: 4,
                                        children: [
                                          Icon(
                                            faltando.contains(p)
                                                ? Icons.warning_amber
                                                : Icons.check_circle,
                                            size: 18,
                                            color: faltando.contains(p)
                                                ? c.error
                                                : c.primary,
                                          ),
                                          Text(
                                            faltando.contains(p)
                                                ? 'Desativada'
                                                : 'Ativada',
                                            style: sm,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (faltando.contains(p))
                              OutlinedButton(
                                style: botaoDeCard,
                                onPressed: () =>
                                    pedirPermissao(p)
                                        .then((_) => conferirPermissoes()),
                                child: const Text('Ativar'),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
