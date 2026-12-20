import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/doses.dart';
import '../../core/estoque.dart';
import '../../core/formato.dart';
import '../../core/tipo.dart';
import '../../core/widgets.dart';

class CompraFormPage extends StatefulWidget {
  const CompraFormPage({super.key, this.remedioId, this.compra});
  final int? remedioId;
  final Compra? compra;

  @override
  State<CompraFormPage> createState() => _CompraFormPageState();
}

class _CompraFormPageState extends State<CompraFormPage> {
  final _chave = GlobalKey<FormState>();
  late final _c = widget.compra;
  late final _porEmbalagem = TextEditingController(
    text: switch (_c?.porEmbalagem) {
      final p? => numeroTexto(p),
      null => null,
    },
  );
  late final _valor = TextEditingController(
    text: switch (_c?.valorCentavos) {
      final c? => moeda(c).replaceAll(RegExp(r'[^\d,.]'), ''),
      null => null,
    },
  );
  late final _dataTexto = TextEditingController(text: dataBr(_data));
  late int? _remedioId = _c?.remedioId ?? widget.remedioId;
  late Embalagem? _embalagem = switch (_c?.embalagem) {
    final e? => Embalagem.de(e),
    null => null,
  };
  late int _embalagens = _c?.embalagens ?? 1;
  late DateTime _data = _c?.data ?? relogio();

  @override
  void initState() {
    super.initState();
    _porEmbalagem.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _porEmbalagem.dispose();
    _valor.dispose();
    _dataTexto.dispose();
    super.dispose();
  }

