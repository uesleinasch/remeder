import 'package:flutter/material.dart';

import '../../core/caixa.dart';
import '../../core/permissoes.dart';
import '../../core/widgets.dart';

enum _Estado { lendo, naoAchou, negada }

class LerCodigoPage extends StatefulWidget {
  const LerCodigoPage({super.key});

  @override
  State<LerCodigoPage> createState() => _LerCodigoPageState();
}

class _LerCodigoPageState extends State<LerCodigoPage> {
  var _estado = _Estado.lendo;
  var _buscando = false;
  var _nosAjustes = false;
  late final AppLifecycleListener _ciclo;

  @override
  void initState() {
    super.initState();
    _ciclo = AppLifecycleListener(
      onResume: () {
        if (!_nosAjustes) return;
        _nosAjustes = false;
        setState(() => _estado = _Estado.lendo);
      },
    );
  }

  @override
  void dispose() {
    _ciclo.dispose();
    super.dispose();
  }

  Future<void> _ler(String codigo) async {
    if (_buscando || _estado != _Estado.lendo) return;
    _buscando = true;
    final caixa = await buscarCaixa(codigo);
    if (!mounted) return;
    if (caixa == null) {
      _buscando = false;
      setState(() => _estado = _Estado.naoAchou);
    } else {
      Navigator.of(context).pop(caixa);
    }
  }

  void _negar() {
    if (mounted) setState(() => _estado = _Estado.negada);
  }

  Future<void> _permitir() async {
    _nosAjustes = true;
    await abrirAjustesDaCamera();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Ler código')),
      body: _estado == _Estado.negada
          ? const Padding(
              padding: EdgeInsets.only(top: 8),
              child: EstadoVazio(
                icone: Icons.no_photography_outlined,
                frase: 'Sem acesso à câmera',
                detalhe:
                    'Para ler o código, permita o uso da câmera nos ajustes '
                    'do celular.',
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ColoredBox(
                    color: cores.onSurface,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        cameraDeCodigo(aoLer: _ler, aoNegar: _negar),
                        LayoutBuilder(
                          builder: (context, box) => SingleChildScrollView(
                            padding: const EdgeInsets.all(16),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minWidth: box.maxWidth - 32,
                                minHeight: box.maxHeight - 32,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                spacing: 24,
                                children: [
                                  Container(
                                    width: 280,
                                    height: 160,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: cores.onInverseSurface,
                                        width: 4,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  Text(
                                    'Aponte a câmera para o código de barras da '
                                    'caixa',
                                    textAlign: TextAlign.center,
                                    style: tema.textTheme.bodyLarge?.copyWith(
                                      color: cores.onInverseSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_estado == _Estado.naoAchou)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: Card(
                      color: cores.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          spacing: 12,
                          children: [
                            const Icon(Icons.error_outline),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Código não encontrado',
                                    style: tema.textTheme.titleMedium,
                                  ),
                                  Text(
                                    'Tente de novo ou digite o nome do '
                                    'remédio.',
                                    style: tema.textTheme.bodyMedium?.copyWith(
                                      color: cores.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              if (_estado == _Estado.naoAchou)
                FilledButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('Tentar de novo'),
                  onPressed: () => setState(() => _estado = _Estado.lendo),
                ),
              if (_estado == _Estado.negada)
                FilledButton.icon(
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Permitir câmera'),
                  onPressed: _permitir,
                ),
              OutlinedButton.icon(
                icon: const Icon(Icons.keyboard_outlined),
                label: const Text('Digitar à mão'),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
