import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/doses.dart';
import '../../core/formato.dart';
import '../../core/titulo_tela.dart';
import '../../core/widgets.dart';
import 'compra_form_page.dart';

class ComprasPage extends StatelessWidget {
  const ComprasPage({super.key});

  @override
  Widget build(BuildContext context) {
    final banco = BancoScope.of(context);
    final q = banco.select(banco.compras).join([
      innerJoin(
        banco.remedios,
        banco.remedios.id.equalsExp(banco.compras.remedioId),
      ),
    ])..orderBy([OrderingTerm.desc(banco.compras.data)]);
    void registrar() => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const CompraFormPage()));
    return StreamBuilder<List<(Compra, Remedio)>>(
      stream: q.watch().map(
        (rows) => [
          for (final r in rows)
            (r.readTable(banco.compras), r.readTable(banco.remedios)),
        ],
      ),
      builder: (context, snap) {
        final lista = snap.data ?? const <(Compra, Remedio)>[];
        final vazio = snap.hasData && lista.isEmpty;
        return Scaffold(
          body: Column(
            children: [
              const TituloTela('Compras'),
              Expanded(
                child: vazio
                    ? EstadoVazio(
                        icone: Icons.receipt_long_outlined,
                        frase: 'Nenhuma compra registrada',
                        detalhe: 'Registre cada compra para o estoque e a data de recompra ficarem certos.',
                        botao: 'Registrar compra',
                        onPressed: registrar,
                      )
                    : _Lista(lista),
              ),
            ],
          ),
          floatingActionButton: vazio
              ? null
              : BotaoCriar(
                  heroTag: 'fab-compras',
                  texto: 'Registrar compra',
                  onPressed: registrar,
                ),
        );
      },
    );
  }
}

class _Lista extends StatelessWidget {
  const _Lista(this.lista);
  final List<(Compra, Remedio)> lista;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final sm = tema.textTheme.bodyMedium?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
    );
    final agora = relogio();
    final doMes = lista.where(
      (e) => e.$1.data.year == agora.year && e.$1.data.month == agora.month,
    );
    final total = doMes.fold<int>(0, (s, e) => s + (e.$1.valorCentavos ?? 0));
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                Text('Gasto em ${mesExtenso(agora)}', style: sm),
                Text(moeda(total), style: tema.textTheme.displaySmall),
                Text(
                  doMes.length == 1 ? '1 compra' : '${doMes.length} compras',
                  style: sm,
                ),
              ],
            ),
          ),
        ),
        for (final (c, r) in lista)
          Card(
            child: InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CompraFormPage(compra: c),
                ),
              ),
              customBorder: tema.cardTheme.shape,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: LinhaAdaptavel(
                  inicio: FotoRemedio(caminho: r.fotoPath),
                  meio: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.nome, style: tema.textTheme.titleMedium),
                      Text(
                        quantidadeTexto(c.quantidade, r.tipoRemedio),
                        style: sm,
                      ),
                      Text(dataBr(c.data), style: sm),
                    ],
                  ),
                  fim: Text(
                    c.valorCentavos == null ? '—' : moeda(c.valorCentavos!),
                    style: tema.textTheme.titleMedium,
                  ),
                ),
              ),
            ),
          ),
      ].separados(24),
    );
  }
}
