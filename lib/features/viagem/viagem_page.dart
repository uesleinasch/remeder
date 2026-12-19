import 'package:flutter/material.dart';

import '../../core/banco_scope.dart';
import '../../core/doses.dart';
import '../../core/formato.dart';
import '../../core/viagem.dart';
import '../../core/widgets.dart';
import 'mala_page.dart';

void abrirViagem(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const ViagemPage()));

class ViagemPage extends StatefulWidget {
  const ViagemPage({super.key});

  @override
  State<ViagemPage> createState() => _ViagemPageState();
}

class _ViagemPageState extends State<ViagemPage> {
  final _destino = TextEditingController();
  final _idaTexto = TextEditingController();
  final _voltaTexto = TextEditingController();
  DateTime? _ida;
  DateTime? _volta;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ida != null) return;
    final hoje = relogio();
    _datas(
      DateTime(hoje.year, hoje.month, hoje.day + 1),
      DateTime(hoje.year, hoje.month, hoje.day + 7),
    );
    BancoScope.of(context).viagem().then((v) {
      if (v == null || !mounted) return;
      _destino.text = v.destino ?? '';
      setState(() => _datas(v.ida, v.volta));
    });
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
    _idaTexto.dispose();
    _voltaTexto.dispose();
    super.dispose();
  }

  Future<void> _escolher({required bool ida}) async {
    final hoje = relogio();
    final primeiro = ida ? DateTime(hoje.year, hoje.month, hoje.day) : _ida!;
    final d = await showDatePicker(
      context: context,
      initialDate: ida ? _ida! : _volta!,
      firstDate: primeiro,
      lastDate: DateTime(hoje.year + 2),
    );
    if (d == null) return;
    setState(() => ida ? _datas(d, _volta!) : _datas(_ida!, d));
  }

  Future<void> _verMala() async {
    final destino = _destino.text.trim();
    await BancoScope.of(context).salvarViagem(
      destino: destino.isEmpty ? null : destino,
      ida: _ida!,
      volta: _volta!,
    );
    if (!mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const MalaPage()));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final dias = diasEntre(_ida!, _volta!) + 1;
    final diasTexto = dias == 1 ? '1 dia' : '$dias dias';
    return Scaffold(
      appBar: AppBar(title: const Text('Planejar viagem')),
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
        ].separados(16),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _verMala,
            child: const Text('Ver lista da mala'),
          ),
        ),
      ),
    );
  }
}

class CardViajando extends StatelessWidget {
  const CardViajando({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      color: tema.colorScheme.secondaryContainer,
      child: InkWell(
        customBorder: tema.cardTheme.shape,
        onTap: () => abrirViagem(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: LinhaAdaptavel(
            espaco: 16,
            inicio: const Icon(Icons.luggage_outlined),
            meio: Text('Viajando?', style: tema.textTheme.titleMedium),
            fim: Text(
              'Planejar',
              style: tema.textTheme.titleMedium?.copyWith(
                color: tema.colorScheme.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
