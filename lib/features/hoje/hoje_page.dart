import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/doses.dart';
import '../../core/estoque.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../core/titulo_tela.dart';
import '../../core/widgets.dart';
import '../compras/compra_form_page.dart';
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
                itens.add(SizedBox(height: itens.isEmpty ? 8 : 32));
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
              return StreamBuilder<List<(Remedio, Previsao)>>(
                stream: banco.watchAcabando(),
                builder: (context, acabando) {
                  final cards = [
                    for (final (r, p)
                        in acabando.data ?? const <(Remedio, Previsao)>[])
                      _CardRecompra(remedio: r, previsao: p),
                  ];
                  // Seção: 8 de margem no topo do corpo, 32 depois de um card (24 + 8).
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    children: [
                      ...cards.separados(24),
                      if (cards.isNotEmpty && itens.isNotEmpty)
                        const SizedBox(height: 24),
                      ...itens,
                    ],
                  );
                },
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

class _CardRecompra extends StatelessWidget {
  const _CardRecompra({required this.remedio, required this.previsao});
  final Remedio remedio;
  final Previsao previsao;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final dias = previsao.diasRestantes;
    final texto = dias == null
        ? '${remedio.nome} acabou'
        : '${remedio.nome} ${acabaEm(dias)}';
    return Card(
      color: tema.colorScheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Row(
              spacing: 12,
              children: [
                const Icon(Icons.shopping_cart_outlined),
                Expanded(child: Text(texto, style: tema.textTheme.titleMedium)),
              ],
            ),
            OutlinedButton(
              style: botaoDeCard,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CompraFormPage(remedioId: remedio.id),
                ),
              ),
              child: const Text('Comprar'),
            ),
          ],
        ),
      ),
    );
  }
}
