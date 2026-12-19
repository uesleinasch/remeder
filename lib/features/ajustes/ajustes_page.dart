import 'package:flutter/material.dart';

import '../../core/banco_scope.dart';
import '../../core/estoque.dart';
import '../../core/permissoes.dart';
import '../../core/semaforo.dart';
import '../../core/titulo_tela.dart';
import '../../core/widgets.dart';
import '../viagem/viagem_page.dart';
import 'permissoes_page.dart';

class AjustesPage extends StatelessWidget {
  const AjustesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final banco = BancoScope.of(context);
    return Column(
      children: [
        const TituloTela('Ajustes'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            children: [
              _LinhaChave(
                icone: Icons.notifications_outlined,
                titulo: 'Notificações de dose',
                valor: banco.watchNotificarDoses(),
                mudar: banco.mudarNotificarDoses,
              ),
              const SizedBox(height: 24),
              const _CardAvisoRecompra(),
              const SizedBox(height: 24),
              _LinhaChave(
                icone: Icons.layers_outlined,
                titulo: 'Alerta sobre outros apps',
                detalhe: 'Semáforo quando houver dose atrasada',
                valor: banco.watchAlertaSobreApps(),
                mudar: (sim) async {
                  await banco.mudarAlertaSobreApps(sim);
                  if (sim &&
                      permissoesFaltando.value.contains(Permissao.sobreApps) &&
                      context.mounted) {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PermissoesPage(),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 24),
              _Linha(
                icone: Icons.verified_user_outlined,
                titulo: 'Permissões',
                detalhe: 'Notificações, alarme e bateria',
                fim: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PermissoesPage(),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _Linha(
                icone: Icons.luggage_outlined,
                titulo: 'Modo viagem',
                detalhe: 'Lista da mala e lembretes',
                fim: const Icon(Icons.chevron_right),
                onTap: () => abrirViagem(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LinhaChave extends StatelessWidget {
  const _LinhaChave({
    required this.icone,
    required this.titulo,
    this.detalhe,
    required this.valor,
    required this.mudar,
  });
  final IconData icone;
  final String titulo;
  final String? detalhe;
  final Stream<bool> valor;
  final Future<void> Function(bool) mudar;

  @override
  Widget build(BuildContext context) => StreamBuilder<bool>(
    stream: valor,
    builder: (context, snap) {
      final ligado = snap.data ?? false;
      return _Linha(
        icone: icone,
        titulo: titulo,
        detalhe: detalhe,
        // O Switch M3 ocupa 40 de altura; o trilho de 32 é o que o quadro mede.
        fim: SizedBox(
          width: 52,
          height: 32,
          child: OverflowBox(
            maxHeight: 40,
            child: Switch(
              value: ligado,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onChanged: snap.hasData ? mudar : null,
            ),
          ),
        ),
        onTap: snap.hasData ? () => mudar(!ligado) : null,
      );
    },
  );
}

class _Linha extends StatelessWidget {
  const _Linha({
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

class _CardAvisoRecompra extends StatelessWidget {
  const _CardAvisoRecompra();

  Future<void> _mudar(BuildContext context, int atual) async {
    final banco = BancoScope.of(context);
    var dias = atual;
    final ok = await dialogoPadrao(
      context,
      titulo: 'Avisar com quantos dias?',
      texto:
          'O aviso de recompra aparece quando o remédio durar isso ou menos.',
      conteudo: StatefulBuilder(
        builder: (context, setState) => Contador(
          valor: '$dias',
          espaco: 16,
          larguraValor: 72,
          onMenos: dias > 1 ? () => setState(() => dias--) : null,
          onMais: dias < 30 ? () => setState(() => dias++) : null,
        ),
      ),
      acao: 'Salvar',
    );
    if (ok) await banco.mudarDiasAviso(dias);
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<int>(
    stream: BancoScope.of(context).watchDiasAviso(),
    builder: (context, snap) {
      final dias = snap.data ?? 7;
      return _Linha(
        icone: Icons.shopping_cart_outlined,
        titulo: 'Aviso de recompra',
        detalhe: dias == 1 ? 'Quando faltar 1 dia' : 'Quando faltar $dias dias',
        fim: const Icon(Icons.chevron_right),
        onTap: snap.hasData ? () => _mudar(context, dias) : null,
      );
    },
  );
}
