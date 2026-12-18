import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/doses.dart';
import '../../core/formato.dart';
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
    final ok = await dialogoPadrao(
      context,
      acao: 'Apagar',
      perigo: true,
      titulo: 'Apagar o horário das ${horaTexto(i.minuto)}?',
    );
    if (!ok) return;
    setState(() {
      _itens!.remove(i);
      if (i.original != null) _removidos.add(i.original!);
    });
  }

  bool _salvando = false;

  Future<void> _salvar() async {
    if (_salvando) return;
    _salvando = true;
    final banco = BancoScope.of(context);
    final livres = [..._removidos];
    for (final i in _itens!) {
      final c = HorariosCompanion(
        remedioId: Value(widget.remedio.id),
        minutoDoDia: Value(i.minuto),
        unidadesPorDose: Value(i.unidades),
        diasSemanaMascara: Value(i.mascara),
      );
      final antigo =
          i.original ??
          livres.where((h) => h.minutoDoDia == i.minuto).firstOrNull;
      livres.remove(antigo);
      if (antigo == null) {
        await banco.into(banco.horarios).insert(c);
      } else {
        await banco.salvarHorario(antigo, c);
      }
    }
    for (final h in livres) {
      await (banco.update(banco.horarios)..where((t) => t.id.equals(h.id)))
          .write(const HorariosCompanion(ativo: Value(false)));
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
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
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
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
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
                ].separados(24),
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

  Widget _card(_Item i, ThemeData tema, TextStyle? sm) {
    final grande = textoGrande(context);
    final unidades = Text('Unidades por dose', style: tema.textTheme.bodyLarge);
    final contador = [
      IconButton(
        tooltip: 'Menos',
        icon: const Icon(Icons.remove_circle_outline),
        onPressed: i.unidades > 1 ? () => setState(() => i.unidades--) : null,
      ),
      ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 56),
        child: Text(
          '${i.unidades}',
          textAlign: TextAlign.center,
          style: tema.textTheme.headlineSmall,
        ),
      ),
      IconButton(
        tooltip: 'Mais',
        icon: const Icon(Icons.add_circle_outline),
        onPressed: () => setState(() => i.unidades++),
      ),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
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
                IconButton(
                  tooltip: 'Apagar horário',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _remover(i),
                ),
              ],
            ),
            if (grande) ...[
              unidades,
              Row(spacing: 12, children: contador),
            ] else
              Row(
                spacing: 12,
                children: [
                  Expanded(child: unidades),
                  ...contador,
                ],
              ),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                for (var d = 0; d < 7; d++)
                  _ChipDia(
                    texto: diasCurtos[d],
                    marcado: i.mascara & (1 << d) != 0,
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
}

class _ChipDia extends StatelessWidget {
  const _ChipDia({
    required this.texto,
    required this.marcado,
    required this.onSelected,
  });
  final String texto;
  final bool marcado;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return FilterChip(
      label: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 20),
        child: Text(texto, textAlign: TextAlign.center),
      ),
      labelStyle: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontWeight: marcado ? FontWeight.w700 : FontWeight.w500,
        color: marcado ? c.onPrimaryContainer : c.onSurfaceVariant,
      ),
      selected: marcado,
      onSelected: onSelected,
      showCheckmark: false,
      selectedColor: c.primaryContainer,
      backgroundColor: Colors.transparent,
      side: marcado ? BorderSide.none : BorderSide(color: c.outline, width: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: EdgeInsets.zero,
      labelPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    );
  }
}
