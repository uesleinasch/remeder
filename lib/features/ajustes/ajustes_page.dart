import 'package:flutter/material.dart';

import '../../core/banco_scope.dart';
import '../../core/estoque.dart';
import '../../core/titulo_tela.dart';
import '../../core/widgets.dart';

class AjustesPage extends StatelessWidget {
  const AjustesPage({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const TituloTela('Ajustes'),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          children: const [_CardAvisoRecompra()],
        ),
      ),
    ],
  );
}

class _CardAvisoRecompra extends StatelessWidget {
  const _CardAvisoRecompra();

  Future<void> _mudar(BuildContext context, int atual) async {
    final banco = BancoScope.of(context);
    var dias = atual;
    final ok = await dialogoPadrao(
      context,
      titulo: 'Avisar com quantos dias?',
      texto:
          'O aviso de recompra aparece quando o remédio durar isso ou menos.',
      conteudo: StatefulBuilder(
        builder: (context, setState) => Contador(
          valor: '$dias',
          espaco: 16,
          larguraValor: 72,
          onMenos: dias > 1 ? () => setState(() => dias--) : null,
          onMais: dias < 30 ? () => setState(() => dias++) : null,
        ),
      ),
      acao: 'Salvar',
    );
    if (ok) await banco.mudarDiasAviso(dias);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return StreamBuilder<int>(
      stream: BancoScope.of(context).watchDiasAviso(),
      builder: (context, snap) {
        final dias = snap.data ?? 7;
        return Card(
          child: InkWell(
            customBorder: tema.cardTheme.shape,
            onTap: snap.hasData ? () => _mudar(context, dias) : null,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                spacing: 12,
                children: [
                  const Icon(Icons.shopping_cart_outlined),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Aviso de recompra',
                          style: tema.textTheme.titleMedium,
                        ),
                        Text(
                          dias == 1
                              ? 'Quando faltar 1 dia'
                              : 'Quando faltar $dias dias',
                          style: tema.textTheme.bodyMedium?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
