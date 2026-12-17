import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/doses.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../core/widgets.dart';

class _Item {
  _Item(this.original, this.minuto, this.unidades, this.mascara);
  _Item.de(Horario h)
    : this(h, h.minutoDoDia, h.unidadesPorDose, h.diasSemanaMascara);
  final Horario? original;
  int minuto;
  int unidades;
  int mascara;
}

class HorariosPage extends StatefulWidget {
  const HorariosPage({super.key, required this.remedio});
  final Remedio remedio;

  @override
  State<HorariosPage> createState() => _HorariosPageState();
}

class _HorariosPageState extends State<HorariosPage> {
  List<_Item>? _itens;
  final _removidos = <Horario>[];
  bool _carregou = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_carregou) return;
    _carregou = true;
    final banco = BancoScope.of(context);
    (banco.select(banco.horarios)
          ..where((t) => t.remedioId.equals(widget.remedio.id) & t.ativo)
          ..orderBy([(t) => OrderingTerm.asc(t.minutoDoDia)]))
        .get()
        .then((l) {
          if (!mounted) return;
          setState(() => _itens = [for (final h in l) _Item.de(h)]);
        });
  }

  Future<int?> _hora(int inicial) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: inicial ~/ 60, minute: inicial % 60),
    );
    return t == null ? null : t.hour * 60 + t.minute;
  }

  Future<void> _adicionar() async {
    final m = await _hora(8 * 60);
    if (m != null) setState(() => _itens!.add(_Item(null, m, 1, 127)));
  }

  Future<void> _remover(_Item i) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Apagar o horário das ${horaTexto(i.minuto)}?'),
        actions: [
          TextButton(
            style: botaoDeDialogo,
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: botaoDeDialogo.copyWith(
              foregroundColor: WidgetStatePropertyAll(
                Theme.of(c).colorScheme.error,
              ),
            ),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Apagar'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() {
      _itens!.remove(i);
      if (i.original != null) _removidos.add(i.original!);
    });
  }

  Future<void> _salvar() async {
    final banco = BancoScope.of(context);
    for (final h in _removidos) {
      await (banco.update(banco.horarios)..where((t) => t.id.equals(h.id)))
          .write(const HorariosCompanion(ativo: Value(false)));
    }
    for (final i in _itens!) {
      final c = HorariosCompanion(
        remedioId: Value(widget.remedio.id),
        minutoDoDia: Value(i.minuto),
        unidadesPorDose: Value(i.unidades),
        diasSemanaMascara: Value(i.mascara),
      );
      if (i.original == null) {
        await banco.into(banco.horarios).insert(c);
      } else {
        await banco.salvarHorario(i.original!, c);
      }
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final sm = tema.textTheme.bodyMedium?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
    );
    final itens = _itens;
    return Scaffold(
      appBar: AppBar(title: const Text('Horários')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              widget.remedio.nome,
              style: tema.textTheme.titleSmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (itens != null)
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  for (final i in itens) _card(i, tema, sm),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Adicionar horário'),
                    onPressed: _adicionar,
                  ),
                  Text(
                    'Ao salvar, a data de recompra é recalculada.',
                    style: sm,
                  ),
                ].separados(),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: itens == null || itens.any((i) => i.mascara == 0)
                ? null
                : _salvar,
            child: const Text('Salvar'),
          ),
        ),
      ),
    );
  }

  Widget _card(_Item i, ThemeData tema, TextStyle? sm) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final m = await _hora(i.minuto);
                    if (m != null) setState(() => i.minuto = m);
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: kMinInteractiveDimension,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        horaTexto(i.minuto),
                        style: tema.textTheme.headlineMedium,
                      ),
                    ),
                  ),
                ),
              ),
              Flexible(child: Text(diasTexto(i.mascara), style: sm)),
              IconButton(
                tooltip: 'Apagar horário',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _remover(i),
              ),
            ],
          ),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: Text(
                  'Unidades por dose',
                  style: tema.textTheme.bodyLarge,
                ),
              ),
              IconButton(
                tooltip: 'Menos',
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: i.unidades > 1
                    ? () => setState(() => i.unidades--)
                    : null,
              ),
              Text('${i.unidades}', style: tema.textTheme.headlineSmall),
              IconButton(
                tooltip: 'Mais',
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => setState(() => i.unidades++),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var d = 0; d < 7; d++)
                FilterChip(
                  label: Text(diasCurtos[d]),
                  selected: i.mascara & (1 << d) != 0,
                  onSelected: (v) => setState(
                    () => i.mascara = v
                        ? i.mascara | (1 << d)
                        : i.mascara & ~(1 << d),
                  ),
                ),
            ],
          ),
          if (i.mascara == 0)
            Text(
              'Escolha pelo menos um dia',
              style: tema.textTheme.bodyMedium?.copyWith(
                color: tema.colorScheme.error,
              ),
            ),
        ],
      ),
    ),
  );
}
