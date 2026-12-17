import 'package:flutter/material.dart';

import '../../core/banco_scope.dart';
import '../../core/doses.dart';
import '../../core/formato.dart';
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
    return StreamBuilder<List<DoseDoDia>>(
      stream: banco.watchDosesDoDia(previstaPara),
      builder: (context, snap) {
        final d = snap.data
            ?.where(
              (x) =>
                  x.horario.id == horarioId && x.previstaPara == previstaPara,
            )
            .firstOrNull;
        if (d == null) {
          return Scaffold(appBar: AppBar(title: const Text('Dose')));
        }
        final estado = d.estado(DateTime.now());
        final r = d.remedio;
        return Scaffold(
          appBar: AppBar(title: const Text('Dose')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      Text(
                        r.nome,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Text(
                        [
                          r.dosagem,
                          r.forma,
                          '${d.horario.unidadesPorDose} un.',
                        ].whereType<String>().join(' · '),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.schedule),
                          const SizedBox(width: 8),
                          Text(
                            '${dataBr(d.previstaPara)}, ${horaTexto(d.horario.minutoDoDia)}',
                          ),
                        ],
                      ),
                      ChipEstado(estado),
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
                          onPressed: () => banco.desfazerDose(d.dose!.id),
                        ),
                      ]
                    : [
                        FilledButton.icon(
                          icon: const Icon(Icons.check),
                          label: const Text('Tomei'),
                          onPressed: () => tomarComDesfazer(context, d),
                        ),
                        TextButton(
                          onPressed: () => banco.registrarDose(
                            d.horario.id,
                            d.previstaPara,
                            pulada: true,
                          ),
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
