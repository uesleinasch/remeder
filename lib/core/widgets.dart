import 'package:flutter/material.dart';

import 'tema.dart';

class FotoRemedio extends StatelessWidget {
  const FotoRemedio({
    super.key,
    this.tamanho = 64,
    this.icone = Icons.medication_outlined,
  });
  final double tamanho;
  final IconData icone;

  @override
  Widget build(BuildContext context) => Container(
    width: tamanho,
    height: tamanho,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.secondaryContainer,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Center(child: Icon(icone, size: tamanho > 64 ? 48 : 28)),
  );
}

class Selo extends StatelessWidget {
  const Selo({
    super.key,
    required this.icone,
    required this.texto,
    required this.fundo,
    required this.frente,
  });
  final IconData icone;
  final String texto;
  final Color fundo;
  final Color frente;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: fundo,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Icon(icone, size: 18, color: frente),
        Text(
          texto,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: frente),
        ),
      ],
    ),
  );
}

class EstadoVazio extends StatelessWidget {
  const EstadoVazio({
    super.key,
    required this.icone,
    required this.frase,
    this.detalhe,
    this.botao,
    this.onPressed,
  });
  final IconData icone;
  final String frase;
  final String? detalhe;
  final String? botao;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight - 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 12,
            children: [
              Icon(icone, size: 72, color: tema.colorScheme.primary),
              Text(
                frase,
                textAlign: TextAlign.center,
                style: tema.textTheme.titleMedium,
              ),
              if (detalhe != null)
                Text(
                  detalhe!,
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              if (botao != null)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.add),
                    label: Text(botao!),
                    onPressed: onPressed,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

extension Separados on List<Widget> {
  List<Widget> separados() => [
    for (var i = 0; i < length; i++) ...[
      if (i > 0) const SizedBox(height: 12),
      this[i],
    ],
  ];
}

bool textoGrande(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) > 13;

class LinhaAdaptavel extends StatelessWidget {
  const LinhaAdaptavel({
    super.key,
    required this.inicio,
    required this.meio,
    this.fim,
  });
  final Widget inicio;
  final Widget meio;
  final Widget? fim;

  @override
  Widget build(BuildContext context) {
    final linha = [inicio, Expanded(child: meio)];
    if (!textoGrande(context)) {
      return Row(spacing: 12, children: [...linha, ?fim]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Row(spacing: 12, children: linha),
        ?fim,
      ],
    );
  }
}

extension Campo on Widget {
  Widget get campo =>
      Padding(padding: const EdgeInsets.only(top: 8), child: this);
}

Future<bool> confirmarApagar(
  BuildContext context, {
  required String titulo,
  String? texto,
}) async {
  final erro = Theme.of(context).colorScheme.error;
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      titlePadding: EdgeInsets.fromLTRB(24, 24, 24, texto == null ? 16 : 0),
      contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      title: Text(titulo),
      content: texto == null ? null : Text(texto),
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
  return ok == true;
}

void avisarComDesfazer(
  BuildContext context,
  String texto,
  Future<void> Function() desfazer,
) {
  final msg = ScaffoldMessenger.of(context);
  final tema = Theme.of(context);
  final rotulo = Padding(
    padding: const EdgeInsets.fromLTRB(0, 14, 16, 14),
    child: Text(texto),
  );
  final botao = TextButton(
    style: TextButton.styleFrom(
      foregroundColor: tema.colorScheme.inversePrimary,
      textStyle: tema.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 16),
    ),
    onPressed: () {
      msg.hideCurrentSnackBar(reason: SnackBarClosedReason.action);
      desfazer();
    },
    child: const Text('Desfazer'),
  );
  msg.hideCurrentSnackBar();
  msg.showSnackBar(
    SnackBar(
      duration: const Duration(seconds: 10),
      padding: const EdgeInsets.only(left: 16),
      content: textoGrande(context)
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Align(alignment: Alignment.centerLeft, child: rotulo),
                botao,
              ],
            )
          : Row(
              children: [
                Expanded(child: rotulo),
                botao,
              ],
            ),
    ),
  );
}

class BotaoCriar extends StatelessWidget {
  const BotaoCriar({
    super.key,
    required this.texto,
    required this.heroTag,
    required this.onPressed,
  });
  final String texto;
  final Object heroTag;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FloatingActionButton.extended(
    heroTag: heroTag,
    icon: const Icon(Icons.add),
    // Largura da tela menos margens 16+16, padding 24+24, ícone 28 e espaço 12 do tema.
    label: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width - 120,
      ),
      child: Text(texto),
    ),
    onPressed: onPressed,
  );
}
