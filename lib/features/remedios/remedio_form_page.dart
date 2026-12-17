import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/tema.dart';
import '../../core/widgets.dart';
import 'horarios_page.dart';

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
      final novo = await banco.into(banco.remedios).insertReturning(c);
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => HorariosPage(remedio: novo)),
        );
      }
      return;
    }
    await (banco.update(
      banco.remedios,
    )..where((t) => t.id.equals(r.id))).write(c);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _apagar(Remedio r) async {
    final banco = BancoScope.of(context);
    final erro = Theme.of(context).colorScheme.error;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Apagar ${r.nome}?'),
        content: const Text(
          'Os horários e o histórico deste remédio também serão apagados.',
        ),
        actions: [
          TextButton(
            style: botaoDeDialogo,
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: botaoDeDialogo.copyWith(
              foregroundColor: WidgetStatePropertyAll(erro),
            ),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Apagar'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await (banco.delete(banco.remedios)..where((t) => t.id.equals(r.id))).go();
    if (mounted) Navigator.of(context).popUntil((rota) => rota.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final r = widget.remedio;
    return Scaffold(
      appBar: AppBar(
        title: Text(r == null ? 'Novo remédio' : 'Editar remédio'),
      ),
      body: Form(
        key: _chave,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: [
            if (r == null)
              OutlinedButton.icon(
                style: botaoContornoAlto,
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Ler código da caixa'),
                onPressed: null,
              ),
            TextFormField(
              controller: _nome,
              decoration: const InputDecoration(labelText: 'Nome'),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Digite o nome' : null,
            ),
            TextFormField(
              controller: _dosagem,
              decoration: const InputDecoration(labelText: 'Dosagem'),
            ),
            TextFormField(
              controller: _forma,
              decoration: const InputDecoration(labelText: 'Forma'),
              textCapitalization: TextCapitalization.sentences,
            ),
            Row(
              spacing: 12,
              children: [
                const FotoRemedio(icone: Icons.photo_camera_outlined),
                Expanded(
                  child: Text(
                    'Foto da caixa (opcional)',
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            if (r != null)
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: tema.colorScheme.error,
                ),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Apagar remédio'),
                onPressed: () => _apagar(r),
              ),
          ].separados(),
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
}
