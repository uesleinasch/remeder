import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/doses.dart';
import '../../core/formato.dart';
import '../../core/viagem.dart';
import '../../core/widgets.dart';
import 'viagem_detalhe_page.dart';

String nomeDaViagem(Viagem v) => v.destino ?? 'Viagem sem destino';

String periodoDaViagem(Viagem v) {
  final dias = diasDeViagem(v);
  return '${diaMes(v.ida)} a ${diaMes(v.volta)} · '
      '${dias == 1 ? '1 dia' : '$dias dias'}';
}

class ViagemPage extends StatefulWidget {
  const ViagemPage({super.key, this.viagemId});
  final int? viagemId;

  @override
  State<ViagemPage> createState() => _ViagemPageState();
}

class _ViagemPageState extends State<ViagemPage> {
  final _destino = TextEditingController();
  final _anotacoes = TextEditingController();
  final _idaTexto = TextEditingController();
  final _voltaTexto = TextEditingController();
  DateTime? _ida;
  DateTime? _volta;
  Viagem? _salva;

  bool get _editando => widget.viagemId != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ida != null) return;
    final hoje = relogio();
    _datas(
      DateTime(hoje.year, hoje.month, hoje.day + 1),
      DateTime(hoje.year, hoje.month, hoje.day + 7),
    );
    if (widget.viagemId case final id?) {
      BancoScope.of(context).viagem(id).then((v) {
        if (v == null || !mounted) return;
        _salva = v;
        _destino.text = v.destino ?? '';
        _anotacoes.text = v.anotacoes ?? '';
        setState(() => _datas(v.ida, v.volta));
      });
    }
  }

  void _datas(DateTime ida, DateTime volta) {
    _ida = ida;
    _volta = diasEntre(ida, volta) < 0 ? ida : volta;
    _idaTexto.text = dataBr(_ida!);
    _voltaTexto.text = dataBr(_volta!);
  }

  @override
  void dispose() {
    _destino.dispose();
    _anotacoes.dispose();
    _idaTexto.dispose();
    _voltaTexto.dispose();
    super.dispose();
  }

  Future<void> _escolher({required bool ida}) async {
    final hoje = relogio();
    final d = await showDatePicker(
      context: context,
      initialDate: ida ? _ida! : _volta!,
      firstDate: ida ? DateTime(hoje.year - 5) : _ida!,
      lastDate: DateTime(hoje.year + 2),
    );
    if (d == null) return;
    setState(() => ida ? _datas(d, _volta!) : _datas(_ida!, d));
  }

  String? _texto(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _salvar() async {
    final id = await BancoScope.of(context).salvarViagem(
      id: widget.viagemId,
      destino: _texto(_destino),
      ida: _ida!,
      volta: _volta!,
      anotacoes: _texto(_anotacoes),
    );
    if (!mounted) return;
    if (_editando) {
      Navigator.of(context).pop();
    } else {
      await Navigator.of(context).pushReplacement(rotaDeViagem(id));
    }
  }

  Future<void> _apagar() async {
    final banco = BancoScope.of(context);
    final destino = _salva?.destino;
    final ok = await dialogoPadrao(
      context,
      titulo: destino == null
          ? 'Apagar esta viagem?'
          : 'Apagar a viagem para $destino?',
      texto: 'A lista da mala e as anotações também serão apagadas.',
      acao: 'Apagar',
      perigo: true,
    );
    if (!ok || !mounted) return;
    await banco.apagarViagem(widget.viagemId!);
    if (!mounted) return;
    Navigator.of(context)
      ..pop()
      ..pop();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final dias = diasEntre(_ida!, _volta!) + 1;
    final diasTexto = dias == 1 ? '1 dia' : '$dias dias';
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar viagem' : 'Planejar viagem'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        children: [
          CampoRotulado(
            rotulo: 'Destino (opcional)',
            child: TextFormField(
              controller: _destino,
              textCapitalization: TextCapitalization.words,
            ),
          ),
          CampoRotulado(
            rotulo: 'Ida',
            child: TextFormField(
              controller: _idaTexto,
              readOnly: true,
              onTap: () => _escolher(ida: true),
            ),
          ),
          CampoRotulado(
            rotulo: 'Volta',
            child: TextFormField(
              controller: _voltaTexto,
              readOnly: true,
              onTap: () => _escolher(ida: false),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      const Icon(Icons.event_outlined),
                      Expanded(
                        child: Text(
                          '$diasTexto de viagem',
                          style: tema.textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Levar doses de $diasTexto + $margemDeViagem dias de margem.',
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          CampoRotulado(
            rotulo: 'Anotações (opcional)',
            child: TextFormField(
              controller: _anotacoes,
              decoration: const InputDecoration(
                constraints: BoxConstraints(minHeight: 104),
              ),
              minLines: 3,
              maxLines: null,
              textCapitalization: TextCapitalization.sentences,
            ),
          ),
          if (_editando)
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: tema.colorScheme.error,
              ),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Apagar viagem'),
              onPressed: _apagar,
            ),
        ].separados(16),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _salvar,
            child: const Text('Salvar viagem'),
          ),
        ),
      ),
    );
  }
}

class CardProximaViagem extends StatelessWidget {
  const CardProximaViagem({super.key, required this.viagem});
  final Viagem viagem;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final v = viagem;
    final faltam = diasEntre(relogio(), v.ida);
    final datas = '${diaMes(v.ida)} a ${diaMes(v.volta)}';
    final quando = switch (faltam) {
      < 0 => 'Em viagem até ${diaMes(v.volta)}',
      0 => 'Ida hoje · $datas',
      1 => 'Ida amanhã · $datas',
      _ => 'Ida em $faltam dias · $datas',
    };
    return Card(
      color: tema.colorScheme.secondaryContainer,
      child: InkWell(
        customBorder: tema.cardTheme.shape,
        onTap: () => Navigator.of(context).push(rotaDeViagem(v.id)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: LinhaAdaptavel(
            inicio: const Icon(Icons.luggage_outlined),
            meio: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  v.destino == null ? 'Viagem' : 'Viagem para ${v.destino}',
                  style: tema.textTheme.titleMedium,
                ),
                Text(
                  quando,
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            fim: const Icon(Icons.chevron_right),
          ),
        ),
      ),
    );
  }
}
