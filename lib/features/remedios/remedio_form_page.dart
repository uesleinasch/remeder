import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';

import '../../core/banco.dart';
import '../../core/banco_scope.dart';
import '../../core/caixa.dart';
import '../../core/estoque.dart';
import '../../core/formato.dart';
import '../../core/foto.dart';
import '../../core/tipo.dart';
import '../../core/widgets.dart';
import 'horarios_page.dart';
import 'ler_codigo_page.dart';

const _intervalos = [1, 2, 3, 4, 6, 8, 12, 24];
const _maximos = [1, 2, 3, 4, 5, 6, 8];

class RemedioFormPage extends StatefulWidget {
  const RemedioFormPage({super.key, this.remedio});
  final Remedio? remedio;

  @override
  State<RemedioFormPage> createState() => _RemedioFormPageState();
}

class _RemedioFormPageState extends State<RemedioFormPage> {
  final _chave = GlobalKey<FormState>();
  late final _r = widget.remedio;
  late final _nome = TextEditingController(text: _r?.nome);
  late Tipo _tipo = _r?.tipoRemedio ?? Tipo.comprimido;
  late final _partes = RegExp(r'^\s*([\d.,]*)\s*(.*?)\s*$')
      .firstMatch(_r?.dosagem ?? '')!;
  late final _dosagem = TextEditingController(text: _partes[1]);
  late String _unidade = _tipo.unidadesDosagem.contains(_partes[2])
      ? _partes[2]!
      : _tipo.unidadesDosagem.first;
  late bool _podePartir = _r?.podePartir ?? false;
  late final _gotasPorMl = TextEditingController(
    text: '${_r?.gotasPorMl ?? 20}',
  );
  late bool _seNecessario = _r?.seNecessario ?? false;
  late double _dose = _r?.doseSeNecessario ?? 1;
  late int? _intervalo = _r?.intervaloMinHoras;
  late int? _maximo = _r?.maxPorDia;
  double _estoque = 0;
  late String? _foto = _r?.fotoPath;
  bool _tipoTravado = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final r = _r;
    if (r == null) return;
    BancoScope.of(context).temMovimento(r.id).then((v) {
      if (mounted && v != _tipoTravado) setState(() => _tipoTravado = v);
    });
  }

  @override
  void dispose() {
    _nome.dispose();
    _dosagem.dispose();
    _gotasPorMl.dispose();
    super.dispose();
  }

  double get _passo => _tipo.passo(podePartir: _podePartir);

  void _trocarTipo(Tipo? t) {
    if (t == null) return;
    setState(() {
      _tipo = t;
      if (!t.unidadesDosagem.contains(_unidade)) {
        _unidade = t.unidadesDosagem.first;
      }
      _dose = (_dose / _passo).round().clamp(1, 1000) * _passo;
      _estoque = (_estoque / _passo).floor() * _passo;
    });
  }

  bool _salvando = false;

  Future<void> _salvar() async {
    if (_salvando || !_chave.currentState!.validate()) return;
    _salvando = true;
    final banco = BancoScope.of(context);
    final numero = _dosagem.text.trim();
    final c = RemediosCompanion(
      nome: Value(_nome.text.trim()),
      dosagem: Value(numero.isEmpty ? null : '$numero $_unidade'),
      tipo: Value(_tipo.name),
      podePartir: Value(_tipo == Tipo.comprimido && _podePartir),
      gotasPorMl: Value(int.tryParse(_gotasPorMl.text.trim()) ?? 20),
      seNecessario: Value(_seNecessario),
      doseSeNecessario: Value(_dose),
      intervaloMinHoras: Value(_seNecessario ? _intervalo : null),
      maxPorDia: Value(_seNecessario ? _maximo : null),
      fotoPath: Value(_foto),
    );
    final r = _r;
    if (r == null) {
      final novo = await banco.into(banco.remedios).insertReturning(c);
      if (_estoque > 0) await banco.ajustarEstoque(novo.id, 0, _estoque);
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => HorariosPage(remedio: novo)),
        );
      }
      return;
    }
    await (banco.update(
      banco.remedios,
    )..where((t) => t.id.equals(r.id))).write(c);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _apagar(Remedio r) async {
    final banco = BancoScope.of(context);
    final ok = await dialogoPadrao(
      context,
      acao: 'Apagar',
      perigo: true,
      titulo: 'Apagar ${r.nome}?',
      texto:
          'Os horários, o histórico e as compras deste remédio também '
          'serão apagados.',
    );
    if (!ok) return;
    await (banco.delete(banco.remedios)..where((t) => t.id.equals(r.id))).go();
    if (mounted) Navigator.of(context).popUntil((rota) => rota.isFirst);
  }

  Future<void> _tirarFoto() async {
    final caminho = await tirarFoto();
    if (caminho != null && mounted) setState(() => _foto = caminho);
  }

  Future<void> _lerCodigo() async {
    final caixa = await Navigator.of(context)
        .push<Caixa>(MaterialPageRoute(builder: (_) => const LerCodigoPage()));
    if (caixa == null || !mounted) return;
    _trocarTipo(caixa.tipo);
    setState(() {
      _nome.text = caixa.nome;
      if (_tipo.unidadesDosagem.contains(caixa.unidade)) {
        _dosagem.text = caixa.dosagem!;
        _unidade = caixa.unidade!;
      }
    });
  }

  String? _escolha(Object? v) => _seNecessario && v == null ? 'Escolha' : null;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final sm = tema.textTheme.bodyMedium?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
    );
    final r = _r;
    return Scaffold(
      appBar: AppBar(
        title: Text(r == null ? 'Novo remédio' : 'Editar remédio'),
      ),
      body: Form(
        key: _chave,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          children: [
            if (r == null)
              OutlinedButton.icon(
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Ler código da caixa'),
                onPressed: _lerCodigo,
              ),
            CampoRotulado(
              rotulo: 'Nome',
              child: TextFormField(
                controller: _nome,
                textCapitalization: TextCapitalization.sentences,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Digite o nome' : null,
              ),
            ),
            ListaSuspensa<Tipo>(
              rotulo: 'Tipo',
              valor: _tipo,
              itens: {for (final t in Tipo.values) t: t.rotulo},
              onChanged: _tipoTravado ? null : _trocarTipo,
            ),
            if (_tipoTravado)
              const Dica(
                'Não dá para trocar: já tem compra e doses.',
                icone: Icons.lock_outline,
              ),
            _LinhaDosagem(
              dosagem: CampoRotulado(
                rotulo: 'Dosagem',
                child: TextFormField(
                  controller: _dosagem,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
              unidade: ListaSuspensa<String>(
                rotulo: 'Unidade',
                valor: _unidade,
                itens: {for (final u in _tipo.unidadesDosagem) u: u},
                onChanged: (u) => setState(() => _unidade = u ?? _unidade),
              ),
            ),
            if (_tipo == Tipo.comprimido) ...[
              LinhaChave(
                texto: 'Pode partir o comprimido?',
                valor: _podePartir,
                onChanged: (v) => setState(() {
                  _podePartir = v;
                  _estoque = (_estoque / _passo).floor() * _passo;
                }),
              ),
              const Dica(
                'Confira na bula: revestido ou de liberação prolongada não se parte.',
              ),
            ],
            if (_tipo == Tipo.gotas) ...[
              CampoRotulado(
                rotulo: 'Gotas por ml',
                child: TextFormField(
                  controller: _gotasPorMl,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final n = int.tryParse(v?.trim() ?? '');
                    return n == null || n < 1 ? 'Digite as gotas por ml' : null;
                  },
                ),
              ),
              const Dica('Veja na bula. Muda de remédio para remédio.'),
            ],
            if (r == null) ...[
              LinhaContador(
                rotulo: 'Tenho agora',
                contador: Contador(
                  valor: doseTexto(_estoque, _tipo),
                  onMenos: _estoque > 0
                      ? () => setState(() => _estoque -= _passo)
                      : null,
                  onMais: () => setState(() => _estoque += _passo),
                ),
              ),
              const Dica(
                'Conte o que tem em casa. As próximas compras somam a isso.',
              ),
            ],
            LinhaChave(
              texto: 'Também uso quando preciso',
              valor: _seNecessario,
              onChanged: (v) => setState(() => _seNecessario = v),
            ),
            if (!_seNecessario)
              const Dica('Para crise, dor ou desconforto, além dos horários.'),
            if (_seNecessario) ...[
              LinhaContador(
                rotulo: 'Dose',
                contador: Contador(
                  valor: doseTexto(_dose, _tipo),
                  onMenos: _dose > _passo
                      ? () => setState(() => _dose -= _passo)
                      : null,
                  onMais: () => setState(() => _dose += _passo),
                ),
              ),
              ListaSuspensa<int>(
                rotulo: 'Intervalo mínimo',
                valor: _intervalo,
                itens: {
                  for (final h in _intervalos)
                    h: h == 1 ? '1 hora' : '$h horas',
                },
                onChanged: (v) => setState(() => _intervalo = v),
                validator: _escolha,
              ),
              ListaSuspensa<int>(
                rotulo: 'Máximo por dia',
                valor: _maximo,
                itens: {
                  for (final n in _maximos) n: n == 1 ? '1 dose' : '$n doses',
                },
                onChanged: (v) => setState(() => _maximo = v),
                validator: _escolha,
              ),
              const Dica('Use o que está na receita.'),
            ],
            InkWell(
              onTap: _tirarFoto,
              borderRadius: BorderRadius.circular(12),
              child: Row(
                spacing: 12,
                children: [
                  FotoRemedio(
                    icone: Icons.photo_camera_outlined,
                    caminho: _foto,
                  ),
                  Expanded(
                    child: _foto == null
                        ? Text('Foto da caixa (opcional)', style: sm)
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Foto da caixa',
                                style: tema.textTheme.bodyLarge,
                              ),
                              Text('Toque para tirar outra', style: sm),
                            ],
                          ),
                  ),
                ],
              ),
            ),
            if (r != null)
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: tema.colorScheme.error,
                ),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Apagar remédio'),
                onPressed: () => _apagar(r),
              ),
          ].separados(16),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(onPressed: _salvar, child: const Text('Salvar')),
        ),
      ),
    );
  }
}

class _LinhaDosagem extends StatelessWidget {
  const _LinhaDosagem({required this.dosagem, required this.unidade});
  final Widget dosagem;
  final Widget unidade;

  @override
  Widget build(BuildContext context) => textoGrande(context)
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [dosagem, unidade],
        )
      : Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(child: dosagem),
            SizedBox(width: 120, child: unidade),
          ],
        );
}
