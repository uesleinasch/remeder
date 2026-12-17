import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';

class RemedioFormPage extends StatefulWidget {
  const RemedioFormPage({super.key, this.remedio});
  final Remedio? remedio;

  @override
  State<RemedioFormPage> createState() => _RemedioFormPageState();
}

class _RemedioFormPageState extends State<RemedioFormPage> {
  final _chave = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.remedio?.nome);
  late final _dosagem = TextEditingController(text: widget.remedio?.dosagem);
  late final _forma = TextEditingController(text: widget.remedio?.forma);

  @override
  void dispose() {
    _nome.dispose();
    _dosagem.dispose();
    _forma.dispose();
    super.dispose();
  }

  String? _nulo(String s) => s.trim().isEmpty ? null : s.trim();

  Future<void> _salvar() async {
    if (!_chave.currentState!.validate()) return;
    final banco = BancoScope.of(context);
    final c = RemediosCompanion(
      nome: Value(_nome.text.trim()),
      dosagem: Value(_nulo(_dosagem.text)),
      forma: Value(_nulo(_forma.text)),
    );
    final r = widget.remedio;
    if (r == null) {
      await banco.into(banco.remedios).insert(c);
    } else {
      await (banco.update(
        banco.remedios,
      )..where((t) => t.id.equals(r.id))).write(c);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.remedio == null ? 'Novo remédio' : 'Editar remédio'),
    ),
    body: Form(
      key: _chave,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _nome,
            decoration: const InputDecoration(
              labelText: 'Nome',
              border: OutlineInputBorder(),
            ),
            textCapitalization: TextCapitalization.sentences,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Digite o nome' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _dosagem,
            decoration: const InputDecoration(
              labelText: 'Dosagem',
              helperText: 'Ex.: 50 mg',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _forma,
            decoration: const InputDecoration(
              labelText: 'Forma',
              helperText: 'Ex.: Comprimido',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(onPressed: _salvar, child: const Text('Salvar')),
      ),
    ),
  );
}
