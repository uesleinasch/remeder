import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/estoque.dart';
import '../../core/formato.dart';
import '../../core/titulo_tela.dart';
import '../../core/widgets.dart';
import 'remedio_detalhe_page.dart';
import 'remedio_form_page.dart';

class RemediosPage extends StatelessWidget {
  const RemediosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final banco = BancoScope.of(context);
    void adicionar() => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const RemedioFormPage()));
    return Column(
      children: [
        const TituloTela('Remédios'),
        Expanded(
          child: StreamBuilder<List<RemedioEstoque>>(
            stream: banco.watchRemediosComEstoque(),
            builder: (context, snap) {
              final lista = snap.data ?? const [];
              if (snap.hasData && lista.isEmpty) {
                return EstadoVazio(
                  icone: Icons.medication_outlined,
                  frase: 'Nenhum remédio ainda',
                  botao: 'Adicionar remédio',
                  onPressed: adicionar,
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                itemCount: lista.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 24),
                itemBuilder: (context, i) => i < lista.length
                    ? _CardRemedio(item: lista[i])
                    : Align(
                        alignment: Alignment.centerRight,
                        child: BotaoCriar(
                          heroTag: 'fab-remedios',
                          texto: 'Adicionar remédio',
                          onPressed: adicionar,
                        ),
                      ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class SeloAcabou extends StatelessWidget {
  const SeloAcabou({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Selo(
      icone: Icons.error_outline,
      texto: 'Acabou',
      fundo: c.error,
      frente: c.onError,
    );
  }
}

class _CardRemedio extends StatelessWidget {
  const _CardRemedio({required this.item});
  final RemedioEstoque item;

  @override
  Widget build(BuildContext context) {
    final r = item.remedio;
    final tema = Theme.of(context);
    final sm = tema.textTheme.bodyMedium?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
    );
    final detalhe = [
      r.dosagem,
      r.tipoRemedio.singular,
    ].whereType<String>().join(' · ');
    return Card(
      child: InkWell(
        customBorder: Theme.of(context).cardTheme.shape,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => RemedioDetalhePage(remedioId: r.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              Row(
                spacing: 12,
                children: [
                  FotoRemedio(caminho: r.fotoPath),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.nome, style: tema.textTheme.titleMedium),
                        if (detalhe.isNotEmpty) Text(detalhe, style: sm),
                      ],
                    ),
                  ),
                ],
              ),
              StreamBuilder<Previsao>(
                stream: BancoScope.of(context).watchPrevisao(r.id),
                builder: (context, snap) {
                  final dias = snap.data?.diasRestantes;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (item.estoque <= 0)
                        const SeloAcabou()
                      else if (dias != null)
                        SeloPrevisao(switch (dias) {
                          0 => 'Acaba hoje',
                          1 => '1 dia restante',
                          _ => '$dias dias restantes',
                        }, acabando: snap.data!.acabando),
                      Text(
                        quantidadeTexto(
                          item.estoque < 0 ? 0.0 : item.estoque,
                          r.tipoRemedio,
                        ),
                        style: sm,
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
