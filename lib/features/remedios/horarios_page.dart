import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/formato.dart';
import 'horario_form_page.dart';

class HorariosPage extends StatelessWidget {
  const HorariosPage({super.key, required this.remedio});
  final Remedio remedio;

  @override
  Widget build(BuildContext context) {
    final banco = BancoScope.of(context);
    final q = banco.select(banco.horarios)
      ..where((t) => t.remedioId.equals(remedio.id))
      ..orderBy([(t) => OrderingTerm.asc(t.minutoDoDia)]);
    return Scaffold(
      appBar: AppBar(title: const Text('Horários')),
      body: StreamBuilder<List<Horario>>(
        stream: q.watch(),
        builder: (context, snap) {
          final lista = snap.data ?? const <Horario>[];
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              Text(
                remedio.nome,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              if (snap.hasData && lista.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'Nenhum horário ainda',
                      style: TextStyle(fontSize: 22),
                    ),
                  ),
                ),
              for (final h in lista)
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: Text(
                      horaTexto(h.minutoDoDia),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    subtitle: Text(
                      '${diasTexto(h.diasSemanaMascara)} · ${h.unidadesPorDose} un.',
                    ),
                    trailing: IconButton(
                      tooltip: 'Apagar horário',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _apagar(context, banco, h),
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            HorarioFormPage(remedioId: remedio.id, horario: h),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Adicionar horário'),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => HorarioFormPage(remedioId: remedio.id),
          ),
        ),
      ),
    );
  }

  Future<void> _apagar(BuildContext context, Banco banco, Horario h) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Apagar o horário das ${horaTexto(h.minutoDoDia)}?'),
        content: const Text(
          'O histórico de doses desse horário também será apagado.',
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
    if (ok == true) {
      await (banco.delete(
        banco.horarios,
      )..where((t) => t.id.equals(h.id))).go();
    }
  }
}
