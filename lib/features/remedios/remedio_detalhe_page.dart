import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/doses.dart';
import '../../core/estoque.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../core/widgets.dart';
import '../compras/compra_form_page.dart';
import 'horarios_page.dart';
import 'remedio_form_page.dart';
import 'remedios_page.dart';

class RemedioDetalhePage extends StatelessWidget {
  const RemedioDetalhePage({super.key, required this.remedioId});
  final int remedioId;

  @override
  Widget build(BuildContext context) {
    final banco = BancoScope.of(context);
    return StreamBuilder<List<RemedioEstoque>>(
      stream: banco.watchRemediosComEstoque(),
      builder: (context, snap) {
        final item = snap.data
            ?.where((e) => e.remedio.id == remedioId)
            .firstOrNull;
        if (item == null) return const Scaffold(body: SizedBox.shrink());
        final r = item.remedio;
        final tema = Theme.of(context);
        final sm = tema.textTheme.bodyMedium?.copyWith(
          color: tema.colorScheme.onSurfaceVariant,
        );
        void abrir(Widget pagina) =>
            Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => pagina));
        return Scaffold(
          appBar: AppBar(title: Text(r.nome)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            children: [
              _Cartao(
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      const FotoRemedio(),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Estoque', style: sm),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                quantidadeTexto(
                                  item.estoque < 0 ? 0.0 : item.estoque,
                                  r.tipoRemedio,
                                ),
                                style: tema.textTheme.displaySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (item.estoque <= 0) const SeloAcabou(),
                ],
              ),
              const SizedBox(height: 24),
              StreamBuilder<List<Horario>>(
                stream:
                    (banco.select(banco.horarios)
                          ..where((h) => h.remedioId.equals(r.id) & h.ativo)
                          ..orderBy([(h) => OrderingTerm.asc(h.minutoDoDia)]))
                        .watch(),
                builder: (context, hs) => _Cartao(
                  children: [
                    Text('Horários', style: tema.textTheme.titleMedium),
                    for (final h in hs.data ?? const <Horario>[])
                      Row(
                        spacing: 12,
                        children: [
                          const Icon(Icons.schedule_outlined),
                          Expanded(
                            child: Text(
                              '${horaTexto(h.minutoDoDia)} · ${diasTexto(h.diasSemanaMascara)}',
                              style: tema.textTheme.bodyLarge,
                            ),
                          ),
                          Text(
                            '${doseTexto(h.unidadesPorDose, r.tipoRemedio)} ${r.tipoRemedio.abreviado}',
                            style: tema.textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: botaoDeCard,
                        onPressed: () => abrir(HorariosPage(remedio: r)),
                        child: const Text('Mudar horários'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              StreamBuilder<List<(Dose, Horario)>>(
                stream: banco.watchHistorico(r.id),
                builder: (context, hs) {
                  final itens = hs.data ?? const <(Dose, Horario)>[];
                  return _Cartao(
                    children: [
                      Text('Histórico', style: tema.textTheme.titleMedium),
                      if (itens.isEmpty)
                        Text('Nenhuma dose registrada', style: sm),
                      for (final (d, _) in itens) _LinhaHistorico(d),
                    ],
                  );
                },
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  FilledButton.icon(
                    icon: const Icon(Icons.shopping_cart_outlined),
                    label: const Text('Comprar'),
                    onPressed: () => abrir(CompraFormPage(remedioId: r.id)),
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Editar remédio'),
                    onPressed: () => abrir(RemedioFormPage(remedio: r)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Cartao extends StatelessWidget {
  const _Cartao({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: children,
      ),
    ),
  );
}

class _LinhaHistorico extends StatelessWidget {
  const _LinhaHistorico(this.dose);
  final Dose dose;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final c = tema.colorScheme;
    final (icone, cor, texto) = dose.tomadaEm != null
        ? (Icons.check_circle, c.primary, 'Tomada')
        : dose.pulada
        ? (Icons.skip_next_outlined, c.onSurfaceVariant, 'Pulada')
        : (Icons.cancel_outlined, c.error, 'Esquecida');
    return LinhaAdaptavel(
      inicio: Icon(icone, color: cor),
      meio: Text(texto, style: tema.textTheme.bodyLarge),
      fim: Text(
        diaHoraCurto(dose.previstaPara),
        style: tema.textTheme.bodyMedium?.copyWith(color: c.onSurfaceVariant),
      ),
    );
  }
}
