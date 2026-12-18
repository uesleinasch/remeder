import 'package:drift/drift.dart' show BooleanExpressionOperators, InsertMode;
import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/doses.dart';
import '../../core/formato.dart';
import '../../core/widgets.dart';

class ChipEstado extends StatelessWidget {
  const ChipEstado(this.estado, {super.key});
  final EstadoDose estado;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final (icone, texto, fundo, frente) = switch (estado) {
      EstadoDose.atrasada => (
        Icons.warning_amber,
        'Atrasada',
        c.error,
        c.onError,
      ),
      EstadoDose.pendente => (
        Icons.schedule_outlined,
        'Pendente',
        c.secondaryContainer,
        c.onSurface,
      ),
      EstadoDose.tomada => (
        Icons.check,
        'Tomada',
        c.primaryContainer,
        c.onSurface,
      ),
      EstadoDose.esquecida => (
        Icons.cancel_outlined,
        'Esquecida',
        c.errorContainer,
        c.onSurface,
      ),
      EstadoDose.pulada => (
        Icons.skip_next_outlined,
        'Pulada',
        c.surfaceContainerHighest,
        c.onSurface,
      ),
    };
    return Selo(icone: icone, texto: texto, fundo: fundo, frente: frente);
  }
}

Future<void> registrarComDesfazer(
  BuildContext context,
  DoseDoDia d, {
  bool pulada = false,
}) async {
  final banco = BancoScope.of(context);
  await banco.registrarDose(d.horario.id, d.previstaPara, pulada: pulada);
  if (!context.mounted) return;
  final feito = pulada ? 'pulada' : 'tomada';
  avisarComDesfazer(context, '${d.remedio.nome} $feito', () async {
    final dose =
        await (banco.select(banco.doses)..where(
              (x) =>
                  x.horarioId.equals(d.horario.id) &
                  x.previstaPara.equals(d.previstaPara),
            ))
            .getSingleOrNull();
    if (dose != null) await banco.desfazerDose(dose.id);
  });
}

Future<void> desfazerComDesfazer(BuildContext context, DoseDoDia d) async {
  final banco = BancoScope.of(context);
  final dose = d.dose!;
  await banco.desfazerDose(dose.id);
  if (!context.mounted) return;
  avisarComDesfazer(context, 'Registro desfeito', () async {
    await banco.into(banco.doses).insert(dose, mode: InsertMode.insertOrIgnore);
  });
}

String detalheDose(DoseDoDia d) => [
  d.remedio.dosagem,
  quantidadeTexto(d.horario.unidadesPorDose, d.remedio.tipoRemedio),
].whereType<String>().join(' · ');

class DoseCard extends StatelessWidget {
  const DoseCard({
    super.key,
    required this.dose,
    required this.agora,
    required this.onAbrir,
  });
  final DoseDoDia dose;
  final DateTime agora;
  final VoidCallback onAbrir;

  @override
  Widget build(BuildContext context) {
    final estado = dose.estado(agora);
    final r = dose.remedio;
    final detalhe = detalheDose(dose);
    final tema = Theme.of(context);
    return Card(
      color: estado == EstadoDose.atrasada
          ? tema.colorScheme.errorContainer
          : null,
      child: InkWell(
        onTap: onAbrir,
        customBorder: Theme.of(context).cardTheme.shape,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              LinhaAdaptavel(
                inicio: FotoRemedio(caminho: r.fotoPath),
                meio: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.nome, style: tema.textTheme.titleMedium),
                    Text(
                      detalhe,
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                fim: Text(
                  horaTexto(dose.horario.minutoDoDia),
                  style: tema.textTheme.titleMedium,
                ),
              ),
              ChipEstado(estado),
              if (!dose.registrada)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.check),
                    label: const Text('Tomei'),
                    onPressed: () => registrarComDesfazer(context, dose),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
