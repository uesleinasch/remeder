import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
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

class ViagemDetalhePage extends StatelessWidget {
  const ViagemDetalhePage({super.key, required this.viagemId});
  final int viagemId;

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
                  builder: (context, mala) => ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    children: [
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
