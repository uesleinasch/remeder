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
  double unidades;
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
  late final _tipo = widget.remedio.tipoRemedio;
  late final _podePartir = widget.remedio.podePartir;
  double get _passo => _tipo.passo(podePartir: _podePartir);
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
    if (m == null) return;
    final rapidas = _tipo.dosesRapidas(podePartir: _podePartir);
    setState(
      () => _itens!.add(
        _Item(null, m, rapidas.contains(1) ? 1 : rapidas[1], 127),
      ),
    );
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
              '${widget.remedio.nome} · ${_tipo.descricao(podePartir: _podePartir)}',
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
    // O chip de 40 fica centrado num alvo de toque de 48: os espaços em volta dos chips
    // descontam esses 4 para o visível ficar no 16/8 do quadro.
    return Card(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, i.mascara == 0 ? 16 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
            const SizedBox(height: 16),
            LinhaContador(
              rotulo: 'Dose',
              contador: Contador(
                valor: doseTexto(i.unidades, _tipo),
                onMenos: i.unidades > _passo
                    ? () => setState(() => i.unidades -= _passo)
                    : null,
                onMais: () => setState(() => i.unidades += _passo),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                for (final q in _tipo.dosesRapidas(podePartir: _podePartir))
                  _ChipDia(
                    texto: doseTexto(q, _tipo),
                    marcado: i.unidades == q,
                    onSelected: (_) => setState(() => i.unidades = q),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Dias da semana', style: sm),
            const SizedBox(height: 4),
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
            if (i.mascara == 0) ...[
              const SizedBox(height: 12),
              Text(
                'Escolha pelo menos um dia',
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: tema.colorScheme.error,
                ),
              ),
            ],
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
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
      side: BorderSide(
        color: marcado ? c.primaryContainer : c.outline,
        width: 2,
      ),
    );
    return Semantics(
      button: true,
      selected: marcado,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelected(!marcado),
        child: SizedBox(
          height: 48,
          child: Center(
            widthFactor: 1,
            child: Material(
              color: marcado ? c.primaryContainer : Colors.transparent,
              shape: forma,
              child: InkWell(
                customBorder: forma,
                onTap: () => onSelected(!marcado),
                child: Container(
                  height: 40,
                  constraints: const BoxConstraints(minWidth: 48),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      texto,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: marcado ? FontWeight.w700 : FontWeight.w500,
                        color: marcado
                            ? c.onPrimaryContainer
                            : c.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
