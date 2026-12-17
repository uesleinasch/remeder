import 'package:flutter/material.dart';

class TituloTela extends StatelessWidget {
  const TituloTela(this.titulo, {super.key, this.subtitulo});
  final String titulo;
  final String? subtitulo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, subtitulo == null ? 4 : 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: tema.textTheme.headlineMedium),
          if (subtitulo != null)
            Text(
              subtitulo!,
              style: tema.textTheme.bodyLarge?.copyWith(
                fontSize: 17,
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
