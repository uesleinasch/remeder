import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/doses.dart';
import '../../core/formato.dart';
import '../../core/titulo_tela.dart';
import '../../core/widgets.dart';
import '../remedios/remedio_form_page.dart';
import 'dose_card.dart';
import 'dose_detalhe_page.dart';

const _rotulos = {
  SecaoDose.atrasadas: 'Atrasadas',
  SecaoDose.agora: 'Agora',
  SecaoDose.depois: 'Depois',
};

class HojePage extends StatefulWidget {
  const HojePage({super.key});

  @override
  State<HojePage> createState() => _HojePageState();
}

class _HojePageState extends State<HojePage> {
  late final Timer _relogio;
  int? _dia;

  @override
  void initState() {
    super.initState();
    _relogio = Timer.periodic(
      const Duration(seconds: 30),
      (_) => setState(() {}),
    );
  }

  void _virouODia(DateTime agora) {
    if (_dia == agora.day) return;
    _dia = agora.day;
    BancoScope.of(context).registrarEsquecidas();
  }

  @override
  void dispose() {
    _relogio.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banco = BancoScope.of(context);
    final tema = Theme.of(context);
    final agora = relogio();
    _virouODia(agora);
    return Column(
      children: [
        TituloTela('Hoje', subtitulo: diaExtenso(agora)),
        Expanded(
          child: StreamBuilder<List<DoseDoDia>>(
            stream: banco.watchDosesDoDia(agora),
            builder: (context, snap) {
              final lista = snap.data ?? const <DoseDoDia>[];
              if (snap.hasData && lista.isEmpty) return const _HojeVazio();
              final itens = <Widget>[];
              for (final secao in SecaoDose.values) {
                final doses = lista.where((d) => d.secao(agora) == secao);
                if (doses.isEmpty) continue;
                if (itens.isNotEmpty) itens.add(const SizedBox(height: 32));
                itens.add(
                  Text(
                    _rotulos[secao]!,
                    style: tema.textTheme.titleMedium?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
                for (final d in doses) {
                  itens.add(SizedBox(height: d == doses.first ? 8 : 24));
                  itens.add(
                    DoseCard(
                      dose: d,
                      agora: agora,
                      onAbrir: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => DoseDetalhePage(
                            horarioId: d.horario.id,
                            previstaPara: d.previstaPara,
                          ),
                        ),
                      ),
                    ),
                  );
                }
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                children: itens,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HojeVazio extends StatelessWidget {
  const _HojeVazio();

  @override
  Widget build(BuildContext context) {
    final banco = BancoScope.of(context);
    return StreamBuilder<List<Remedio>>(
      stream: banco.select(banco.remedios).watch(),
      builder: (context, snap) {
        if (!snap.hasData) return const SizedBox.shrink();
        if (snap.data!.isNotEmpty) {
          return const EstadoVazio(
            icone: Icons.event_available_outlined,
            frase: 'Nenhuma dose hoje',
            detalhe: 'Cadastre horários na aba Remédios.',
          );
        }
        return EstadoVazio(
          icone: Icons.medication_outlined,
          frase: 'Nenhum remédio ainda',
          detalhe: 'Adicione um remédio para ver as doses do dia aqui.',
          botao: 'Adicionar remédio',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const RemedioFormPage()),
          ),
        );
      },
    );
  }
}
