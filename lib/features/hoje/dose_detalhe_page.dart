import 'package:flutter/material.dart';

import '../../core/banco_scope.dart';
import '../../core/doses.dart';
import '../../core/formato.dart';
import '../../core/lembretes.dart';
import '../../core/widgets.dart';
import 'dose_card.dart';

class DoseDetalhePage extends StatelessWidget {
  const DoseDetalhePage({
    super.key,
    required this.horarioId,
    required this.previstaPara,
  });
  final int horarioId;
  final DateTime previstaPara;

  @override
  Widget build(BuildContext context) {
    final banco = BancoScope.of(context);
    final appBar = AppBar(title: const Text('Dose'));
    return StreamBuilder<List<DoseDoDia>>(
      stream: banco.watchDosesDoDia(previstaPara),
      builder: (context, snap) {
        if (!snap.hasData) return Scaffold(appBar: appBar);
        final d = snap.data!
            .where(
              (x) =>
                  x.horario.id == horarioId && x.previstaPara == previstaPara,
            )
            .firstOrNull;
        if (d == null) {
          return Scaffold(
            appBar: appBar,
            body: const Padding(
              padding: EdgeInsets.only(top: 8),
              child: EstadoVazio(
                icone: Icons.event_busy_outlined,
                frase: 'Esta dose não está mais na lista',
                detalhe: 'O horário foi mudado ou apagado.',
              ),
            ),
          );
        }
        final agora = relogio();
        final tema = Theme.of(context);
        final textos = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(d.remedio.nome, style: tema.textTheme.headlineSmall),
            Text(
              detalheDose(d),
              style: tema.textTheme.bodyMedium?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        );
        return Scaffold(
          appBar: appBar,
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 16,
                    children: [
                      textoGrande(context)
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 12,
                              children: [
                                FotoRemedio(
                                  tamanho: 96,
                                  caminho: d.remedio.fotoPath,
                                ),
                                textos,
                              ],
                            )
                          : Row(
                              spacing: 12,
                              children: [
                                FotoRemedio(
                                  tamanho: 96,
                                  caminho: d.remedio.fotoPath,
                                ),
                                Expanded(child: textos),
                              ],
                            ),
                      Row(
                        spacing: 12,
                        children: [
                          const Icon(Icons.schedule_outlined),
                          Expanded(
                            child: Text(
                              quandoTexto(d.previstaPara, agora),
                              style: tema.textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      ChipEstado(d.estado(agora)),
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
                children: d.registrada
                    ? [
                        OutlinedButton.icon(
                          icon: const Icon(Icons.undo),
                          label: const Text('Desfazer registro'),
                          onPressed: () => desfazerComDesfazer(context, d),
                        ),
                      ]
                    : [
                        FilledButton.icon(
                          icon: const Icon(Icons.check),
                          label: const Text('Tomei'),
                          onPressed: () => registrarComDesfazer(context, d),
                        ),
                        StreamBuilder<int>(
                          stream: BancoScope.of(context)
                              .watchVezesAdiada(d.horario.id, d.previstaPara),
                          builder: (context, vezes) => OutlinedButton(
                            onPressed:
                                (vezes.data ?? maxAdiamentos) < maxAdiamentos
                                ? () => _adiar(context, d)
                                : null,
                            child: const Text('Adiar 15 min'),
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              registrarComDesfazer(context, d, pulada: true),
                          child: const Text('Pular dose'),
                        ),
                      ],
              ),
            ),
          ),
        );
      },
    );
  }
}

Future<void> _adiar(BuildContext context, DoseDoDia d) async {
  final banco = BancoScope.of(context);
  final antes = await banco.adiamentoDe(d.horario.id, d.previstaPara);
  final ate = await banco.adiar(d.horario.id, d.previstaPara);
  if (ate == null || !context.mounted) return;
  avisarComDesfazer(
    context,
    'Lembrete às ${horaDe(ate)}',
    () => banco.voltarAdiamento(d.horario.id, d.previstaPara, antes),
  );
}