  Future<void> _escolherData() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2000),
      lastDate: relogio(),
    );
    if (d == null) return;
    _data = d;
    _dataTexto.text = dataBr(d);
  }

  double? get _porNumero =>
      double.tryParse(_porEmbalagem.text.trim().replaceAll(',', '.'));

  double _total(Remedio r, Embalagem e) {
    if (e == Embalagem.avulso) return _embalagens.toDouble();
    final por = _porNumero ?? 0;
    final gotas = r.tipoRemedio == Tipo.gotas ? r.gotasPorMl : 1;
    return _embalagens * por * gotas;
  }

  bool _salvando = false;

  Future<void> _salvar(Remedio r, Embalagem e) async {
    if (_salvando || !_chave.currentState!.validate()) return;
    _salvando = true;
    final banco = BancoScope.of(context);
    final c = ComprasCompanion(
      remedioId: Value(r.id),
      quantidade: Value(_total(r, e)),
      embalagem: Value(e.name),
      embalagens: Value(_embalagens),
      porEmbalagem: Value(e == Embalagem.avulso ? null : _porNumero),
      valorCentavos: Value(centavosDe(_valor.text)),
      data: Value(_data),
    );
    final compra = _c;
    if (compra == null) {
      await banco.into(banco.compras).insert(c);
    } else {
      await (banco.update(
        banco.compras,
      )..where((t) => t.id.equals(compra.id))).write(c);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _apagar(Compra compra) async {
    final banco = BancoScope.of(context);
    final ok = await dialogoPadrao(
      context,
      acao: 'Apagar',
      perigo: true,
      titulo: 'Apagar a compra de ${dataBr(compra.data).substring(0, 5)}?',
      texto: 'O estoque e o gasto do mês diminuem.',
    );
    if (!ok) return;
    await (banco.delete(
      banco.compras,
    )..where((t) => t.id.equals(compra.id))).go();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final banco = BancoScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_c == null ? 'Registrar compra' : 'Editar compra'),
      ),
      body: Form(
        key: _chave,
        child: StreamBuilder<List<Remedio>>(
          stream: banco.select(banco.remedios).watch(),
          builder: (context, snap) {
            final remedios = snap.data ?? const <Remedio>[];
            final r = remedios.where((r) => r.id == _remedioId).firstOrNull;
            final tipo = r?.tipoRemedio ?? Tipo.comprimido;
            final e = tipo.embalagens.contains(_embalagem)
                ? _embalagem!
                : tipo.embalagens.first;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              children: [
                ListaSuspensa<int>(
                  rotulo: 'Remédio',
                  valor: _remedioId,
                  itens: {for (final r in remedios) r.id: r.nome},
                  onChanged: (v) => setState(() => _remedioId = v),
                  validator: (v) => v == null ? 'Escolha o remédio' : null,
                ),
                ListaSuspensa<Embalagem>(
                  rotulo: 'Embalagem',
                  valor: e,
                  itens: {for (final e in tipo.embalagens) e: e.rotulo},
                  onChanged: (v) => setState(() => _embalagem = v),
                ),
                LinhaContador(
                  rotulo: 'Quantidade',
                  contador: Contador(
                    valor: '$_embalagens',
                    onMenos: _embalagens > 1
                        ? () => setState(() => _embalagens--)
                        : null,
                    onMais: () => setState(() => _embalagens++),
                  ),
                ),
                if (e != Embalagem.avulso)
                  CampoRotulado(
                    rotulo: e == Embalagem.frasco
                        ? 'ml por frasco'
                        : '${tipo.plural[0].toUpperCase()}${tipo.plural.substring(1)} '
                              'por ${e.rotulo.toLowerCase()}',
                    child: TextFormField(
                      controller: _porEmbalagem,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (_) =>
                          (_porNumero ?? 0) > 0 ? null : 'Digite a quantidade',
                    ),
                  ),
                if (r != null && _total(r, e) > 0)
                  _InfoEstoque(
                    remedio: r,
                    total: _total(r, e),
                    nova: _c == null,
                    frasco: tipo == Tipo.gotas
                        ? '${numeroTexto(_porNumero ?? 0)} ml × '
                              '${r.gotasPorMl} gotas por ml'
                        : null,
                  ),
                CampoRotulado(
                  rotulo: 'Valor pago',
                  child: TextFormField(
                    controller: _valor,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(prefixText: r'R$ '),
                    validator: (v) =>
                        (v?.trim() ?? '').isNotEmpty && centavosDe(v!) == null
                        ? 'Valor inválido'
                        : null,
                  ),
                ),
                CampoRotulado(
                  rotulo: 'Data',
                  child: TextFormField(
                    controller: _dataTexto,
                    readOnly: true,
                    onTap: _escolherData,
                  ),
                ),
                if (_c case final compra?)
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Apagar compra'),
                    onPressed: () => _apagar(compra),
                  ),
              ].separados(16),
            );
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: StreamBuilder<List<Remedio>>(
            stream: banco.select(banco.remedios).watch(),
            builder: (context, snap) {
              final r = snap.data?.where((r) => r.id == _remedioId).firstOrNull;
              final tipo = r?.tipoRemedio ?? Tipo.comprimido;
              final e = tipo.embalagens.contains(_embalagem)
                  ? _embalagem!
                  : tipo.embalagens.first;
              return FilledButton(
                onPressed: () =>
                    r == null ? _chave.currentState!.validate() : _salvar(r, e),
                child: const Text('Salvar compra'),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _InfoEstoque extends StatelessWidget {
  const _InfoEstoque({
    required this.remedio,
    required this.total,
    required this.nova,
    this.frasco,
  });
  final Remedio remedio;
  final double total;
  final bool nova;
  final String? frasco;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return StreamBuilder<double>(
      stream: BancoScope.of(context).watchConsumoPorDia(remedio.id),
      builder: (context, snap) {
        final consumo = snap.data ?? 0;
        final segunda = !nova
            ? null
            : frasco ??
                  (consumo > 0
                      ? 'Cobre ${(total / consumo).floor()} dias '
                            '(${doseTexto(consumo, remedio.tipoRemedio)} por dia)'
                      : null);
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: tema.colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text.rich(
            TextSpan(
              style: tema.textTheme.titleSmall?.copyWith(
                color: tema.colorScheme.onPrimaryContainer,
              ),
              children: [
                TextSpan(
                  text: nova ? 'Entra no estoque: ' : 'Entrou no estoque: ',
                ),
                TextSpan(
                  text: quantidadeTexto(total, remedio.tipoRemedio),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (segunda != null) TextSpan(text: '\n$segunda'),
              ],
            ),
          ),
        );
      },
    );
  }
}
