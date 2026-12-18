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
    final ok = await dialogoPadrao(
      context,
      acao: 'Apagar',
      perigo: true,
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
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              children: [
                CampoRotulado(
                  rotulo: 'Remédio',
                  child: DropdownButtonFormField<int>(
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
                    // O dropdown mede no mínimo 24 por dentro: 15,125 em cima e embaixo põe o texto a 16
                    // da borda e fecha os 54,25 do quadro. A seta de 28 vai a 14 do topo e a 10 da direita
                    // (o InputDecorator não deixa menos de 12 de padding no fim).
                    icon: SizedBox(
                      width: 28,
                      height: 24,
                      child: OverflowBox(
                        maxHeight: 28,
                        alignment: Alignment.topCenter,
                        child: Transform.translate(
                          offset: const Offset(2, -1.125),
                          child: const Icon(Icons.arrow_drop_down, size: 28),
                        ),
                      ),
                    ),
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.fromLTRB(
                        10,
                        15.125,
                        10,
                        15.125,
                      ),
                    ),
                    items: [
                      for (final r in remedios)
                        DropdownMenuItem(value: r.id, child: Text(r.nome)),
                    ],
                    onChanged: (v) => setState(() => _remedioId = v),
                    validator: (v) => v == null ? 'Escolha o remédio' : null,
                  ),
                ),
                CampoRotulado(
                  rotulo: 'Quantidade (${formaPlural(forma)})',
                  child: TextFormField(
                    controller: _qtd,
                    keyboardType: TextInputType.number,
                    validator: (v) => (int.tryParse(v?.trim() ?? '') ?? 0) > 0
                        ? null
                        : 'Digite a quantidade',
                  ),
                ),
                CampoRotulado(
                  rotulo: 'Valor pago',
                  child: TextFormField(
                    controller: _valor,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(prefixText: r'R$ '),
                    validator: (v) =>
                        (v?.trim() ?? '').isNotEmpty && centavosDe(v!) == null
                        ? 'Valor inválido'
                        : null,
                  ),
                ),
                CampoRotulado(
                  rotulo: 'Data',
                  child: TextFormField(
                    controller: _dataTexto,
                    readOnly: true,
                    onTap: _escolherData,
                  ),
                ),
                if (widget.compra case final compra?)
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Apagar compra'),
                    onPressed: () => _apagar(compra),
                  ),
              ].separados(16),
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
