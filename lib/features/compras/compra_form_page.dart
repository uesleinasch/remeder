import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/doses.dart';
import '../../core/formato.dart';
import '../../core/widgets.dart';

class CompraFormPage extends StatefulWidget {
  const CompraFormPage({super.key, this.remedioId, this.compra});
  final int? remedioId;
  final Compra? compra;

  @override
  State<CompraFormPage> createState() => _CompraFormPageState();
}

class _CompraFormPageState extends State<CompraFormPage> {
  final _chave = GlobalKey<FormState>();
  late final _qtd = TextEditingController(
    text: widget.compra?.quantidade.toString(),
  );
  late final _valor = TextEditingController(
    text: switch (widget.compra?.valorCentavos) {
      final c? => moeda(c).replaceAll(RegExp(r'[^\d,.]'), ''),
      null => null,
    },
  );
  late final _dataTexto = TextEditingController(text: dataBr(_data));
  late int? _remedioId = widget.compra?.remedioId ?? widget.remedioId;
  late DateTime _data = widget.compra?.data ?? relogio();

  @override
  void dispose() {
    _qtd.dispose();
    _valor.dispose();
    _dataTexto.dispose();
    super.dispose();
  }

  Future<void> _escolherData() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2000),
      lastDate: relogio(),
    );
    if (d == null) return;
    _data = d;
    _dataTexto.text = dataBr(d);
  }

  bool _salvando = false;

  Future<void> _salvar() async {
    if (_salvando || !_chave.currentState!.validate()) return;
    _salvando = true;
    final banco = BancoScope.of(context);
    final c = ComprasCompanion(
      remedioId: Value(_remedioId!),
      quantidade: Value(int.parse(_qtd.text.trim())),
      valorCentavos: Value(centavosDe(_valor.text)),
      data: Value(_data),
    );
    final compra = widget.compra;
    if (compra == null) {
      await banco.into(banco.compras).insert(c);
    } else {
      await (banco.update(
        banco.compras,
      )..where((t) => t.id.equals(compra.id))).write(c);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _apagar(Compra compra) async {
    final banco = BancoScope.of(context);
    final ok = await confirmarApagar(
      context,
      titulo: 'Apagar a compra de ${dataBr(compra.data).substring(0, 5)}?',
      texto: 'O estoque e o gasto do mês diminuem.',
    );
    if (!ok) return;
    await (banco.delete(
      banco.compras,
    )..where((t) => t.id.equals(compra.id))).go();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final banco = BancoScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.compra == null ? 'Registrar compra' : 'Editar compra',
        ),
      ),
      body: Form(
        key: _chave,
        child: StreamBuilder<List<Remedio>>(
          stream: banco.select(banco.remedios).watch(),
          builder: (context, snap) {
            final remedios = snap.data ?? const <Remedio>[];
            final forma = remedios
                .where((r) => r.id == _remedioId)
                .firstOrNull
                ?.forma;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                DropdownButtonFormField<int>(
                  initialValue: _remedioId,
                  isExpanded: true,
                  itemHeight: null,
                  selectedItemBuilder: (_) => [
                    for (final r in remedios)
                      Text(
                        r.nome,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                  style: Theme.of(context).textTheme.bodyLarge,
                  decoration: const InputDecoration(labelText: 'Remédio'),
                  items: [
                    for (final r in remedios)
                      DropdownMenuItem(value: r.id, child: Text(r.nome)),
                  ],
                  onChanged: (v) => setState(() => _remedioId = v),
                  validator: (v) => v == null ? 'Escolha o remédio' : null,
                ).campo,
                TextFormField(
                  controller: _qtd,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Quantidade (${formaPlural(forma)})',
                  ),
                  validator: (v) => (int.tryParse(v?.trim() ?? '') ?? 0) > 0
                      ? null
                      : 'Digite a quantidade',
                ).campo,
                TextFormField(
                  controller: _valor,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Valor pago',
                    prefixText: r'R$ ',
                  ),
                  validator: (v) =>
                      (v?.trim() ?? '').isNotEmpty && centavosDe(v!) == null
                      ? 'Valor inválido'
                      : null,
                ).campo,
                TextFormField(
                  controller: _dataTexto,
                  readOnly: true,
                  decoration: const InputDecoration(labelText: 'Data'),
                  onTap: _escolherData,
                ).campo,
                if (widget.compra case final compra?)
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Apagar compra'),
                    onPressed: () => _apagar(compra),
                  ),
              ].separados(),
            );
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _salvar,
            child: const Text('Salvar compra'),
          ),
        ),
      ),
    );
  }
}
