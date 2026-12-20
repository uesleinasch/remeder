import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/doses.dart';
import '../../core/extras.dart';
import '../../core/formato.dart';
import '../../core/widgets.dart';

const _motivos = ['Dor', 'Febre', 'Crise', 'Outro'];

Future<void> abrirDoseExtra(
  BuildContext context,
  List<Remedio> remedios,
) async {
  final banco = BancoScope.of(context);
  final registrado = await showModalBottomSheet<(Remedio, int)>(
    context: context,
    isScrollControlled: true,
    barrierColor: Colors.black.withValues(alpha: 0.32),
    showDragHandle: false,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => BancoScope(
      banco: banco,
      child: _FolhaDoseExtra(remedios: remedios),
    ),
  );
  if (registrado == null || !context.mounted) return;
  final (r, id) = registrado;
  avisarComDesfazer(
    context,
    'Dose extra de ${r.nome} registrada',
    () => banco.desfazerExtra(id),
  );
}

class _FolhaDoseExtra extends StatefulWidget {
  const _FolhaDoseExtra({required this.remedios});
  final List<Remedio> remedios;

  @override
  State<_FolhaDoseExtra> createState() => _FolhaDoseExtraState();
}

class _FolhaDoseExtraState extends State<_FolhaDoseExtra> {
  late Remedio _r = widget.remedios.first;
  late double _quantidade = _r.doseSeNecessario;
  DateTime? _hora;
  String? _motivo;

  double get _passo => _r.tipoRemedio.passo(podePartir: _r.podePartir);

  Future<void> _escolherHora() async {
    final agora = relogio();
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_hora ?? agora),
    );
    if (t == null) return;
    setState(
      () => _hora = DateTime(
        agora.year,
        agora.month,
        agora.day,
        t.hour,
        t.minute,
      ),
    );
  }

  Future<void> _registrar(ExtrasHoje hoje) async {
    final banco = BancoScope.of(context);
    final quando = _hora ?? relogio();
    final aviso = avisoExtra(_r, hoje, quando);
    if (aviso != null) {
      final ok = await dialogoPadrao(
        context,
        titulo: switch (aviso) {
          AvisoExtra.intervalo => 'Ainda não deu ${_r.intervaloMinHoras} horas',
          AvisoExtra.maximo =>
            'Já tomou ${hoje.quantas} de ${_r.maxPorDia} hoje',
        },
        texto: switch (aviso) {
          AvisoExtra.intervalo =>
            'A última dose foi às ${horaDe(hoje.ultima!)}. A próxima pode ser às '
                '${horaDe(hoje.ultima!.add(Duration(hours: _r.intervaloMinHoras!)))}.\n'
                'Se precisa agora, fale com seu médico.',
          AvisoExtra.maximo =>
            'Passar do máximo da receita pode fazer mal.\n'
                'Se precisa agora, fale com seu médico.',
        },
        acao: 'Registrar',
        perigo: true,
        veu: false,
      );
      if (!ok) return;
    }
    final id = await banco.registrarExtra(_r.id, _quantidade, quando, _motivo);
    if (mounted) Navigator.of(context).pop((_r, id));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final rotulo = tema.textTheme.bodyMedium?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
    );
    final tipo = _r.tipoRemedio;
    return StreamBuilder<ExtrasHoje>(
      stream: BancoScope.of(context).watchExtrasHoje(_r.id),
      builder: (context, snap) {
        final hoje = snap.data ?? const ExtrasHoje(0, null);
        final proxima = hoje.ultima == null || _r.intervaloMinHoras == null
            ? null
            : hoje.ultima!.add(Duration(hours: _r.intervaloMinHoras!));
        final info = [
          [
            'Hoje: ${hoje.quantas}${_r.maxPorDia == null ? '' : ' de ${_r.maxPorDia}'}',
            if (hoje.ultima != null) 'última às ${horaDe(hoje.ultima!)}',
          ].join(' · '),
          if (proxima != null && proxima.isAfter(relogio()))
            'Pode tomar a partir das ${horaDe(proxima)}',
        ].join('\n');
        return SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              24,
              12,
              24,
              20 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 32,
                    height: 4,
                    decoration: BoxDecoration(
                      color: tema.colorScheme.outline,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ...[
                  Text(
                    widget.remedios.length == 1
                        ? 'Dose extra de ${_r.nome}'
                        : 'Dose extra',
                    style: tema.textTheme.titleLarge,
                  ),
                  if (widget.remedios.length > 1)
                    ListaSuspensa<int>(
                      rotulo: 'Remédio',
                      fundo: tema.colorScheme.surfaceContainer,
                      valor: _r.id,
                      itens: {for (final r in widget.remedios) r.id: r.nome},
                      onChanged: (id) => setState(() {
                        _r = widget.remedios.firstWhere((r) => r.id == id);
                        _quantidade = _r.doseSeNecessario;
                      }),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: tema.colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      info,
                      style: tema.textTheme.titleSmall?.copyWith(
                        color: tema.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  _Grupo(
                    rotulo: 'Quantidade',
                    estilo: rotulo,
                    child: Center(
                      child: Contador(
                        valor: doseTexto(_quantidade, tipo),
                        unidade: _quantidade > 0 && _quantidade <= 1
                            ? tipo.singular
                            : tipo.plural,
                        espaco: 16,
                        larguraValor: 72,
                        onMenos: _quantidade > _passo
                            ? () => setState(() => _quantidade -= _passo)
                            : null,
                        onMais: () => setState(() => _quantidade += _passo),
                      ),
                    ),
                  ),
                  CampoRotulado(
                    rotulo: 'Hora',
                    fundo: tema.colorScheme.surfaceContainer,
                    child: TextFormField(
                      key: ValueKey(_hora),
                      initialValue: _hora == null
                          ? 'Agora, ${horaDe(relogio())}'
                          : 'Hoje, ${horaDe(_hora!)}',
                      readOnly: true,
                      onTap: _escolherHora,
                    ),
                  ),
                  // Chip de 40 num alvo de 48: o rótulo fica a 4, os botões sobem 4 e o padding de baixo é 20.
                  _Grupo(
                    rotulo: 'Motivo (opcional)',
                    estilo: rotulo,
                    espaco: 4,
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        for (final m in _motivos)
                          ChipEscolha(
                            texto: m,
                            marcado: _motivo == m,
                            onSelected: (v) =>
                                setState(() => _motivo = v ? m : null),
                          ),
                      ],
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -4),
                    child: LinhaDeAcoes([
                      OutlinedButton(
                        style: botaoDeAcao(tema),
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancelar'),
                      ),
                      FilledButton(
                        style: botaoDeAcao(tema),
                        onPressed: () => _registrar(hoje),
                        child: const Text('Registrar'),
                      ),
                    ]),
                  ),
                ].separados(16),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Grupo extends StatelessWidget {
  const _Grupo({
    required this.rotulo,
    required this.estilo,
    required this.child,
    this.espaco = 8,
  });
  final String rotulo;
  final TextStyle? estilo;
  final Widget child;
  final double espaco;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: espaco,
    children: [
      Text(rotulo, style: estilo),
      child,
    ],
  );
}
