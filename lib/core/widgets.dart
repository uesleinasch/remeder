import 'package:flutter/material.dart';

class FotoRemedio extends StatelessWidget {
  const FotoRemedio({super.key, this.tamanho = 64});
  final double tamanho;

  @override
  Widget build(BuildContext context) => Container(
    width: tamanho,
    height: tamanho,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.secondaryContainer,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Center(child: Icon(Icons.medication, size: tamanho > 64 ? 48 : 28)),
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
