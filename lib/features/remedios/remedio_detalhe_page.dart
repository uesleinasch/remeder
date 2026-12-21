import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/doses.dart';
import '../../core/estoque.dart';
import '../../core/extras.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../core/tipo.dart';
import '../../core/widgets.dart';
import '../compras/compra_form_page.dart';
import 'dose_extra_folha.dart';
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
        void abrir(Widget pagina) =>
            Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => pagina));
        return Scaffold(
          appBar: AppBar(title: Text(r.nome)),
          body: StreamBuilder<List<Horario>>(
            stream:
                (banco.select(banco.horarios)
                      ..where((h) => h.remedioId.equals(r.id) & h.ativo)
                      ..orderBy([(h) => OrderingTerm.asc(h.minutoDoDia)]))
                    .watch(),
            builder: (context, hs) {
              final horarios = hs.data ?? const <Horario>[];
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                children: [
                  _CartaoEstoque(remedio: r),
                  if (r.seNecessario) _CartaoQuandoPreciso(remedio: r),
                  _Cartao(
                    children: [
                      Text('Horários', style: tema.textTheme.titleMedium),
                      if (horarios.isEmpty)
                        Text(
                          'Nenhum horário marcado',
                          style: tema.textTheme.bodyMedium?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      for (final h in horarios)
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
                          child: Text(
                            horarios.isEmpty
                                ? 'Adicionar horários'
                                : 'Mudar horários',
                          ),
                        ),
                      ),
                    ],
                  ),
                  _CartaoHistorico(remedio: r),
                ].separados(24),
              );
            },
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: r.seNecessario
                    ? [
                        FilledButton.icon(
                          icon: const Icon(Icons.add_circle_outline),
                          label: const Text('Tomar dose extra'),
                          onPressed: () => abrirDoseExtra(context, [r]),
                        ),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.shopping_cart_outlined),
                          label: const Text('Comprar'),
                          onPressed: () =>
                              abrir(CompraFormPage(remedioId: r.id)),
                        ),
                        TextButton.icon(
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Editar remédio'),
                          onPressed: () => abrir(RemedioFormPage(remedio: r)),
                        ),
                      ]
                    : [
                        FilledButton.icon(
                          icon: const Icon(Icons.shopping_cart_outlined),
                          label: const Text('Comprar'),
                          onPressed: () =>
                              abrir(CompraFormPage(remedioId: r.id)),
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

class _CartaoQuandoPreciso extends StatelessWidget {
  const _CartaoQuandoPreciso({required this.remedio});
  final Remedio remedio;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final r = remedio;
    final regra = [
      quantidadeTexto(r.doseSeNecessario, r.tipoRemedio),
      if (r.intervaloMinHoras case final h?)
        h == 1 ? 'a cada 1 hora' : 'a cada $h horas',
      if (r.maxPorDia case final m?) 'até $m por dia',
    ].join(' · ');
    return StreamBuilder<ExtrasHoje>(
      stream: BancoScope.of(context).watchExtrasHoje(r.id),
      builder: (context, snap) {
        final hoje = snap.data ?? const ExtrasHoje(0, null);
        return _Cartao(
          children: [
            Text('Quando preciso', style: tema.textTheme.titleMedium),
            Text(regra, style: tema.textTheme.bodyLarge),
            Text(
              [
                'Hoje: ${hoje.quantas}${r.maxPorDia == null ? '' : ' de ${r.maxPorDia}'}',
                if (hoje.ultima != null) 'última às ${horaDe(hoje.ultima!)}',
              ].join(' · '),
              style: tema.textTheme.bodyMedium?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CartaoHistorico extends StatelessWidget {
  const _CartaoHistorico({required this.remedio});
  final Remedio remedio;

  @override
  Widget build(BuildContext context) {
    final banco = BancoScope.of(context);
    final tema = Theme.of(context);
    return StreamBuilder<List<(Dose, Horario)>>(
      stream: banco.watchHistorico(remedio.id),
      builder: (context, ds) => StreamBuilder<List<DosesExtra>>(
        stream: banco.watchExtras(remedio.id),
        builder: (context, es) {
          final linhas = <(DateTime, Widget)>[
            for (final (d, _) in ds.data ?? const <(Dose, Horario)>[])
              (d.previstaPara, _LinhaHistorico(d)),
            for (final e in es.data ?? const <DosesExtra>[])
              (e.tomadaEm, _LinhaExtra(e, remedio.tipoRemedio)),
          ]..sort((a, b) => b.$1.compareTo(a.$1));
          return _Cartao(
            children: [
              Text('Histórico', style: tema.textTheme.titleMedium),
              if (linhas.isEmpty)
                Text(
                  'Nenhuma dose registrada',
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              for (final (_, w) in linhas.take(10)) w,
            ],
          );
        },
      ),
    );
  }
}

class _LinhaExtra extends StatelessWidget {
  const _LinhaExtra(this.extra, this.tipo);
  final DosesExtra extra;
  final Tipo tipo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return LinhaAdaptavel(
      inicio: Icon(Icons.add_circle_outline, color: tema.colorScheme.primary),
      meio: Text(
        [
          'Extra',
          quantidadeTexto(extra.quantidade, tipo),
          if (extra.motivo case final m?) m.toLowerCase(),
        ].join(' · '),
        style: tema.textTheme.bodyLarge,
      ),
      fim: Text(
        diaHoraCurto(extra.tomadaEm),
        style: tema.textTheme.bodyMedium?.copyWith(
          color: tema.colorScheme.onSurfaceVariant,
        ),
      ),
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

class SeloPrevisao extends StatelessWidget {
  const SeloPrevisao(this.texto, {super.key, required this.acabando});
  final String texto;
  final bool acabando;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return acabando
        ? Selo(
            icone: Icons.warning_amber,
            texto: texto,
            fundo: c.error,
            frente: c.onError,
          )
        : Selo(
            icone: Icons.inventory_2_outlined,
            texto: texto,
            fundo: c.primaryContainer,
            frente: c.onSurface,
          );
  }
}

class _CartaoEstoque extends StatelessWidget {
  const _CartaoEstoque({required this.remedio});
  final Remedio remedio;

  Future<void> _ajustar(BuildContext context, double calculado) async {
    final banco = BancoScope.of(context);
    final tipo = remedio.tipoRemedio;
    final passo = tipo.passo(podePartir: remedio.podePartir);
    var contado = calculado <= 0 ? 0.0 : (calculado / passo).floor() * passo;
    final quantos = tipo.plural.endsWith('as') ? 'Quantas' : 'Quantos';
    final ok = await dialogoPadrao(
      context,
      titulo: '$quantos ${tipo.plural} você tem?',
      texto:
          'Conte o que tem em casa. O app calculava ${doseTexto(calculado < 0 ? 0 : calculado, tipo)}.',
      conteudo: StatefulBuilder(
        builder: (context, setState) => Contador(
          valor: doseTexto(contado, tipo),
          espaco: 16,
          larguraValor: 72,
          onMenos: contado > 0 ? () => setState(() => contado -= passo) : null,
          onMais: () => setState(() => contado += passo),
        ),
      ),
      acao: 'Salvar',
    );
    if (ok) await banco.ajustarEstoque(remedio.id, calculado, contado);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final sm = tema.textTheme.bodyMedium?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
    );
    final tipo = remedio.tipoRemedio;
    return StreamBuilder<Previsao>(
      stream: BancoScope.of(context).watchPrevisao(remedio.id),
      builder: (context, snap) {
        final p = snap.data;
        final estoque = p?.estoque ?? 0;
        final dias = p?.diasRestantes;
        final soQuandoPrecisa =
            remedio.seNecessario && (p?.horariosPorDia ?? 0) == 0;
        final uso = p == null
            ? null
            : soQuandoPrecisa
            ? [
                'Uso: só quando precisa',
                if (p.consumoPorDia > 0)
                  'média de ${quantidadeTexto(p.consumoPorDia, tipo)} por dia',
              ].join(' · ')
            : p.consumoPorDia <= 0
            ? null
            : _uso(p);
        return _Cartao(
          children: [
            Row(
              spacing: 12,
              children: [
                FotoRemedio(caminho: remedio.fotoPath),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Estoque', style: sm),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          quantidadeTexto(estoque < 0 ? 0.0 : estoque, tipo),
                          style: tema.textTheme.displaySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (estoque <= 0)
              const SeloAcabou()
            else if (dias != null)
              SeloPrevisao(
                soQuandoPrecisa
                    ? switch (dias) {
                        0 => 'Dura menos de 1 dia',
                        1 => 'Dura 1 dia',
                        _ => 'Dura uns $dias dias',
                      }
                    : '${acabaEm(dias).replaceFirst('a', 'A')}'
                          '${dias == 0 ? '' : ' · ${diaMesCurto(relogio().add(Duration(days: dias)))}'}',
                acabando: p!.acabando,
              ),
            if (uso != null) Text(uso, style: sm),
            TextButton.icon(
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Ajustar estoque'),
              onPressed: p == null ? null : () => _ajustar(context, p.estoque),
            ),
          ],
        );
      },
    );
  }

  String _uso(Previsao p) {
    final tipo = remedio.tipoRemedio;
    final uso = 'Uso: ${doseTexto(p.consumoPorDia, tipo)} por dia';
    final c = p.ultimaCompra;
    final emb = c == null ? null : Embalagem.de(c.embalagem);
    if (c == null || c.porEmbalagem == null || emb == Embalagem.avulso) {
      return uso;
    }
    final porEmb =
        c.porEmbalagem! * (tipo == Tipo.gotas ? remedio.gotasPorMl : 1);
    return '$uso · 1 ${emb!.rotulo.toLowerCase()} (${doseTexto(porEmb, tipo)}) '
        'cobre ${(porEmb / p.consumoPorDia).floor()} dias';
  }
}
