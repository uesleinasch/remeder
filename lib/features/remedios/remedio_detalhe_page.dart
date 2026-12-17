import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/doses.dart';
import '../../core/estoque.dart';
import '../../core/formato.dart';
import '../compras/compra_form_page.dart';
import 'horarios_page.dart';
import 'remedio_form_page.dart';

class RemedioDetalhePage extends StatelessWidget {
  const RemedioDetalhePage({super.key, required this.remedioId});
  final int remedioId;

  @override
  Widget build(BuildContext context) {
    final banco = BancoScope.of(context);
    return StreamBuilder<List<RemedioEstoque>>(
      stream: banco.watchRemediosComEstoque(),
      builder: (context, snap) {
        final item = snap.data
            ?.where((e) => e.remedio.id == remedioId)
            .firstOrNull;
        if (item == null) return const Scaffold(body: SizedBox.shrink());
        final r = item.remedio;
        final detalhe = [r.dosagem, r.forma].whereType<String>().join(' · ');
        return Scaffold(
          appBar: AppBar(title: Text(r.nome)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Estoque'),
                      Text(
                        '${item.estoque} unidades',
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      if (detalhe.isNotEmpty) Text(detalhe),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              StreamBuilder<List<(Dose, Horario)>>(
                stream: banco.watchHistorico(r.id),
                builder: (context, hs) {
                  final itens = hs.data ?? const <(Dose, Horario)>[];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Últimas doses'),
                          if (itens.isEmpty)
                            const Text('Nenhuma dose registrada'),
                          for (final (d, h) in itens)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(
                                d.tomadaEm != null
                                    ? Icons.check_circle
                                    : Icons.skip_next,
                              ),
                              title: Text(
                                '${dataBr(d.previstaPara)} · ${horaTexto(h.minutoDoDia)}',
                              ),
                              trailing: Text(
                                d.tomadaEm != null ? 'Tomada' : 'Pulada',
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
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
                children: [
                  FilledButton.icon(
                    icon: const Icon(Icons.shopping_cart),
                    label: const Text('Comprar'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CompraFormPage(remedioId: r.id),
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.schedule),
                    label: const Text('Horários'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => HorariosPage(remedio: r),
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.edit),
                    label: const Text('Editar remédio'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => RemedioFormPage(remedio: r),
                      ),
                    ),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Apagar remédio'),
                    onPressed: () => _apagar(context, banco, r),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _apagar(BuildContext context, Banco banco, Remedio r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Apagar ${r.nome}?'),
        content: const Text(
          'As compras e os horários dele também serão apagados.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Apagar'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await (banco.delete(banco.remedios)..where((t) => t.id.equals(r.id))).go();
    if (context.mounted) Navigator.of(context).pop();
  }
}
