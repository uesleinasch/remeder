import 'package:flutter/material.dart';

import '../../core/banco_scope.dart';
import '../../core/estoque.dart';
import '../../core/titulo_tela.dart';
import '../../core/widgets.dart';
import 'remedio_detalhe_page.dart';
import 'remedio_form_page.dart';

class RemediosPage extends StatelessWidget {
  const RemediosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final banco = BancoScope.of(context);
    return Scaffold(
      body: Column(
        children: [
          const TituloTela('Remédios'),
          Expanded(
            child: StreamBuilder<List<RemedioEstoque>>(
              stream: banco.watchRemediosComEstoque(),
              builder: (context, snap) {
                final lista = snap.data ?? const [];
                if (snap.hasData && lista.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.medication, size: 64),
                          SizedBox(height: 12),
                          Text(
                            'Nenhum remédio ainda',
                            style: TextStyle(fontSize: 22),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: lista.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => _CardRemedio(item: lista[i]),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-remedios',
        icon: const Icon(Icons.add),
        label: const Text('Adicionar remédio'),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const RemedioFormPage()),
        ),
      ),
    );
  }
}

class _CardRemedio extends StatelessWidget {
  const _CardRemedio({required this.item});
  final RemedioEstoque item;

  @override
  Widget build(BuildContext context) {
    final r = item.remedio;
    final tema = Theme.of(context);
    final detalhe = [r.dosagem, r.forma].whereType<String>().join(' · ');
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => RemedioDetalhePage(remedioId: r.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Row(
                spacing: 12,
                children: [
                  const FotoRemedio(),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.nome, style: tema.textTheme.titleMedium),
                        if (detalhe.isNotEmpty)
                          Text(
                            detalhe,
                            style: tema.textTheme.bodyMedium?.copyWith(
                              color: tema.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              Selo(
                icone: Icons.inventory_2,
                texto: '${item.estoque} unidades',
                fundo: tema.colorScheme.primaryContainer,
                frente: tema.colorScheme.onPrimaryContainer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
