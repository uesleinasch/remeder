import 'dart:io';

import 'package:flutter/material.dart';

class FotoRemedio extends StatelessWidget {
  const FotoRemedio({
    super.key,
    this.tamanho = 64,
    this.icone = Icons.medication_outlined,
    this.caminho,
  });
  final double tamanho;
  final IconData icone;
  final String? caminho;

  @override
  Widget build(BuildContext context) {
    final semFoto = Center(child: Icon(icone, size: tamanho > 64 ? 48 : 28));
    return Container(
      width: tamanho,
      height: tamanho,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: caminho == null
          ? semFoto
          : Image.file(
              File(caminho!),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => semFoto,
            ),
    );
  }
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
    this.contorno,
  });
  final IconData icone;
  final String frase;
  final String? detalhe;
  final String? botao;
  final VoidCallback? onPressed;
  final Widget? contorno;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: box.maxWidth - 32,
            minHeight: box.maxHeight - 16,
          ),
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
              ?contorno,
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
      if (i > 0) SizedBox(height: this[i] is Dica ? espaco - 4 : espaco),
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
    this.espaco = 12,
  });
  final Widget inicio;
  final Widget meio;
  final Widget? fim;
  final double espaco;

  @override
  Widget build(BuildContext context) {
    final linha = [inicio, Expanded(child: meio)];
    if (!textoGrande(context)) {
      return Row(spacing: espaco, children: [...linha, ?fim]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Row(spacing: espaco, children: linha),
        ?fim,
      ],
    );
  }
}

class CampoRotulado extends StatelessWidget {
  const CampoRotulado({
    super.key,
    required this.rotulo,
    required this.child,
    this.fundo,
  });
  final String rotulo;
  final Widget child;
  final Color? fundo;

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
                  color: fundo ?? tema.colorScheme.surface,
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

class ListaSuspensa<T> extends StatelessWidget {
  const ListaSuspensa({
    super.key,
    required this.rotulo,
    required this.valor,
    required this.itens,
    this.onChanged,
    this.validator,
    this.fundo,
  });
  final Color? fundo;
  final String rotulo;
  final T? valor;
  final Map<T, String> itens;
  final ValueChanged<T?>? onChanged;
  final FormFieldValidator<T>? validator;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return CampoRotulado(
      rotulo: rotulo,
      fundo: fundo,
      // alignedDropdown: o menu aberto acompanha o campo, em vez de ir até a borda da tela.
      child: ButtonTheme(
        alignedDropdown: true,
        child: DropdownButtonFormField<T>(
          key: ValueKey(valor),
          initialValue: valor,
          isExpanded: true,
          itemHeight: null,
          selectedItemBuilder: (_) => [
            for (final t in itens.values)
              Text(t, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
          style: tema.textTheme.bodyLarge,
          // O dropdown mede no mínimo 24 por dentro: 15,125 em cima e embaixo põe o texto a 16
          // da borda e fecha os 54,25 do quadro. A seta de 28 vai a 14 do topo e a 10 da direita
          // (o InputDecorator não deixa menos de 12 de padding no fim).
          icon: SizedBox(
            width: 28,
            height: 24,
            child: OverflowBox(
              maxHeight: 28,
              alignment: Alignment.topCenter,
              child: Transform.translate(
                offset: const Offset(2, -1.125),
                child: const Icon(Icons.arrow_drop_down, size: 28),
              ),
            ),
          ),
          iconDisabledColor: tema.colorScheme.outline,
          decoration: InputDecoration(
            enabled: onChanged != null,
            contentPadding: const EdgeInsets.fromLTRB(10, 15.125, 10, 15.125),
          ),
          items: [
            for (final MapEntry(:key, :value) in itens.entries)
              DropdownMenuItem(value: key, child: Text(value)),
          ],
          onChanged: onChanged,
          validator: validator,
        ),
      ),
    );
  }
}

class LinhaChave extends StatelessWidget {
  const LinhaChave({
    super.key,
    required this.texto,
    required this.valor,
    required this.onChanged,
  });
  final String texto;
  final bool valor;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: () => onChanged(!valor),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Text(texto, style: Theme.of(context).textTheme.bodyLarge),
            ),
            Switch(value: valor, onChanged: onChanged),
          ],
        ),
      ),
    ),
  );
}

