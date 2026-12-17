import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/formato.dart';
import '../../core/titulo_tela.dart';
import 'compra_form_page.dart';

class CompraComRemedio {
  CompraComRemedio(this.compra, this.nome);
  final Compra compra;
  final String nome;
}

class ComprasPage extends StatelessWidget {
  const ComprasPage({super.key});

  @override
  Widget build(BuildContext context) {
    final banco = BancoScope.of(context);
    final q = banco.select(banco.compras).join([
      innerJoin(
        banco.remedios,
        banco.remedios.id.equalsExp(banco.compras.remedioId),
      ),
    ])..orderBy([OrderingTerm.desc(banco.compras.data)]);
    return Scaffold(
      body: Column(
        children: [
          const TituloTela('Compras'),
          Expanded(
            child: StreamBuilder<List<CompraComRemedio>>(
              stream: q.watch().map(
                (rows) => [
                  for (final r in rows)
                    CompraComRemedio(
                      r.readTable(banco.compras),
                      r.readTable(banco.remedios).nome,
                    ),
                ],
              ),
              builder: (context, snap) {
                final lista = snap.data ?? const <CompraComRemedio>[];
                final total = lista.fold<int>(
                  0,
                  (s, c) => s + (c.compra.valorCentavos ?? 0),
                );
                final tema = Theme.of(context);
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: [
                    Card(
                      color: tema.colorScheme.primaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 12,
                          children: [
                            Text(
                              'Gasto total',
                              style: tema.textTheme.bodyMedium,
                            ),
                            Text(
                              moeda(total),
                              style: tema.textTheme.headlineMedium?.copyWith(
                                fontSize: 34,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (snap.hasData && lista.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            'Nenhuma compra ainda',
                            style: TextStyle(fontSize: 22),
                          ),
                        ),
                      ),
                    for (final c in lista) ...[
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            spacing: 12,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      c.nome,
                                      style: tema.textTheme.titleMedium,
                                    ),
                                    Text(
                                      '${c.compra.quantidade} unidades · ${dataBr(c.compra.data)}',
                                      style: tema.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: tema
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                c.compra.valorCentavos == null
                                    ? '—'
                                    : moeda(c.compra.valorCentavos!),
                                style: tema.textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-compras',
        icon: const Icon(Icons.add),
        label: const Text('Registrar compra'),
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const CompraFormPage())),
      ),
    );
  }
}
