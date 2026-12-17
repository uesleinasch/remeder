import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/banco_scope.dart';
import '../../core/doses.dart';
import '../../core/formato.dart';
import '../../core/titulo_tela.dart';
import 'dose_card.dart';
import 'dose_detalhe_page.dart';

class HojePage extends StatefulWidget {
  const HojePage({super.key});

  @override
  State<HojePage> createState() => _HojePageState();
}

class _HojePageState extends State<HojePage> {
  late final Timer _relogio = Timer.periodic(
    const Duration(seconds: 30),
    (_) => setState(() {}),
  );

  @override
  void dispose() {
    _relogio.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banco = BancoScope.of(context);
    final agora = DateTime.now();
    return StreamBuilder<List<DoseDoDia>>(
      stream: banco.watchDosesDoDia(agora),
      builder: (context, snap) {
        final lista = [...?snap.data]
          ..sort((a, b) {
            int peso(DoseDoDia d) => switch (d.estado(agora)) {
              EstadoDose.atrasada => 0,
              EstadoDose.pendente => 1,
              _ => 2,
            };
            final p = peso(a).compareTo(peso(b));
            return p != 0 ? p : a.previstaPara.compareTo(b.previstaPara);
          });
        final titulo = TituloTela('Hoje', subtitulo: diaExtenso(agora));
        if (snap.hasData && lista.isEmpty) {
          return Column(
            children: [
              titulo,
              const Expanded(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.event_available, size: 64),
                        SizedBox(height: 12),
                        Text(
                          'Nenhuma dose hoje',
                          style: TextStyle(fontSize: 22),
                        ),
                        Text('Cadastre horários na aba Remédios.'),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }
        return Column(
          children: [
            titulo,
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: lista.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) => DoseCard(
                  dose: lista[i],
                  agora: agora,
                  onAbrir: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DoseDetalhePage(
                        horarioId: lista[i].horario.id,
                        previstaPara: lista[i].previstaPara,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
