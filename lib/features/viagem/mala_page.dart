import 'dart:math' show max;

import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../core/viagem.dart';
import '../../core/widgets.dart';
import '../compras/compra_form_page.dart';

class _Marca extends StatelessWidget {
  const _Marca({
    required this.texto,
    required this.marcado,
    required this.onChanged,
  });
  final String texto;
  final bool marcado;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final c = tema.colorScheme;
    return Semantics(
      checked: marcado,
      child: InkWell(
        onTap: () => onChanged(!marcado),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            spacing: 12,
            children: [
              Icon(
                marcado ? Icons.check_box : Icons.check_box_outline_blank,
                color: marcado ? c.primary : c.onSurfaceVariant,
              ),
              Expanded(child: Text(texto, style: tema.textTheme.bodyLarge)),
            ],
          ),
        ),
      ),
    );
  }
}

const rotaDaViagem = 'viagem';

class MalaPage extends StatelessWidget {
  const MalaPage({super.key, required this.viagemId});
  final int viagemId;

  @override
  Widget build(BuildContext context) {
    final banco = BancoScope.of(context);
    final tema = Theme.of(context);
    final sm = tema.textTheme.bodyMedium?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Lista da mala')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StreamBuilder(
            stream: banco.watchViagem(viagemId),
            builder: (context, snap) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                snap.data == null
                    ? ''
                    : 'Viagem de ${diaMes(snap.data!.ida)} a '
                          '${diaMes(snap.data!.volta)}',
                style: tema.textTheme.titleSmall?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ItemMala>>(
              stream: banco.watchMala(viagemId),
              builder: (context, snap) => ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                children: [
                  for (final i in snap.data ?? const <ItemMala>[])
                    _CardMala(viagemId: viagemId, item: i, sm: sm),
                ].separados(24),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ConferenciaPage(viagemId: viagemId),
              ),
            ),
            child: const Text('Conferir antes de sair'),
          ),
        ),
      ),
    );
  }
}

class _CardMala extends StatelessWidget {
  const _CardMala({
    required this.viagemId,
    required this.item,
    required this.sm,
  });
  final int viagemId;
  final ItemMala item;
  final TextStyle? sm;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final r = item.remedio;
    final tipo = r.tipoRemedio;
    return Card(
      color: item.faltaComprar ? tema.colorScheme.errorContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            LinhaAdaptavel(
              inicio: FotoRemedio(caminho: r.fotoPath),
              meio: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.nome, style: tema.textTheme.titleMedium),
                  Text(
                    item.faltaComprar
                        ? 'Levar ${doseTexto(item.levar, tipo)} · tem só '
                              '${doseTexto(max(0, item.temNaIda), tipo)}'
                        : 'Levar ${quantidadeTexto(item.levar, tipo)}',
                    style: sm,
                  ),
                ],
              ),
            ),
            if (item.faltaComprar) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Selo(
                  icone: Icons.warning_amber,
                  texto: 'Falta comprar',
                  fundo: tema.colorScheme.error,
                  frente: tema.colorScheme.onError,
                ),
              ),
              OutlinedButton(
                style: botaoDeCard,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CompraFormPage(remedioId: r.id),
                  ),
                ),
                child: const Text('Registrar compra'),
              ),
            ],
            _Marca(
              texto: 'Na mala',
              marcado: item.naMala,
              onChanged: (sim) =>
                  BancoScope.of(context).marcarNaMala(viagemId, r.id, sim),
            ),
          ],
        ),
      ),
    );
  }
}

class ConferenciaPage extends StatefulWidget {
  const ConferenciaPage({super.key, required this.viagemId});
  final int viagemId;

  @override
  State<ConferenciaPage> createState() => _ConferenciaPageState();
}

class _ConferenciaPageState extends State<ConferenciaPage> {
  final _pegos = <int>{};

  void _voltarAoInicio() {
    if (mounted) {
      Navigator.of(
        context,
      ).popUntil((rota) => rota.isFirst || rota.settings.name == rotaDaViagem);
    }
  }

  @override
  Widget build(BuildContext context) {
    final banco = BancoScope.of(context);
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Antes de sair')),
      body: StreamBuilder<List<ItemMala>>(
        stream: banco.watchMala(widget.viagemId),
        builder: (context, snap) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          children: [
            Center(
              child: Icon(
                Icons.luggage_outlined,
                size: 72,
                color: tema.colorScheme.primary,
              ),
            ),
            Text(
              'Pegou os remédios?',
              textAlign: TextAlign.center,
              style: tema.textTheme.headlineMedium,
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  spacing: 16,
                  children: [
                    for (final i in snap.data ?? const <ItemMala>[])
                      _Marca(
                        texto:
                            '${i.remedio.nome} · '
                            '${doseTexto(i.levar, i.remedio.tipoRemedio)}',
                        marcado: _pegos.contains(i.remedio.id),
                        onChanged: (sim) => setState(
                          () => sim
                              ? _pegos.add(i.remedio.id)
                              : _pegos.remove(i.remedio.id),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ].separados(24),
        ),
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
                icon: const Icon(Icons.check),
                label: const Text('Peguei tudo'),
                onPressed: () async {
                  await banco.conferirViagem(widget.viagemId);
                  _voltarAoInicio();
                },
              ),
              TextButton(
                onPressed: () async {
                  await banco.lembrarDaViagemDepois(widget.viagemId);
                  _voltarAoInicio();
                },
                child: const Text('Lembrar mais tarde'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
