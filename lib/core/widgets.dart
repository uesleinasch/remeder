import 'package:flutter/material.dart';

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
  List<Widget> separados(double espaco) => [
    for (var i = 0; i < length; i++) ...[
      if (i > 0) SizedBox(height: espaco),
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

class CampoRotulado extends StatelessWidget {
  const CampoRotulado({super.key, required this.rotulo, required this.child});
  final String rotulo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    // `.tf small` do quadro: absoluto por dentro da borda de 2, então 9 acima e 10 à direita da borda de fora.
    final acima = MediaQuery.textScalerOf(context).scale(11);
    return Padding(
      padding: EdgeInsets.only(top: acima),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Semantics(label: rotulo, child: child),
          Positioned(
            left: 10,
            right: 10,
            top: 2 - acima,
            child: Align(
              alignment: Alignment.topLeft,
              child: ExcludeSemantics(
                child: ColoredBox(
                  color: tema.colorScheme.surface,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      rotulo,
                      style: tema.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w400,
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<bool> dialogoPadrao(
  BuildContext context, {
  required String titulo,
  String? texto,
  Widget? conteudo,
  required String acao,
  bool perigo = false,
}) async {
  final tema = Theme.of(context);
  final c = tema.colorScheme;
  final acaoStyle = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
    textStyle: WidgetStatePropertyAll(
      tema.textTheme.labelLarge?.copyWith(fontSize: 19),
    ),
  );
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      final botoes = [
        OutlinedButton(
          style: acaoStyle,
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: acaoStyle.copyWith(
            backgroundColor: WidgetStatePropertyAll(
              perigo ? c.error : c.primary,
            ),
            foregroundColor: WidgetStatePropertyAll(
              perigo ? c.onError : c.onPrimary,
            ),
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(acao),
        ),
      ];
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Text(titulo, style: tema.textTheme.titleLarge),
              if (texto != null)
                Text(
                  texto,
                  style: tema.textTheme.titleSmall?.copyWith(
                    color: c.onSurfaceVariant,
                  ),
                ),
              if (conteudo != null) Center(child: conteudo),
              if (textoGrande(context))
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: botoes,
                )
              else
                Row(
                  spacing: 8,
                  children: [for (final b in botoes) Expanded(child: b)],
                ),
            ],
          ),
        ),
      );
    },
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
