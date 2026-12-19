import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/doses.dart';
import '../../core/viagem.dart';
import '../../core/widgets.dart';
import 'viagem_detalhe_page.dart';
import 'viagem_page.dart';

void abrirViagens(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const ViagensPage()));

class ViagensPage extends StatelessWidget {
  const ViagensPage({super.key});

  void _nova(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const ViagemPage()));

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Viagens')),
      body: StreamBuilder<List<Viagem>>(
        stream: BancoScope.of(context).watchViagens(),
        builder: (context, snap) {
          final todas = snap.data;
          if (todas == null) return const SizedBox.shrink();
          if (todas.isEmpty) {
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: EstadoVazio(
                icone: Icons.luggage_outlined,
                frase: 'Nenhuma viagem ainda',
                detalhe: 'Planeje para saber quanto remédio levar.',
                botao: 'Planejar viagem',
                onPressed: () => _nova(context),
              ),
            );
          }
          final agora = relogio();
          final secoes = {
            'Próximas': todas.where((v) => !passou(v, agora)).toList(),
            'Passadas': todas.where((v) => passou(v, agora)).toList().reversed,
          };
          final itens = <Widget>[];
          for (final MapEntry(key: titulo, value: lista) in secoes.entries) {
            if (lista.isEmpty) continue;
            itens.add(SizedBox(height: itens.isEmpty ? 8 : 32));
            itens.add(
              Text(
                titulo,
                style: tema.textTheme.titleMedium?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            );
            itens.add(const SizedBox(height: 8));
            itens.addAll(
              [
                for (final v in lista)
                  CardDeLinha(
                    icone: Icons.luggage_outlined,
                    titulo: nomeDaViagem(v),
                    detalhe: periodoDaViagem(v),
                    fim: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(rotaDeViagem(v.id)),
                  ),
              ].separados(24),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: itens,
          );
        },
      ),
      floatingActionButton: StreamBuilder<List<Viagem>>(
        stream: BancoScope.of(context).watchViagens(),
        builder: (context, snap) => (snap.data?.isEmpty ?? true)
            ? const SizedBox.shrink()
            : BotaoCriar(
                texto: 'Nova viagem',
                heroTag: 'nova-viagem',
                onPressed: () => _nova(context),
              ),
      ),
    );
  }
}
