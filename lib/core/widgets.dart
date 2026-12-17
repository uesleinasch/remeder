import 'package:flutter/material.dart';

class FotoRemedio extends StatelessWidget {
  const FotoRemedio({
    super.key,
    this.tamanho = 64,
    this.icone = Icons.medication,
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
