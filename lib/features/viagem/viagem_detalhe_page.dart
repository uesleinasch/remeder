import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/clima.dart';
import '../../core/doses.dart';
import '../../core/formato.dart';
import '../../core/viagem.dart';
import '../../core/widgets.dart';
import 'mala_page.dart';
import 'viagem_page.dart';

const _canal = MethodChannel('remeder/mapa');

Future<void> Function(String destino) abrirMapa = (destino) =>
    _canal.invokeMethod('abrir', destino);

Route<void> rotaDeViagem(int id) => MaterialPageRoute<void>(
  settings: const RouteSettings(name: rotaDaViagem),
  builder: (_) => ViagemDetalhePage(viagemId: id),
);

class ViagemDetalhePage extends StatefulWidget {
  const ViagemDetalhePage({super.key, required this.viagemId});
  final int viagemId;

  @override
  State<ViagemDetalhePage> createState() => _ViagemDetalhePageState();
}

class _ViagemDetalhePageState extends State<ViagemDetalhePage> {
  int get viagemId => widget.viagemId;
  Future<Clima?>? _clima;
  Object? _climaDe;

  Future<Clima?>? _climaDa(Viagem v) {
    if (v.destino == null || passou(v, relogio())) return null;
    final chave = (v.destino, v.ida, v.volta);
    if (chave != _climaDe) {
      _climaDe = chave;
      _clima = buscarClima(v, relogio());
    }
    return _clima;
  }

  void _abrir(BuildContext context, Widget pagina) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => pagina));

  @override
  Widget build(BuildContext context) {
    final banco = BancoScope.of(context);
    final tema = Theme.of(context);
    final sm = tema.textTheme.titleSmall?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
    );
    return StreamBuilder<Viagem?>(
      stream: banco.watchViagem(viagemId),
      builder: (context, snap) {
        final v = snap.data;
        if (v == null) return const Scaffold();
        return Scaffold(
          appBar: AppBar(title: Text(nomeDaViagem(v))),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(periodoDaViagem(v), style: sm),
              ),
              Expanded(
                child: StreamBuilder<List<ItemMala>>(
                  stream: banco.watchMala(viagemId),
                  builder: (context, mala) => FutureBuilder<Clima?>(
                    future: _climaDa(v),
                    builder: (context, clima) => ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      children: [
                        if (clima.connectionState == ConnectionState.done &&
                            (clima.hasError || clima.data != null))
                          _CardClima(destino: v.destino!, clima: clima),
                        CardDeLinha(
                          icone: Icons.luggage_outlined,
                          titulo: 'Lista da mala',
                          detalhe: _resumoDaMala(mala.data ?? const []),
                          fim: const Icon(Icons.chevron_right),
                          onTap: () =>
                              _abrir(context, MalaPage(viagemId: viagemId)),
                        ),
                        CardDeLinha(
                          icone: Icons.fact_check_outlined,
                          titulo: 'Conferência antes de sair',
                          detalhe: v.conferidaEm == null
                              ? 'Ainda não feita'
                              : 'Feita em ${diaMes(v.conferidaEm!)} às '
                                    '${horaDe(v.conferidaEm!)}',
                          fim: const Icon(Icons.chevron_right),
                          onTap: () => _abrir(
                            context,
                            ConferenciaPage(viagemId: viagemId),
                          ),
                        ),
                        if (v.destino case final destino?)
                          CardDeLinha(
                            icone: Icons.map_outlined,
                            titulo: 'Ver no mapa',
                            detalhe: 'Abre o Google Maps em $destino',
                            fim: const Icon(Icons.open_in_new),
                            onTap: () => abrirMapa(destino),
                          ),
                        if (v.anotacoes case final texto?)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 16,
                                children: [
                                  Row(
                                    spacing: 12,
                                    children: [
                                      const Icon(Icons.notes),
                                      Expanded(
                                        child: Text(
                                          'Anotações',
                                          style: tema.textTheme.titleMedium,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(texto, style: tema.textTheme.bodyLarge),
                                ],
                              ),
                            ),
                          ),
                      ].separados(24),
                    ),
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: OutlinedButton(
                onPressed: () =>
                    _abrir(context, ViagemPage(viagemId: viagemId)),
                child: const Text('Editar viagem'),
              ),
            ),
          ),
        );
      },
    );
  }
}

String _resumoDaMala(List<ItemMala> itens) {
  if (itens.isEmpty) return 'Nenhum remédio com horário';
  final naMala = itens.where((i) => i.naMala).length;
  final falta = itens.where((i) => i.faltaComprar).length;
  return [
    '$naMala de ${itens.length} na mala',
    if (falta > 0) '$falta falta comprar',
  ].join(' · ');
}

class _CardClima extends StatelessWidget {
  const _CardClima({required this.destino, required this.clima});
  final String destino;
  final AsyncSnapshot<Clima?> clima;

  @override
  Widget build(BuildContext context) {
    final snap = clima;
    final tema = Theme.of(context);
    final sm = tema.textTheme.bodyMedium?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
    );
    final c = snap.data;
    final sub = switch (c) {
      _ when snap.hasError =>
        'Sem internet agora. O clima aparece quando conectar.',
      Clima(tipico: true, :final anoTipico) =>
        'Típico da época: as mesmas datas em $anoTipico',
      _ => 'Previsão para os dias da viagem',
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            LinhaAdaptavel(
              inicio: Icon(
                snap.hasError
                    ? Icons.cloud_off_outlined
                    : Icons.filter_drama_outlined,
              ),
              meio: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Clima em $destino', style: tema.textTheme.titleMedium),
                  Text(sub, style: sm),
                ],
              ),
            ),
            if (c != null) ...[
              if (textoGrande(context))
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: _valores(c, tema, sm),
                )
              else
                Row(
                  spacing: 12,
                  children: [
                    for (final v in _valores(c, tema, sm)) Expanded(child: v),
                  ],
                ),
              Text(
                c.tipico
                    ? 'A previsão aparece $diasDePrevisao dias antes da ida. '
                          'Fonte: Open-Meteo'
                    : 'Fonte: Open-Meteo',
                style: sm,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

List<Widget> _valores(Clima c, ThemeData tema, TextStyle? sm) => [
  for (final (rotulo, valor) in [
    ('Mínima', '${c.minima.round()}°'),
    ('Máxima', '${c.maxima.round()}°'),
    ('Chuva', c.diasDeChuva == 1 ? '1 dia' : '${c.diasDeChuva} dias'),
  ])
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(rotulo, style: sm),
        Text(valor, style: tema.textTheme.titleLarge),
      ],
    ),
];
