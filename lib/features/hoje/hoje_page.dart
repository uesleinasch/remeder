import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/doses.dart';
import '../../core/estoque.dart';
import '../../core/extras.dart';
import '../../core/formato.dart';
import '../../core/permissoes.dart';
import '../../core/tema.dart';
import '../../core/viagem.dart';
import '../../core/titulo_tela.dart';
import '../../core/widgets.dart';
import '../ajustes/permissoes_page.dart';
import '../compras/compra_form_page.dart';
import '../remedios/remedio_form_page.dart';
import '../remedios/dose_extra_folha.dart';
import '../viagem/viagem_page.dart';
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
            builder: (context, snap) =>
                StreamBuilder<List<(DosesExtra, Remedio)>>(
                  stream: banco.watchExtrasDoDia(agora),
                  builder: (context, ex) {
                    final lista = snap.data ?? const <DoseDoDia>[];
                    final extras = ex.data ?? const <(DosesExtra, Remedio)>[];
                    if (snap.hasData && lista.isEmpty && extras.isEmpty) {
                      return const _HojeVazio();
                    }
                    final itens = <Widget>[];
                    for (final secao in SecaoDose.values) {
                      final cards = [
                        if (secao == SecaoDose.agora)
                          for (final (e, r) in extras)
                            _CardExtra(extra: e, remedio: r),
                        for (final d in lista.where(
                          (d) => d.secao(agora) == secao,
                        ))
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
                      ];
                      if (cards.isEmpty) continue;
                      itens.add(SizedBox(height: itens.isEmpty ? 8 : 32));
                      itens.add(
                        Text(
                          _rotulos[secao]!,
                          style: tema.textTheme.titleMedium?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      );
                      itens.add(const SizedBox(height: 8));
                      itens.addAll(cards.separados(24));
                    }
                    return StreamBuilder<List<(Remedio, Previsao)>>(
                      stream: banco.watchAcabando(),
                      builder: (context, acabando) =>
                          StreamBuilder<List<Remedio>>(
                            stream: (banco.select(
                              banco.remedios,
                            )..where((r) => r.seNecessario)).watch(),
                            builder: (context, sos) {
                              final recompra = [
                                for (final (r, p)
                                    in acabando.data ??
                                        const <(Remedio, Previsao)>[])
                                  _CardRecompra(remedio: r, previsao: p),
                              ];
                              final paraExtra = sos.data ?? const <Remedio>[];
                              // Seção: 8 de margem no topo do corpo, 32 depois de um card (24 + 8).
                              return StreamBuilder<Viagem?>(
                                stream: banco.watchProximaViagem(),
                                builder: (context, viagem) =>
                                    ValueListenableBuilder(
                                      valueListenable: permissoesFaltando,
                                      builder: (context, faltando, _) {
                                        final avisos = [
                                          if (faltando.isNotEmpty)
                                            _CardPermissoes(
                                              faltam: faltando.length,
                                            ),
                                          if (viagem.data case final v?)
                                            CardProximaViagem(viagem: v),
                                          ...recompra,
                                        ];
                                        return ListView(
                                          padding: const EdgeInsets.fromLTRB(
                                            16,
                                            8,
                                            16,
                                            8,
                                          ),
                                          children: [
                                            ...avisos.separados(24),
                                            if (avisos.isNotEmpty &&
                                                itens.isNotEmpty)
                                              const SizedBox(height: 24),
                                            ...itens,
                                            if (paraExtra.isNotEmpty) ...[
                                              const SizedBox(height: 24),
                                              OutlinedButton.icon(
                                                icon: const Icon(
                                                  Icons.add_circle_outline,
                                                ),
                                                label: const Text(
                                                  'Tomar dose extra',
                                                ),
                                                onPressed: () => abrirDoseExtra(
                                                  context,
                                                  paraExtra,
                                                ),
                                              ),
                                            ],
                                          ],
                                        );
                                      },
                                    ),
                              );
                            },
                          ),
                    );
                  },
                ),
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
          final paraExtra = snap.data!.where((r) => r.seNecessario).toList();
          return EstadoVazio(
            icone: Icons.event_available_outlined,
            frase: 'Nenhuma dose hoje',
            detalhe: 'Cadastre horários na aba Remédios.',
            contorno: paraExtra.isEmpty
                ? null
                : SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('Tomar dose extra'),
                      onPressed: () => abrirDoseExtra(context, paraExtra),
                    ),
                  ),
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

class _CardPermissoes extends StatelessWidget {
  const _CardPermissoes({required this.faltam});
  final int faltam;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      color: tema.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Row(
              spacing: 12,
              children: [
                const Icon(Icons.notifications_off_outlined),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lembretes podem falhar',
                        style: tema.textTheme.titleMedium,
                      ),
                      Text(
                        faltam == 1
                            ? 'Falta 1 permissão.'
                            : 'Faltam $faltam permissões.',
                        style: tema.textTheme.bodyMedium?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            OutlinedButton(
              style: botaoDeCard,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const PermissoesPage()),
              ),
              child: const Text('Ativar permissões'),
            ),
          ],
        ),
      ),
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

class _CardExtra extends StatelessWidget {
  const _CardExtra({required this.extra, required this.remedio});
  final DosesExtra extra;
  final Remedio remedio;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            LinhaAdaptavel(
              inicio: FotoRemedio(caminho: remedio.fotoPath),
              meio: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(remedio.nome, style: tema.textTheme.titleMedium),
                  Text(
                    [
                      quantidadeTexto(extra.quantidade, remedio.tipoRemedio),
                      if (extra.motivo case final m?) m.toLowerCase(),
                    ].join(' · '),
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              fim: Text(
                horaDe(extra.tomadaEm),
                style: tema.textTheme.titleMedium,
              ),
            ),
            Selo(
              icone: Icons.add_circle_outline,
              texto: 'Extra',
              fundo: tema.colorScheme.primaryContainer,
              frente: tema.colorScheme.onSurface,
            ),
          ],
        ),
      ),
    );
  }
}
