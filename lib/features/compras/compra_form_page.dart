import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/formato.dart';

class CompraFormPage extends StatefulWidget {
  const CompraFormPage({super.key, this.remedioId});
  final int? remedioId;

  @override
  State<CompraFormPage> createState() => _CompraFormPageState();
}

class _CompraFormPageState extends State<CompraFormPage> {
  final _chave = GlobalKey<FormState>();
  final _qtd = TextEditingController();
  final _valor = TextEditingController();
  late int? _remedioId = widget.remedioId;
  DateTime _data = DateTime.now();

  @override
  void dispose() {
    _qtd.dispose();
    _valor.dispose();
    super.dispose();
  }

  Future<void> _escolherData() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => _data = d);
  }

  Future<void> _salvar() async {
    if (!_chave.currentState!.validate()) return;
    final banco = BancoScope.of(context);
    await banco
        .into(banco.compras)
        .insert(
          ComprasCompanion(
            remedioId: Value(_remedioId!),
            quantidade: Value(int.parse(_qtd.text.trim())),
            valorCentavos: Value(centavosDe(_valor.text)),
            data: Value(_data),
          ),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final banco = BancoScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar compra')),
      body: Form(
        key: _chave,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            StreamBuilder<List<Remedio>>(
              stream: banco.select(banco.remedios).watch(),
              builder: (context, snap) => DropdownButtonFormField<int>(
                initialValue: _remedioId,
                decoration: const InputDecoration(
                  labelText: 'Remédio',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final r in snap.data ?? const <Remedio>[])
                    DropdownMenuItem(value: r.id, child: Text(r.nome)),
                ],
                onChanged: widget.remedioId == null
                    ? (v) => setState(() => _remedioId = v)
                    : null,
                validator: (v) => v == null ? 'Escolha o remédio' : null,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _qtd,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantidade',
                helperText: 'Unidades na caixa',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (int.tryParse(v?.trim() ?? '') ?? 0) > 0
                  ? null
                  : 'Digite a quantidade',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _valor,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Valor pago',
                helperText: 'Opcional. Ex.: 24,90',
                prefixText: r'R$ ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event),
              title: Text(dataBr(_data)),
              subtitle: const Text('Data da compra'),
              onTap: _escolherData,
            ),
          ],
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