class Dica extends StatelessWidget {
  const Dica(this.texto, {super.key, this.icone});
  final String texto;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cor = tema.colorScheme.onSurfaceVariant;
    final estilo = tema.textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.w400,
      color: cor,
    );
    return Text.rich(
      TextSpan(
        style: estilo,
        children: [
          if (icone != null) ...[
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Icon(icone, size: 16, color: cor),
            ),
            const TextSpan(text: ' '),
          ],
          TextSpan(text: texto),
        ],
      ),
    );
  }
}

class Contador extends StatelessWidget {
  const Contador({
    super.key,
    required this.valor,
    required this.onMenos,
    required this.onMais,
    this.espaco = 12,
    this.larguraValor = 56,
    this.unidade,
  });
  final String valor;
  final VoidCallback? onMenos;
  final VoidCallback? onMais;
  final double espaco;
  final double larguraValor;
  final String? unidade;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: espaco,
    children: [
      IconButton(
        tooltip: 'Menos',
        icon: const Icon(Icons.remove_circle_outline),
        onPressed: onMenos,
      ),
      ConstrainedBox(
        constraints: BoxConstraints(minWidth: larguraValor),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              valor,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (unidade != null)
              Text(
                unidade!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
      IconButton(
        tooltip: 'Mais',
        icon: const Icon(Icons.add_circle_outline),
        onPressed: onMais,
      ),
    ],
  );
}

class LinhaContador extends StatelessWidget {
  const LinhaContador({
    super.key,
    required this.rotulo,
    required this.contador,
  });
  final String rotulo;
  final Contador contador;

  @override
  Widget build(BuildContext context) {
    final texto = Text(rotulo, style: Theme.of(context).textTheme.bodyLarge);
    if (textoGrande(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [texto, contador],
      );
    }
    return Row(
      spacing: 12,
      children: [
        Expanded(child: texto),
        contador,
      ],
    );
  }
}

class LinhaDeAcoes extends StatelessWidget {
  const LinhaDeAcoes(this.botoes, {super.key});
  final List<Widget> botoes;

  @override
  Widget build(BuildContext context) => textoGrande(context)
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: botoes,
        )
      : Row(spacing: 8, children: [for (final b in botoes) Expanded(child: b)]);
}

ButtonStyle botaoDeAcao(ThemeData tema) => ButtonStyle(
  minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
  padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
  textStyle: WidgetStatePropertyAll(
    tema.textTheme.labelLarge?.copyWith(fontSize: 19),
  ),
);

Future<bool> dialogoPadrao(
  BuildContext context, {
  required String titulo,
  String? texto,
  Widget? conteudo,
  required String acao,
  bool perigo = false,
  bool veu = true,
}) async {
  final tema = Theme.of(context);
  final c = tema.colorScheme;
  final acaoStyle = botaoDeAcao(tema);
  final ok = await showDialog<bool>(
    context: context,
    barrierColor: veu ? null : Colors.transparent,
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
      final grande = textoGrande(ctx);
      return Dialog(
        insetPadding: grande ? const EdgeInsets.symmetric(horizontal: 8) : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(grande ? 16 : 24),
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
              LinhaDeAcoes(botoes),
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

class ChipEscolha extends StatelessWidget {
  const ChipEscolha({
    super.key,
    required this.texto,
    required this.marcado,
    required this.onSelected,
  });
  final String texto;
  final bool marcado;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
      side: BorderSide(
        color: marcado ? c.primaryContainer : c.outline,
        width: 2,
      ),
    );
    return Semantics(
      button: true,
      selected: marcado,
      label: texto,
      onTap: () => onSelected(!marcado),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelected(!marcado),
        child: SizedBox(
          height: 48,
          child: Center(
            widthFactor: 1,
            child: Material(
              color: marcado ? c.primaryContainer : Colors.transparent,
              shape: forma,
              child: InkWell(
                customBorder: forma,
                onTap: () => onSelected(!marcado),
                child: Container(
                  height: 40,
                  constraints: const BoxConstraints(minWidth: 48),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      texto,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: marcado ? FontWeight.w700 : FontWeight.w500,
                        color: marcado
                            ? c.onPrimaryContainer
                            : c.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CardDeLinha extends StatelessWidget {
  const CardDeLinha({
    super.key,
    required this.icone,
    required this.titulo,
    this.detalhe,
    required this.fim,
    this.onTap,
  });
  final IconData icone;
  final String titulo;
  final String? detalhe;
  final Widget fim;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: InkWell(
        customBorder: tema.cardTheme.shape,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: LinhaAdaptavel(
            inicio: Icon(icone),
            meio: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: tema.textTheme.titleMedium),
                if (detalhe != null)
                  Text(
                    detalhe!,
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            fim: fim,
          ),
        ),
      ),
    );
  }
}
