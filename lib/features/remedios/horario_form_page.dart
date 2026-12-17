import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/formato.dart';

class HorarioFormPage extends StatefulWidget {
  const HorarioFormPage({super.key, required this.remedioId, this.horario});
  final int remedioId;
  final Horario? horario;

  @override
  State<HorarioFormPage> createState() => _HorarioFormPageState();
}

class _HorarioFormPageState extends State<HorarioFormPage> {
  late int _minuto = widget.horario?.minutoDoDia ?? 8 * 60;
  late int _unidades = widget.horario?.unidadesPorDose ?? 1;
  late int _mascara = widget.horario?.diasSemanaMascara ?? 127;

  Future<void> _escolherHora() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _minuto ~/ 60, minute: _minuto % 60),
    );
    if (t != null) setState(() => _minuto = t.hour * 60 + t.minute);
  }

  Future<void> _salvar() async {
    final banco = BancoScope.of(context);
    final c = HorariosCompanion(
      remedioId: Value(widget.remedioId),
      minutoDoDia: Value(_minuto),
      unidadesPorDose: Value(_unidades),
      diasSemanaMascara: Value(_mascara),
    );
    final h = widget.horario;
    if (h == null) {
      await banco.into(banco.horarios).insert(c);
    } else {
      await (banco.update(
        banco.horarios,
      )..where((t) => t.id.equals(h.id))).write(c);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.horario == null ? 'Novo horário' : 'Editar horário'),
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.schedule, size: 32),
          title: Text(
            horaTexto(_minuto),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          subtitle: const Text('Toque para mudar a hora'),
          onTap: _escolherHora,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Expanded(child: Text('Unidades por dose')),
            IconButton(
              iconSize: 36,
              tooltip: 'Menos',
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: _unidades > 1
                  ? () => setState(() => _unidades--)
                  : null,
            ),
            Text(
              '$_unidades',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            IconButton(
              iconSize: 36,
              tooltip: 'Mais',
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () => setState(() => _unidades++),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text('Dias da semana'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < 7; i++)
              FilterChip(
                label: Text(diasCurtos[i]),
                selected: _mascara & (1 << i) != 0,
                onSelected: (v) => setState(
                  () =>
                      _mascara = v ? _mascara | (1 << i) : _mascara & ~(1 << i),
                ),
              ),
          ],
        ),
        if (_mascara == 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Escolha pelo menos um dia',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: _mascara == 0 ? null : _salvar,
          child: const Text('Salvar'),
        ),
      ),
    ),
  );
}
