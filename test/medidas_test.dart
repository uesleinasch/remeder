import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remeder/app.dart';
import 'package:remeder/core/backup.dart';
import 'package:remeder/core/banco.dart';
import 'package:remeder/core/banco_scope.dart';
import 'package:remeder/core/caixa.dart';
import 'package:remeder/core/clima.dart';
import 'package:remeder/core/doses.dart';
import 'package:remeder/core/estoque.dart';
import 'package:remeder/core/foto.dart';
import 'package:remeder/core/permissoes.dart';
import 'package:remeder/core/semaforo.dart';
import 'package:remeder/core/tipo.dart';
import 'package:remeder/core/viagem.dart';
import 'package:remeder/core/widgets.dart';
import 'package:remeder/features/viagem/viagem_detalhe_page.dart';

import 'widget_test.dart' show abrir, assentar, fechar;

final _agora = DateTime(2026, 12, 17, 12, 5);
const _cor = (
  primary: Color(0xFF0B6E4F),
  onSurfaceVariant: Color(0xFF404943),
  error: Color(0xFFB3261E),
  inversePrimary: Color(0xFF9BD5B4),
);

Future<void> _carregarFontes() async {
  final dir =
      '${File(Platform.resolvedExecutable).parent.parent.parent.path}/material_fonts';
  Future<ByteData> ler(String f) async =>
      ByteData.sublistView(await File('$dir/$f').readAsBytes());
  await (FontLoader('Roboto')
        ..addFont(ler('Roboto-Regular.ttf'))
        ..addFont(ler('Roboto-Medium.ttf'))
        ..addFont(ler('Roboto-Bold.ttf')))
      .load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(ler('MaterialIcons-Regular.otf'))).load();
}

Future<void> _semear(Banco db) async {
  RemediosCompanion remedio(String nome, String dose, {bool partir = false}) =>
      RemediosCompanion.insert(
        nome: nome,
        dosagem: Value(dose),
        podePartir: Value(partir),
      );
  final los = await db
      .into(db.remedios)
      .insert(remedio('Losartana', '50 mg', partir: true));
  final met = await db
      .into(db.remedios)
      .insert(remedio('Metformina', '850 mg'));
  Future<int> horario(int r, int minuto) => db
      .into(db.horarios)
      .insert(
        HorariosCompanion.insert(
          remedioId: r,
          minutoDoDia: minuto,
          validoDesde: Value(DateTime(2026, 12, 16)),
        ),
      );
  final h8 = await horario(los, 8 * 60);
  final h20 = await horario(los, 20 * 60);
  final h12 = await horario(met, 12 * 60);
  Future<void> compra(double qtd, int valor, DateTime data) => db
      .into(db.compras)
      .insert(
        ComprasCompanion.insert(
          remedioId: met,
          quantidade: qtd,
          porEmbalagem: Value(qtd),
          valorCentavos: Value(valor),
          data: data,
        ),
      );
  await compra(42, 1850, DateTime(2026, 12, 2));
  await compra(30, 4980, DateTime(2026, 11, 5));
  await db.registrarDose(h12, DateTime(2026, 12, 17, 12));
  await db.registrarDose(h8, DateTime(2026, 12, 16, 8));
  await db.registrarDose(h20, DateTime(2026, 12, 16, 20), pulada: true);
}

Future<Banco> _tela(
  WidgetTester t, {
  double escala = 1,
  bool vazio = false,
}) async {
  t.view.physicalSize = const Size(360, 720);
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = escala;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  return abrir(t, semear: vazio ? null : _semear);
}

Future<void> _ir(WidgetTester t, String texto) async {
  if (find.text(texto).hitTestable().evaluate().isEmpty) {
    await t.scrollUntilVisible(
      find.text(texto),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pump();
  }
  await t.tap(find.text(texto).first);
  await assentar(t);
}

Finder _txt(String s) => find.text(s).last;

Iterable<String> _palavrasPartidas(WidgetTester t) sync* {
  for (final e in find.byType(RichText).hitTestable().evaluate()) {
    final p = e.renderObject! as RenderParagraph;
    if (p.hasSize &&
        p.size.width + 0.5 < p.getMinIntrinsicWidth(double.infinity)) {
      yield p.text.toPlainText();
    }
  }
}

typedef _Caminho = Future<void> Function(WidgetTester t);

Future<void> _semearViagens(
  WidgetTester t, {
  bool mala = false,
  bool passadas = false,
  bool longe = false,
}) async {
  final banco = BancoScope.of(t.element(find.byType(Navegacao)));
  ViagensCompanion viagem(
    int id,
    String? destino,
    DateTime ida,
    DateTime volta, [
    String? notas,
  ]) => ViagensCompanion.insert(
    id: Value(id),
    destino: Value(destino),
    ida: ida,
    volta: volta,
    anotacoes: Value(notas),
  );
  // Um batch só: várias escritas seguidas no runAsync travam o teste.
  await t.runAsync(
    () => banco.batch((b) {
      b.insert(
        banco.viagens,
        viagem(
          1,
          'Florianópolis',
          longe ? DateTime(2027, 3, 10) : DateTime(2026, 12, 20),
          longe ? DateTime(2027, 3, 17) : DateTime(2026, 12, 27),
          'Levar o cartão do plano de saúde.',
        ),
      );
      if (passadas) {
        b.insert(
          banco.viagens,
          viagem(2, 'Campinas', DateTime(2026, 10, 5), DateTime(2026, 10, 8)),
        );
        b.insert(
          banco.viagens,
          viagem(3, null, DateTime(2026, 7, 12), DateTime(2026, 7, 14)),
        );
      }
      if (!mala) return;
      // Losartana (1) com compra que deixa 12 na ida, como no quadro; Metformina (2) na mala.
      b.insert(
        banco.compras,
        ComprasCompanion.insert(
          remedioId: 1,
          quantidade: 19,
          data: DateTime(2026, 12, 17),
        ),
      );
      b.insert(
        banco.malas,
        MalasCompanion.insert(
          viagemId: 1,
          remedioId: 2,
          naMala: const Value(true),
        ),
      );
    }),
  );
  await assentar(t);
}

Future<void> _abrirViagens(WidgetTester t) async {
  await t.tap(find.byTooltip('Viagens'));
  await assentar(t);
}

Future<void> _t20(WidgetTester t, {bool longe = false}) async {
  await _semearViagens(t, mala: true, longe: longe);
  await _abrirViagens(t);
  await _ir(t, 'Florianópolis');
}

Future<void> _t12b(WidgetTester t) async {
  await _semearViagens(t);
  await _abrirViagens(t);
  await _ir(t, 'Florianópolis');
  await _ir(t, 'Editar viagem');
}

Future<Viagem> _aViagem(WidgetTester t, Banco db) async =>
    (await t.runAsync(() => db.select(db.viagens).get()))!.first;

Future<void> _semPermissoes(WidgetTester t) async {
  const faltam = {Permissao.alarme, Permissao.bateria};
  lerFaltando = () async => faltam;
  permissoesFaltando.value = faltam;
  await assentar(t);
}

Future<void> _t3(WidgetTester t) => _ir(t, 'Remédios');

final _pasta = Directory.systemTemp.createTempSync('medidas');
final _dataBackup = DateTime(2026, 12, 17, 9, 30);

Future<void> _gravarDataBackup(Banco b) => b
    .into(b.preferencias)
    .insertOnConflictUpdate(
      PreferenciasCompanion.insert(
        id: const Value(1),
        ultimoBackup: Value(_dataBackup),
      ),
    );

Future<void> _t16(WidgetTester t, {bool comData = true}) async {
  if (comData) {
    await t.runAsync(
      () => _gravarDataBackup(BancoScope.of(t.element(find.byType(Navegacao)))),
    );
  }
  await _ir(t, 'Ajustes');
  await _ir(t, 'Backup dos dados');
}

Future<void> _escolher(WidgetTester t, {bool backup = true}) async {
  final caminho = await t.runAsync(() async {
    if (!backup) {
      return (File('${_pasta.path}/nota.txt')..writeAsStringSync('oi')).path;
    }
    final arquivo = File('${_pasta.path}/bk.db');
    if (arquivo.existsSync()) arquivo.deleteSync();
    final copia = Banco(NativeDatabase(arquivo));
    await copia
        .into(copia.remedios)
        .insert(RemediosCompanion.insert(nome: 'Dipirona'));
    await _gravarDataBackup(copia);
    await copia.close();
    return arquivo.path;
  });
  escolherArquivo = (destino) async {
    File(caminho!).copySync(destino);
    return destino;
  };
  await t.tap(find.text('Restaurar backup'));
  for (var i = 0; i < 3; i++) {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await assentar(t);
  }
}

ValueChanged<String>? _lerCodigo;
VoidCallback? _negarCamera;
Future<void> _t9(WidgetTester t) async {
  await _t3(t);
  await _ir(t, 'Adicionar remédio');
  await _ir(t, 'Ler código da caixa');
}

Future<void> _t4(WidgetTester t) async {
  await _t3(t);
  await _ir(t, 'Losartana');
}

Future<void> _dipirona(WidgetTester t) async {
  final banco = BancoScope.of(t.element(find.byType(Navegacao)));
  const id = 99;
  await t.runAsync(
    () => banco.batch((b) {
      b.insert(
        banco.remedios,
        RemediosCompanion.insert(
          id: const Value(id),
          nome: 'Dipirona',
          dosagem: const Value('500 mg/ml'),
          tipo: const Value('gotas'),
          seNecessario: const Value(true),
          doseSeNecessario: const Value(20),
          intervaloMinHoras: const Value(6),
          maxPorDia: const Value(4),
        ),
      );
      b.insert(
        banco.compras,
        ComprasCompanion.insert(
          remedioId: id,
          quantidade: 400,
          embalagem: const Value('frasco'),
          porEmbalagem: const Value(20),
          data: DateTime(2026, 12, 1),
        ),
      );
      b.insert(
        banco.dosesExtras,
        DosesExtrasCompanion.insert(
          remedioId: id,
          quantidade: 20,
          tomadaEm: DateTime(2026, 12, 17, 8, 10),
          motivo: const Value('Dor'),
        ),
      );
    }),
  );
  await assentar(t);
}

Future<void> _t4c(WidgetTester t) async {
  final banco = BancoScope.of(t.element(find.byType(Navegacao)));
  const id = 98;
  await t.runAsync(
    () => banco.batch((b) {
      b.insert(
        banco.remedios,
        RemediosCompanion.insert(id: const Value(id), nome: 'Sinvastatina'),
      );
      b.insert(
        banco.ajustesEstoque,
        AjustesEstoqueCompanion.insert(
          remedioId: id,
          diferenca: 30,
          data: DateTime(2026, 12, 17),
        ),
      );
    }),
  );
  await assentar(t);
  await _t3(t);
  await _ir(t, 'Sinvastatina');
}

Future<void> _t4b(WidgetTester t) async {
  await _dipirona(t);
  await _t3(t);
  await _ir(t, 'Dipirona');
}

final Map<String, (_Caminho, bool)> _telas = {
  'T1e': (_dipirona, false),
  'T4b': (_t4b, false),
  'T4c': (_t4c, false),
  'T1f': (
    (t) async {
      final banco = BancoScope.of(t.element(find.byType(Navegacao)));
      await t.runAsync(
        () => banco
            .into(banco.remedios)
            .insert(
              RemediosCompanion.insert(
                nome: 'Dipirona',
                tipo: const Value('gotas'),
                seNecessario: const Value(true),
              ),
            ),
      );
      await assentar(t);
    },
    true,
  ),
  'T17c': (
    (t) async {
      await _dipirona(t);
      final banco = BancoScope.of(t.element(find.byType(Navegacao)));
      await t.runAsync(
        () => banco
            .into(banco.remedios)
            .insert(
              RemediosCompanion.insert(
                nome: 'Paracetamol',
                seNecessario: const Value(true),
              ),
            ),
      );
      await assentar(t);
      await t.scrollUntilVisible(
        find.text('Tomar dose extra'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await _ir(t, 'Tomar dose extra');
    },
    false,
  ),
  'T17': (
    (t) async {
      await _t4b(t);
      await _ir(t, 'Tomar dose extra');
    },
    false,
  ),
  'T17b': (
    (t) async {
      await _t4b(t);
      await _ir(t, 'Tomar dose extra');
      await _ir(t, 'Registrar');
    },
    false,
  ),
  'T1': ((t) => _semearViagens(t), false),
  'T1b': ((t) => _ir(t, 'Tomei'), false),
  'T1c': ((_) async {}, true),
  'T2': ((t) => _ir(t, 'Losartana'), false),
  'T2b': (
    (t) async {
      await _ir(t, 'Tomei');
      ScaffoldMessenger.of(t.element(find.byType(Navegacao)))
          .removeCurrentSnackBar();
      await assentar(t);
      await _ir(t, 'Losartana');
    },
    false,
  ),
  'T2c': (
    (t) async {
      final banco = BancoScope.of(t.element(find.byType(Navegacao)));
      await _ir(t, 'Losartana');
      await t.runAsync(
        () =>
            (banco.update(banco.horarios)
                  ..where((h) => h.minutoDoDia.equals(8 * 60)))
                .write(const HorariosCompanion(minutoDoDia: Value(9 * 60))),
      );
      await assentar(t);
    },
    false,
  ),
  'T3': (_t3, false),
  'T3c': (_t3, true),
  'T4': (_t4, false),
  'T5': (
    (t) async {
      await _t3(t);
      await _ir(t, 'Adicionar remédio');
    },
    false,
  ),
  'T5e': (
    (t) async {
      final foto = File('test/fixtures/caixa.png').absolute.path;
      tirarFoto = () async => foto;
      await _t3(t);
      await _ir(t, 'Adicionar remédio');
      // Carrega a imagem fora da zona falsa antes de a tela pedir por ela.
      await t.runAsync(
        () => precacheImage(
          FileImage(File(foto)),
          t.element(find.byType(Scaffold).last),
        ),
      );
      await _ir(t, 'Foto da caixa (opcional)');
    },
    false,
  ),
  'T5b': (
    (t) async {
      await _t4(t);
      await _ir(t, 'Editar remédio');
    },
    false,
  ),
  'T5c': (
    (t) async {
      await _t4(t);
      await _ir(t, 'Editar remédio');
      await _ir(t, 'Apagar remédio');
    },
    false,
  ),
  'T5d': (
    (t) async {
      await _t3(t);
      await _ir(t, 'Adicionar remédio');
      await _ir(t, 'Comprimido');
      await _ir(t, 'Gotas');
      await _ir(t, 'Também uso quando preciso');
      await t.drag(find.byType(Scrollable).first, const Offset(0, 1000));
      await assentar(t);
    },
    false,
  ),
  'T6': (
    (t) async {
      await _t4(t);
      await _ir(t, 'Mudar horários');
    },
    false,
  ),
  'T6b': (
    (t) async {
      await _t4(t);
      await _ir(t, 'Mudar horários');
      await t.tap(find.byTooltip('Apagar horário').last);
      await assentar(t);
    },
    false,
  ),
  'T7': (
    (t) async {
      await _t4(t);
      await _ir(t, 'Comprar');
    },
    false,
  ),
  'T7b': (
    (t) async {
      await _ir(t, 'Compras');
      await _ir(t, '42 comprimidos');
    },
    false,
  ),
  'T7c': (
    (t) async {
      final banco = BancoScope.of(t.element(find.byType(Navegacao)));
      await t.runAsync(
        () => banco
            .into(banco.remedios)
            .insert(
              RemediosCompanion.insert(
                nome: 'Dipirona',
                dosagem: const Value('500 mg/ml'),
                tipo: const Value('gotas'),
              ),
            ),
      );
      await _t3(t);
      await _ir(t, 'Dipirona');
      await _ir(t, 'Comprar');
      await t.enterText(find.byType(TextFormField).first, '20');
      await assentar(t);
    },
    false,
  ),
  'T18': (
    (t) async {
      await _t4(t);
      await _ir(t, 'Ajustar estoque');
    },
    false,
  ),
  'T8': ((t) => _ir(t, 'Compras'), false),
  'T10': ((t) => _ir(t, 'Ajustes'), false),
  'T10b': (
    (t) async {
      await _ir(t, 'Ajustes');
      await _ir(t, 'Aviso de recompra');
    },
    false,
  ),
  'T8b': ((t) => _ir(t, 'Compras'), true),
  'T1d': (_semPermissoes, false),
  'T19': (
    (t) async {
      await _semearViagens(t, passadas: true);
      await _abrirViagens(t);
    },
    false,
  ),
  'T19b': (_abrirViagens, false),
  'T12': (
    (t) async {
      await _abrirViagens(t);
      await _ir(t, 'Planejar viagem');
      await t.enterText(find.byType(TextFormField).first, 'Florianópolis');
      await t.enterText(
        find.byType(TextFormField).last,
        'Levar o cartão do plano de saúde.',
      );
      await assentar(t);
    },
    false,
  ),
  'T12b': (_t12b, false),
  'T12c': (
    (t) async {
      await _t12b(t);
      await _ir(t, 'Apagar viagem');
    },
    false,
  ),
  'T20': (_t20, false),
  'T20b': (
    (t) async {
      buscarClima = (v, hoje) async => Clima(
        minima: 20.1,
        maxima: 29.3,
        diasDeChuva: 2,
        anoTipico: janelaDoClima(v, hoje)!.anoTipico,
      );
      await _t20(t, longe: true);
    },
    false,
  ),
  'T20c': (
    (t) async {
      buscarClima = (_, _) async => throw const SocketException('sem rede');
      await _t20(t);
    },
    false,
  ),
  'T13': (
    (t) async {
      await _t20(t);
      await _ir(t, 'Lista da mala');
    },
    false,
  ),
  'T14': (
    (t) async {
      await _t20(t);
      await _ir(t, 'Lista da mala');
      await _ir(t, 'Conferir antes de sair');
      await _ir(t, 'Losartana · 20');
    },
    false,
  ),
  'T15': (
    (t) async {
      await _semPermissoes(t);
      await _ir(t, 'Ativar permissões');
    },
    false,
  ),
  'T9': (_t9, false),
  'T9b': (
    (t) async {
      buscarCaixa = (_) async => null;
      await _t9(t);
      _lerCodigo!('7890000000000');
      await assentar(t);
    },
    false,
  ),
  'T9c': (
    (t) async {
      await _t9(t);
      _negarCamera!();
      await assentar(t);
    },
    false,
  ),
  'T16': (_t16, false),
  'T16c': ((t) => _t16(t, comData: false), false),
  'T16b': (
    (t) async {
      await _t16(t);
      await _escolher(t);
    },
    false,
  ),
  'T16d': (
    (t) async {
      await _t16(t);
      await _escolher(t, backup: false);
    },
    false,
  ),
  'T16e': (
    (t) async {
      await _t16(t);
      await _escolher(t);
      await t.tap(find.text('Restaurar'));
      for (var i = 0; i < 3; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await assentar(t);
      }
    },
    false,
  ),
};

void main() {
  setUpAll(_carregarFontes);
  final camera = tirarFoto;
  final leitura = lerFaltando;
  final pedido = pedirPermissao;
  final mapa = abrirMapa;
  final clima = buscarClima;
  final leitor = cameraDeCodigo;
  final pasta = pastaDoBackup;
  final escolher = escolherArquivo;
  final salvar = salvarArquivo;
  final busca = buscarCaixa;
  final ajustes = abrirAjustesDaCamera;
  setUp(() {
    relogio = () => _agora;
    pastaDoBackup = () async => _pasta.path;
    cameraDeCodigo = ({required aoLer, required aoNegar}) {
      _lerCodigo = aoLer;
      _negarCamera = aoNegar;
      return const SizedBox.expand();
    };
    buscarClima = (_, _) async =>
        const Clima(minima: 19.2, maxima: 28.4, diasDeChuva: 3);
  });
  tearDown(() {
    relogio = DateTime.now;
    tirarFoto = camera;
    lerFaltando = leitura;
    pedirPermissao = pedido;
    abrirMapa = mapa;
    buscarClima = clima;
    cameraDeCodigo = leitor;
    pastaDoBackup = pasta;
    escolherArquivo = escolher;
    salvarArquivo = salvar;
    buscarCaixa = busca;
    abrirAjustesDaCamera = ajustes;
    permissoesFaltando.value = {};
  });

  Future<Banco> ir(WidgetTester t, String tela, {double escala = 1}) async {
    final (caminho, vazio) = _telas[tela]!;
    final db = await _tela(t, escala: escala, vazio: vazio);
    await caminho(t);
    return db;
  }

  Rect r(WidgetTester t, Finder f) => t.getRect(f);
  TextStyle estilo(WidgetTester t, Finder f) =>
      t.renderObject<RenderParagraph>(f).text.style!;
  Finder icone(Finder de) =>
      find.descendant(of: de, matching: find.byType(Icon)).first;
  // Campo do quadro (.tf): rótulo 14 a 9 acima da borda e 14 à direita; texto a 14 e 16; borda 54,25.
  Rect campo(
    WidgetTester t,
    String rotulo, {
    double x = 16,
    double largura = 328,
    double altura = 54.25,
  }) {
    final texto = find.text(rotulo).last;
    final borda = r(
      t,
      find.descendant(
        of: find.ancestor(of: texto, matching: find.byType(CampoRotulado)),
        matching: find.byWidgetPredicate((w) => w is FormField),
      ),
    );
    final l = r(t, texto);
    final dentro = find.ancestor(
      of: texto,
      matching: find.byType(CampoRotulado),
    );
    final prefixo = find.descendant(of: dentro, matching: find.text(r'R$ '));
    final digitado = prefixo.evaluate().isNotEmpty
        ? prefixo
        : find.descendant(of: dentro, matching: find.byType(EditableText));
    if (digitado.evaluate().isNotEmpty) {
      expect(r(t, digitado).left, borda.left + 14, reason: '$rotulo texto x');
      expect(r(t, digitado).top, borda.top + 16, reason: '$rotulo texto y');
    }
    expect(borda.left, x, reason: '$rotulo x');
    expect(borda.width, largura, reason: '$rotulo largura');
    expect(borda.height, closeTo(altura, 0.5), reason: '$rotulo altura');
    expect(l.left, borda.left + 14, reason: '$rotulo rótulo x');
    expect(l.top, closeTo(borda.top - 9, 0.5), reason: '$rotulo rótulo y');
    expect(estilo(t, texto).fontSize, 14);
    expect(estilo(t, texto).color, _cor.onSurfaceVariant);
    // Topo da margem de 11, de onde o quadro conta o espaço do campo.
    return Rect.fromLTRB(borda.left, borda.top - 11, borda.right, borda.bottom);
  }

  Rect chave(WidgetTester t, String texto, double topo) {
    final linha = r(
      t,
      find.ancestor(of: find.text(texto), matching: find.byType(InkWell)).first,
    );
    expect(linha.top, closeTo(topo, 0.5), reason: '$texto y');
    expect(linha.left, 16);
    expect(linha.width, 328);
    expect(linha.height, 48);
    final sw = r(
      t,
      find.descendant(
        of: find
            .ancestor(of: find.text(texto), matching: find.byType(InkWell))
            .first,
        matching: find.byType(Switch),
      ),
    );
    expect(sw.right, 344, reason: '$texto chave à direita');
    expect(sw.width, 52, reason: 'trilho de 52 encostado na direita');
    expect(estilo(t, find.text(texto)).fontSize, 19);
    return linha;
  }

  Rect dica(WidgetTester t, String texto, double topo) {
    final d = r(t, find.textContaining(texto, findRichText: true).last);
    expect(d.top, closeTo(topo, 0.5), reason: '$texto y');
    expect(d.left, 16);
    return d;
  }

  Rect linhaDe(WidgetTester t, String texto) => r(
    t,
    find.ancestor(of: find.text(texto), matching: find.byType(InkWell)).first,
  );

  Rect quantosTem(WidgetTester t, double topo) {
    final rotulo = find.text('Tenho agora');
    final linha = r(
      t,
      find.ancestor(of: rotulo, matching: find.byType(LinhaContador)),
    );
    expect(linha.top, closeTo(topo, 0.5), reason: 'Tenho agora y');
    expect(linha.height, 48);
    expect(r(t, rotulo).left, 16);
    expect(estilo(t, rotulo).fontSize, 19);
    expect(r(t, rotulo).center.dy, closeTo(linha.center.dy, 1));
    final contador = find.descendant(
      of: find.ancestor(of: rotulo, matching: find.byType(LinhaContador)),
      matching: find.byType(Contador),
    );
    final valor = find.descendant(of: contador, matching: find.text('0'));
    expect(estilo(t, valor).fontSize, 26);
    final caixa = r(
      t,
      find.ancestor(of: valor, matching: find.byType(ConstrainedBox)).first,
    );
    expect(caixa.width, 56);
    expect(caixa.right, 344 - 48 - 12);
    final menos = find.descendant(
      of: contador,
      matching: find.widgetWithIcon(IconButton, Icons.remove_circle_outline),
    );
    expect(t.widget<IconButton>(menos).onPressed, isNull, reason: 'mínimo 0');
    return dica(t, 'As próximas compras somam a isso', linha.bottom + 12);
  }

  void rodape(WidgetTester t, Finder f, double altura) {
    final b = r(t, f);
    _conteudoCentrado(t, f);
    expect(b.left, 16, reason: 'rodapé x');
    expect(b.width, 328, reason: 'rodapé largura total');
    expect(b.height, altura);
  }

  group('T1 Hoje', () {
    testWidgets('medidas', (t) async {
      final db = await ir(t, 'T1');
      expect(t.getSize(find.byType(AppBar)).height, 64);
      expect(r(t, find.text('Remeder')).left, 16);
      final nav = find.byType(BarraDeAbas);
      expect(r(t, nav), const Rect.fromLTWH(0, 640, 360, 80));
      expect(t.getSize(icone(nav)), const Size(28, 28));
      final ativa = find
          .ancestor(of: find.text('Hoje').last, matching: find.byType(Ink))
          .first;
      final destaque = t.widget<Ink>(ativa).decoration! as BoxDecoration;
      expect(destaque.color, const Color(0xFFB2F0CF));
      expect(destaque.borderRadius, BorderRadius.circular(16));
      expect(r(t, ativa).width, 80);
      expect(
        r(t, find.byIcon(Icons.today)).top - r(t, ativa).top,
        6 + 2,
        reason: 'padding 6 + ícone 28 centrado na pílula de 32',
      );
      expect(r(t, ativa).bottom - r(t, find.text('Hoje').last).bottom, 8);
      expect(estilo(t, find.text('Hoje').last).fontWeight, FontWeight.w700);
      expect(estilo(t, find.text('Compras')).fontWeight, FontWeight.w500);
      expect(find.byIcon(Icons.medication_outlined), findsWidgets);
      expect(
        find.ancestor(of: find.text('Compras'), matching: find.byType(Ink)),
        findsOneWidget,
      );

      final titulo = r(t, find.text('Hoje').first);
      expect(titulo.topLeft, const Offset(16, 80));
      expect(estilo(t, find.text('Hoje').first).fontSize, 30);
      final sub = r(t, find.text('Quinta, 17 de dezembro'));
      expect(sub.left, 16);
      expect(sub.top, titulo.bottom + 4);

      final viajando = find.ancestor(
        of: find.text('Viagem para Florianópolis'),
        matching: find.byType(Card),
      );
      final vc = r(t, viajando);
      expect(vc, Rect.fromLTWH(16, sub.bottom + 8 + 8, 328, vc.height));
      expect(t.widget<Card>(viajando).color, const Color(0xFFD0E8D8));
      final mala = r(
        t,
        find.descendant(
          of: viajando,
          matching: find.byIcon(Icons.luggage_outlined),
        ),
      );
      expect(mala.left, 32);
      expect(mala.center.dy, closeTo(vc.center.dy, 0.5));
      final nome = find.text('Viagem para Florianópolis');
      expect(r(t, nome).left, mala.right + 12);
      expect(r(t, nome).top, vc.top + 16);
      expect(estilo(t, nome).fontSize, 19);
      expect(estilo(t, nome).fontWeight, FontWeight.w500);
      final quando = find.text('Ida em 3 dias · 20/12 a 27/12');
      expect(r(t, quando).top, r(t, nome).bottom);
      expect(estilo(t, quando).fontSize, 16);
      expect(estilo(t, quando).color, _cor.onSurfaceVariant);
      expect(vc.bottom, r(t, quando).bottom + 16);
      final seta = r(
        t,
        find.descendant(
          of: viajando,
          matching: find.byIcon(Icons.chevron_right),
        ),
      );
      expect(seta.right, 344 - 16);
      final viagens = r(t, find.byTooltip('Viagens'));
      expect(viagens.size, const Size(48, 48));
      expect(viagens.right, 360 - 4);
      expect(viagens.center.dy, 32);

      final recompra = find.ancestor(
        of: find.text('Losartana acabou'),
        matching: find.byType(Card),
      );
      final rc = r(t, recompra);
      expect(rc, Rect.fromLTWH(16, vc.bottom + 24, 328, rc.height));
      expect(t.widget<Card>(recompra).color, const Color(0xFFFFDDB3));
      final carrinho = r(
        t,
        find.descendant(of: recompra, matching: find.byType(Icon)).first,
      );
      expect(carrinho, Rect.fromLTWH(32, rc.top + 16, 28, 28));
      expect(r(t, find.text('Losartana acabou')).left, carrinho.right + 12);
      expect(estilo(t, find.text('Losartana acabou')).fontSize, 19);
      expect(
        estilo(t, find.text('Losartana acabou')).fontWeight,
        FontWeight.w500,
      );
      final comprar = r(t, find.widgetWithText(OutlinedButton, 'Comprar'));
      expect(comprar, Rect.fromLTWH(32, carrinho.bottom + 16, 296, 48));
      expect(rc.bottom, comprar.bottom + 16);
      var atrasadas = r(t, find.text('Atrasadas'));
      expect(atrasadas.left, 16);
      expect(atrasadas.top, rc.bottom + 24 + 8, reason: 'card 24, seção 8');
      expect(estilo(t, find.text('Atrasadas')).fontSize, 19);
      expect(estilo(t, find.text('Atrasadas')).color, _cor.onSurfaceVariant);

      final cards = find.byWidgetPredicate(
        (w) =>
            w is Card &&
            w.color != const Color(0xFFFFDDB3) &&
            w.color != const Color(0xFFD0E8D8),
      );
      // Rola a altura do card da viagem para a lista montar o último card.
      await t.drag(find.byType(Scrollable).first, Offset(0, -(vc.height + 24)));
      await t.pump();
      atrasadas = r(t, find.text('Atrasadas'));
      expect(find.byType(Card, skipOffstage: false), findsNWidgets(5));
      final c1 = r(t, cards.at(0));
      expect(c1.left, 16);
      expect(c1.width, 328);
      expect(c1.top, atrasadas.bottom + 8);

      final foto = r(t, find.byType(FotoRemedio).first);
      expect(foto, Rect.fromLTWH(32, c1.top + 16, 64, 64));
      expect(
        t.getSize(icone(find.byType(FotoRemedio).first)),
        const Size(28, 28),
      );
      expect(r(t, find.text('Losartana').first).left, foto.right + 12);
      expect(r(t, find.text('08:00')).right, c1.right - 16);
      expect(
        find.text('50 mg · 1 comprimido', skipOffstage: false),
        findsNWidgets(2),
      );

      final selo = r(t, find.byType(Selo).first);
      expect(selo.left, 32);
      expect(selo.top, foto.bottom + 16);
      expect(t.getSize(icone(find.byType(Selo).first)), const Size(18, 18));

      final tomei = find.widgetWithText(
        FilledButton,
        'Tomei',
        skipOffstage: false,
      );
      expect(tomei, findsNWidgets(2), reason: 'atrasada e pendente');
      final b = r(t, tomei.first);
      expect(b, Rect.fromLTWH(32, selo.bottom + 16, 296, 64));
      expect(t.getSize(icone(tomei.first)), const Size(28, 28));
      expect(c1.bottom, b.bottom + 16);

      expect(r(t, find.text('Agora')).top, c1.bottom + 32);
      expect(r(t, cards.at(1)).top, r(t, find.text('Agora')).bottom + 8);
      final tomada = cards.at(1);
      expect(
        find.descendant(of: tomada, matching: find.text('Tomada')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: tomada, matching: find.byType(FilledButton)),
        findsNothing,
      );
      expect(find.text('Depois', skipOffstage: false), findsOneWidget);
      await fechar(t, db);
    });

    testWidgets('T1b snackbar com Desfazer', (t) async {
      final db = await ir(t, 'T1b');
      expect(find.text('Losartana tomada'), findsOneWidget);
      final sb = find.descendant(
        of: find.byType(SnackBar),
        matching: find.byType(Material),
      );
      final m = r(t, sb.first);
      expect(m.left, 16);
      expect(m.width, 328);
      expect(m.bottom, 720 - 80 - 12);
      expect(estilo(t, find.text('Losartana tomada')).fontSize, 17);
      expect(m.height, 48);
      final desfazer = estilo(t, find.text('Desfazer'));
      expect(desfazer.color, _cor.inversePrimary);
      expect(desfazer.fontSize, 17);
      expect(desfazer.fontWeight, FontWeight.w700);
      expect(r(t, find.text('Desfazer')).right, m.right - 16);
      expect(r(t, find.text('Losartana tomada')).left, m.left + 16);
      expect(
        r(t, find.text('Desfazer')).center.dy,
        closeTo(r(t, find.text('Losartana tomada')).center.dy, 1),
        reason: 'ação na mesma linha',
      );
      await fechar(t, db);
    });

    testWidgets('T1c vazio', (t) async {
      final db = await ir(t, 'T1c');
      expect(find.text('Nenhum remédio ainda'), findsOneWidget);
      expect(
        find.text('Adicione um remédio para ver as doses do dia aqui.'),
        findsOneWidget,
      );
      final vazio = find.descendant(
        of: find.byType(EstadoVazio),
        matching: find.byIcon(Icons.medication_outlined),
      );
      expect(t.getSize(vazio), const Size(72, 72));
      rodapeVazio(t, 'Adicionar remédio');
      await fechar(t, db);
    });
  });

  group('T2 Detalhe da dose', () {
    testWidgets('medidas', (t) async {
      final db = await ir(t, 'T2');
      expect(r(t, find.byType(BackButton)), const Rect.fromLTWH(4, 8, 48, 48));
      expect(t.getSize(icone(find.byType(BackButton))), const Size(28, 28));
      expect(r(t, find.text('Dose')).left, 72);
      final card = r(t, find.byType(Card));
      expect(card.topLeft, const Offset(16, 80));
      expect(card.width, 328);
      final foto = r(t, find.byType(FotoRemedio));
      expect(foto, const Rect.fromLTWH(32, 96, 96, 96));
      expect(t.getSize(icone(find.byType(FotoRemedio))), const Size(48, 48));
      expect(r(t, _txt('Losartana')).left, foto.right + 12);
      expect(estilo(t, _txt('Losartana')).fontSize, 26);
      expect(
        estilo(t, find.text('50 mg · 1 comprimido')).color,
        _cor.onSurfaceVariant,
      );
      final relogioIcone = r(t, find.byIcon(Icons.schedule_outlined));
      expect(relogioIcone, Rect.fromLTWH(32, foto.bottom + 16, 28, 28));
      final hora = find.text('Hoje, 08:00');
      expect(r(t, hora).left, relogioIcone.right + 12);
      expect(estilo(t, hora).fontSize, 19);
      expect(r(t, find.byType(Selo)).left, 32);
      expect(find.text('Atrasada'), findsOneWidget);

      rodape(t, find.widgetWithText(FilledButton, 'Tomei'), 64);
      rodape(t, find.widgetWithText(OutlinedButton, 'Adiar 15 min'), 56);
      expect(
        t
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, 'Adiar 15 min'),
            )
            .onPressed,
        isNotNull,
      );
      expect(estilo(t, find.text('Adiar 15 min')).color, _cor.primary);
      final pular = find.widgetWithText(TextButton, 'Pular dose');
      rodape(t, pular, 56);
      expect(r(t, pular).bottom, 720 - 16);
      expect(
        r(t, pular).top,
        r(t, find.widgetWithText(OutlinedButton, 'Adiar 15 min')).bottom + 12,
      );
      expect(estilo(t, find.text('Pular dose')).fontSize, 21);
      await fechar(t, db);
    });
  });

  group('T2b e T2c: dose registrada e fora da lista', () {
    testWidgets('T2b registrada', (t) async {
      final db = await ir(t, 'T2b');
      expect(find.text('Hoje, 08:00'), findsOneWidget);
      final selo = find.byType(Selo);
      expect(r(t, selo).left, 32);
      expect(
        find.descendant(of: selo, matching: find.text('Tomada')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: selo, matching: find.byIcon(Icons.check)),
        findsOneWidget,
      );
      expect(find.widgetWithText(FilledButton, 'Tomei'), findsNothing);
      expect(find.text('Adiar 15 min'), findsNothing);
      expect(find.text('Pular dose'), findsNothing);
      final desfazer = find.widgetWithText(OutlinedButton, 'Desfazer registro');
      rodape(t, desfazer, 56);
      expect(r(t, desfazer).bottom, 720 - 16);
      expect(t.getSize(find.byIcon(Icons.undo)), const Size(28, 28));
      expect(estilo(t, find.text('Desfazer registro')).fontSize, 19);
      expect(estilo(t, find.text('Desfazer registro')).color, _cor.primary);
      await fechar(t, db);
    });

    testWidgets('T2c fora da lista', (t) async {
      final db = await ir(t, 'T2c');
      expect(r(t, find.text('Dose')).left, 72);
      final vazio = find.descendant(
        of: find.byType(EstadoVazio),
        matching: find.byIcon(Icons.event_busy_outlined),
      );
      expect(t.getSize(vazio), const Size(72, 72));
      expect(t.widget<Icon>(vazio).color, _cor.primary);
      final frase = find.text('Esta dose não está mais na lista');
      expect(estilo(t, frase).fontSize, 19);
      expect(estilo(t, frase).fontWeight, FontWeight.w500);
      final detalhe = find.text('O horário foi mudado ou apagado.');
      expect(estilo(t, detalhe).fontSize, 16);
      expect(estilo(t, detalhe).color, _cor.onSurfaceVariant);
      expect(r(t, frase).top, r(t, vazio).bottom + 12);
      expect(r(t, detalhe).top, r(t, frase).bottom + 12);
      expect(r(t, frase).center.dx, 180);
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(OutlinedButton), findsNothing);
      await fechar(t, db);
    });
  });

  group('T3 Remédios', () {
    testWidgets('T3c vazio', (t) async {
      final db = await ir(t, 'T3c');
      final frase = find.text('Nenhum remédio ainda');
      expect(estilo(t, frase).fontSize, 19);
      expect(estilo(t, frase).fontWeight, FontWeight.w500);
      final vazio = find.descendant(
        of: find.byType(EstadoVazio),
        matching: find.byIcon(Icons.medication_outlined),
      );
      expect(t.getSize(vazio), const Size(72, 72));
      expect(r(t, frase).top, r(t, vazio).bottom + 12);
      expect(find.byType(FloatingActionButton), findsNothing);
      rodapeVazio(t, 'Adicionar remédio');
      final botao = r(
        t,
        find.widgetWithText(FilledButton, 'Adicionar remédio'),
      );
      expect(botao.top, r(t, frase).bottom + 12);
      await fechar(t, db);
    });

    testWidgets('medidas', (t) async {
      final db = await ir(t, 'T3');
      final titulo = r(t, find.text('Remédios').first);
      expect(titulo.topLeft, const Offset(16, 80));
      final cards = find.byType(Card);
      final c1 = r(t, cards.at(0));
      expect(c1.top, titulo.bottom + 4 + 8);
      expect(c1.left, 16);
      expect(c1.width, 328);
      expect(find.text('50 mg · comprimido'), findsOneWidget);
      final selo = r(t, find.byType(Selo).first);
      expect(find.text('Acabou'), findsOneWidget);
      final dias = r(
        t,
        find.ancestor(
          of: find.text('71 dias restantes'),
          matching: find.byType(Selo),
        ),
      );
      expect(dias.left, 32);
      expect(r(t, find.text('71 comprimidos')).left, dias.right + 12);
      expect(selo.left, 32);
      expect(selo.top, c1.top + 16 + 64 + 16);
      final qtd = r(t, find.text('0 comprimidos'));
      expect(qtd.left, selo.right + 12);
      expect(qtd.center.dy, closeTo(selo.center.dy, 1));
      expect(find.text('71 comprimidos'), findsOneWidget);

      final fab = find.byType(FloatingActionButton);
      final f = r(t, fab);
      expect(f.right, 344, reason: 'FAB à direita');
      expect(f.height, 64);
      expect(r(t, cards.at(1)).top, c1.bottom + 24);
      expect(f.top, r(t, cards.at(1)).bottom + 24, reason: 'FAB no fluxo');
      expect(t.getSize(icone(fab)), const Size(28, 28));
      expect(
        r(t, find.text('Adicionar remédio')).left - r(t, icone(fab)).right,
        12,
      );
      await fechar(t, db);
    });
  });

  group('T4 Detalhe do remédio', () {
    testWidgets('medidas', (t) async {
      final db = await ir(t, 'T4');
      expect(r(t, find.text('Losartana')).left, 72);
      final cards = find.byType(Card);
      final c1 = r(t, cards.at(0));
      expect(c1.topLeft, const Offset(16, 80));
      final foto = r(t, find.byType(FotoRemedio));
      expect(foto.left, 32);
      expect(foto.size, const Size(64, 64));
      expect(r(t, find.text('Estoque')).left, foto.right + 12);
      expect(estilo(t, find.text('Estoque')).fontSize, 16);
      expect(estilo(t, find.text('0 comprimidos')).fontSize, 34);

      final acabou = r(t, find.byType(Selo));
      expect(acabou.topLeft, Offset(32, foto.bottom + 16));
      final uso = r(t, find.text('Uso: 2 por dia'));
      expect(uso.topLeft, Offset(32, acabou.bottom + 16));
      expect(estilo(t, find.text('Uso: 2 por dia')).fontSize, 16);
      final ajustar = find.widgetWithText(TextButton, 'Ajustar estoque');
      final aj = r(t, ajustar);
      expect(aj.topLeft, Offset(32, uso.bottom + 16));
      expect(aj.height, 48);
      expect(estilo(t, find.text('Ajustar estoque')).fontSize, 21);
      expect(t.getSize(icone(ajustar)), const Size(28, 28));
      expect(c1.bottom, aj.bottom + 16);

      await t.ensureVisible(find.text('Mudar horários'));
      await t.pumpAndSettle();
      final c2 = r(t, cards.at(1));
      expect(c2.top, r(t, cards.at(0)).bottom + 24);
      expect(estilo(t, find.text('Horários')).fontSize, 19);
      expect(find.text('08:00 · todos os dias'), findsOneWidget);
      expect(
        t.getSize(find.byIcon(Icons.schedule_outlined).first),
        const Size(28, 28),
      );
      expect(r(t, find.text('1 comp.').first).right, c2.right - 16);
      final mudar = r(t, find.widgetWithText(OutlinedButton, 'Mudar horários'));
      expect(mudar, Rect.fromLTWH(32, mudar.top, 296, 48));
      expect(c2.bottom, mudar.bottom + 16);

      await t.ensureVisible(find.text('Pulada'));
      await t.pumpAndSettle();
      expect(r(t, cards.at(2)).top, r(t, cards.at(1)).bottom + 24);
      expect(find.text('Histórico'), findsOneWidget);
      final ok = find.byIcon(Icons.check_circle);
      expect(t.getSize(ok), const Size(28, 28));
      expect(t.widget<Icon>(ok).color, _cor.primary);
      expect(find.text('16/12 · 08:00'), findsOneWidget);
      expect(find.text('Pulada'), findsOneWidget);

      final comprar = find.widgetWithText(FilledButton, 'Comprar');
      final editar = find.widgetWithText(OutlinedButton, 'Editar remédio');
      rodape(t, comprar, 64);
      rodape(t, editar, 56);
      expect(r(t, editar).top, r(t, comprar).bottom + 12);
      expect(r(t, editar).bottom, 720 - 16);
      expect(t.getSize(icone(comprar)), const Size(28, 28));
      expect(find.text('Apagar remédio'), findsNothing);
      await fechar(t, db);
    });
  });

  group('T5 Novo/editar remédio', () {
    testWidgets('T5 medidas', (t) async {
      final db = await ir(t, 'T5');
      expect(r(t, find.text('Novo remédio')).left, 72);
      final ler = find.widgetWithText(OutlinedButton, 'Ler código da caixa');
      expect(r(t, ler), const Rect.fromLTWH(16, 80, 328, 56));
      expect(t.widget<OutlinedButton>(ler).onPressed, isNotNull);
      expect(estilo(t, find.text('Ler código da caixa')).color, _cor.primary);
      expect(t.getSize(icone(ler)), const Size(28, 28));
      final nome = campo(t, 'Nome');
      expect(nome.top, closeTo(r(t, ler).bottom + 16, 0.5));
      final tipo = campo(t, 'Tipo');
      expect(tipo.top, closeTo(nome.bottom + 16, 0.5));
      expect(find.text('Comprimido'), findsWidgets);
      final dosagem = campo(t, 'Dosagem', largura: 196);
      final unidade = campo(t, 'Unidade', x: 224, largura: 120);
      expect(dosagem.top, closeTo(tipo.bottom + 16, 0.5));
      expect(unidade.top, dosagem.top);
      expect(find.text('mg'), findsWidgets);
      final partir = chave(t, 'Pode partir o comprimido?', unidade.bottom + 16);
      final d1 = dica(t, 'revestido ou de liberação', partir.bottom + 12);
      final dq = quantosTem(t, d1.bottom + 16);
      chave(t, 'Também uso quando preciso', dq.bottom + 16);
      final pos = t
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      pos.jumpTo(pos.maxScrollExtent < 300 ? pos.maxScrollExtent : 300);
      await t.pump();
      final sos = linhaDe(t, 'Também uso quando preciso');
      final d2 = dica(t, 'Para crise, dor', sos.bottom + 12);
      final dicaSpan =
          (t
                          .renderObject<RenderParagraph>(
                            find
                                .textContaining(
                                  'Para crise',
                                  findRichText: true,
                                )
                                .last,
                          )
                          .text
                      as TextSpan)
                  .children!
                  .first
              as TextSpan;
      expect(dicaSpan.style!.fontSize, 14);
      expect(dicaSpan.style!.color, _cor.onSurfaceVariant);
      final foto = r(t, find.byType(FotoRemedio));
      expect(foto, Rect.fromLTWH(16, d2.bottom + 16, 64, 64));
      expect(r(t, find.text('Foto da caixa (opcional)')).left, foto.right + 12);
      rodape(t, find.widgetWithText(FilledButton, 'Salvar'), 64);
      await fechar(t, db);
    });

    testWidgets('T5d gotas e uso quando preciso', (t) async {
      final db = await ir(t, 'T5d');
      final tipo = campo(t, 'Tipo');
      expect(find.text('Gotas'), findsWidgets);
      final dosagem = campo(t, 'Dosagem', largura: 196);
      expect(dosagem.top, closeTo(tipo.bottom + 16, 0.5));
      expect(find.text('mg/ml'), findsWidgets);
      expect(find.text('Pode partir o comprimido?'), findsNothing);
      final gotas = campo(t, 'Gotas por ml');
      expect(gotas.top, closeTo(dosagem.bottom + 16, 0.5));
      expect(find.text('20'), findsWidgets);
      final d1 = dica(t, 'Muda de remédio para remédio', gotas.bottom + 12);
      final dq = quantosTem(t, d1.bottom + 16);
      chave(t, 'Também uso quando preciso', dq.bottom + 16);
      final pos = t
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      pos.jumpTo(pos.maxScrollExtent < 300 ? pos.maxScrollExtent : 300);
      await t.pump();
      final sos = linhaDe(t, 'Também uso quando preciso');
      expect(
        find.textContaining('Para crise', findRichText: true),
        findsNothing,
      );
      final dose = r(t, find.text('Dose'));
      final caixa = r(
        t,
        find
            .ancestor(
              of: find.text('1').last,
              matching: find.byType(ConstrainedBox),
            )
            .first,
      );
      expect(caixa.width, 56);
      expect(caixa.right, 344 - 48 - 12);
      expect(dose.left, 16);
      expect(dose.center.dy, closeTo(caixa.center.dy, 1));
      final linhaDose = r(
        t,
        find.widgetWithIcon(IconButton, Icons.add_circle_outline).last,
      );
      expect(linhaDose.top, closeTo(sos.bottom + 16, 0.5));
      await t.scrollUntilVisible(
        find.textContaining('Use o que está na receita', findRichText: true),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pump();
      final intervalo = campo(t, 'Intervalo mínimo');
      final maximo = campo(t, 'Máximo por dia');
      expect(maximo.top, closeTo(intervalo.bottom + 16, 0.5));
      dica(t, 'Use o que está na receita', maximo.bottom + 12);
      await fechar(t, db);
    });

    testWidgets('T5e com foto', (t) async {
      final db = await ir(t, 'T5e');
      final foto = find.byType(FotoRemedio).last;
      final caixa = r(t, foto);
      expect(caixa.size, const Size(64, 64));
      expect(caixa.left, 16);
      expect(
        find.descendant(of: foto, matching: find.byType(Image)),
        findsOneWidget,
      );
      final moldura = t.widget<Container>(
        find.descendant(of: foto, matching: find.byType(Container)).first,
      );
      expect(moldura.clipBehavior, Clip.antiAlias);
      expect(
        (moldura.decoration! as BoxDecoration).borderRadius,
        BorderRadius.circular(12),
      );
      final nome = find.text('Foto da caixa');
      expect(r(t, nome).left, caixa.right + 12);
      expect(estilo(t, nome).fontSize, 19);
      final toque = find.text('Toque para tirar outra');
      expect(r(t, toque).left, caixa.right + 12);
      expect(r(t, toque).top, r(t, nome).bottom);
      expect(estilo(t, toque).fontSize, 16);
      expect(estilo(t, toque).color, _cor.onSurfaceVariant);
      final textos = r(t, nome).expandToInclude(r(t, toque));
      expect(textos.center.dy, closeTo(caixa.center.dy, 1));
      expect(find.text('Foto da caixa (opcional)'), findsNothing);

      await t.enterText(find.byType(TextFormField).first, 'Losartana');
      await t.tap(find.widgetWithText(FilledButton, 'Salvar'));
      await assentar(t);
      await t.tap(find.widgetWithText(FilledButton, 'Salvar'));
      await assentar(t);
      expect(
        find.byWidgetPredicate((w) => w is FotoRemedio && w.caminho != null),
        findsOneWidget,
        reason: 'foto salva aparece no T3',
      );
      await fechar(t, db);
    });

    testWidgets('T5b editar', (t) async {
      final db = await ir(t, 'T5b');
      expect(find.text('Editar remédio'), findsOneWidget);
      expect(find.text('Ler código da caixa'), findsNothing);
      expect(find.text('Tenho agora'), findsNothing, reason: 'só no cadastro');
      final nome = campo(t, 'Nome');
      expect(nome.top, 80);
      final tipo = campo(t, 'Tipo');
      expect(tipo.top, nome.bottom + 16);
      final travado = t.widget<InputDecorator>(
        find.descendant(
          of: find.byType(DropdownButtonFormField<Tipo>),
          matching: find.byType(InputDecorator),
        ),
      );
      expect(travado.decoration.enabled, isFalse);
      expect(
        travado.decoration.disabledBorder?.borderSide.color ??
            Theme.of(t.element(find.byType(DropdownButtonFormField<Tipo>)))
                .inputDecorationTheme
                .disabledBorder!
                .borderSide
                .color,
        const Color(0xFFC0C9C1),
      );
      dica(t, 'Não dá para trocar', tipo.bottom + 12);
      expect(
        find.textContaining('Para crise', findRichText: true),
        findsOneWidget,
        reason: 'dica sempre que a chave está desligada',
      );
      await t.scrollUntilVisible(
        find.text('Apagar remédio'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pump(const Duration(seconds: 1));
      final apagar = find.widgetWithText(TextButton, 'Apagar remédio');
      expect(r(t, apagar).left, 16);
      expect(r(t, apagar).width, 328);
      expect(r(t, apagar).height, 56);
      expect(estilo(t, find.text('Apagar remédio')).color, _cor.error);
      await fechar(t, db);
    });

    testWidgets('T5c confirmação', (t) async {
      final db = await ir(t, 'T5c');
      final titulo = find.text('Apagar Losartana?');
      expect(estilo(t, titulo).fontSize, 24);
      expect(estilo(t, titulo).fontWeight, FontWeight.w500);
      final dlg = r(
        t,
        find
            .descendant(
              of: find.byType(Dialog),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(dlg.left, 24);
      expect(dlg.width, 312);
      expect(r(t, titulo).topLeft, Offset(48, dlg.top + 24));
      final texto = find.textContaining('também serão apagados');
      expect(estilo(t, texto).fontSize, 17);
      expect(estilo(t, texto).color, _cor.onSurfaceVariant);
      expect(r(t, texto).top, r(t, titulo).bottom + 16);
      final cancelar = r(t, find.widgetWithText(OutlinedButton, 'Cancelar'));
      final apagar = r(t, find.widgetWithText(FilledButton, 'Apagar'));
      expect(cancelar, Rect.fromLTWH(48, r(t, texto).bottom + 16, 128, 48));
      expect(apagar, Rect.fromLTWH(184, cancelar.top, 128, 48));
      expect(dlg.bottom, cancelar.bottom + 24);
      expect(estilo(t, find.text('Cancelar')).fontSize, 19);
      expect(estilo(t, find.text('Cancelar')).color, _cor.primary);
      final borda = t
          .widget<OutlinedButton>(find.byType(OutlinedButton).last)
          .style
          ?.side
          ?.resolve({});
      expect(
        borda?.color ??
            Theme.of(t.element(find.byType(Dialog)))
                .outlinedButtonTheme
                .style!
                .side!
                .resolve({})!
                .color,
        _cor.primary,
      );
      final fundo = find
          .descendant(
            of: find.widgetWithText(FilledButton, 'Apagar'),
            matching: find.byType(Material),
          )
          .first;
      expect(t.widget<Material>(fundo).color, _cor.error);
      expect(estilo(t, find.text('Apagar')).color, Colors.white);
      expect(
        t.widget<ModalBarrier>(find.byType(ModalBarrier).last).color,
        Colors.black.withValues(alpha: 0.32),
      );
      await fechar(t, db);
    });
  });

  group('T6 Horários', () {
    testWidgets('T6b apagar horário', (t) async {
      final db = await ir(t, 'T6b');
      final titulo = find.text('Apagar o horário das 20:00?');
      expect(estilo(t, titulo).fontSize, 24);
      expect(estilo(t, titulo).fontWeight, FontWeight.w500);
      final dlg = r(
        t,
        find
            .descendant(
              of: find.byType(Dialog),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(dlg.left, 24);
      expect(dlg.width, 312);
      expect(r(t, titulo).topLeft, Offset(48, dlg.top + 24));
      final cancelar = r(t, find.widgetWithText(OutlinedButton, 'Cancelar'));
      final apagar = r(t, find.widgetWithText(FilledButton, 'Apagar'));
      expect(cancelar, Rect.fromLTWH(48, r(t, titulo).bottom + 16, 128, 48));
      expect(apagar, Rect.fromLTWH(184, cancelar.top, 128, 48));
      expect(dlg.bottom, cancelar.bottom + 24);
      final fundo = find
          .descendant(
            of: find.widgetWithText(FilledButton, 'Apagar'),
            matching: find.byType(Material),
          )
          .first;
      expect(t.widget<Material>(fundo).color, _cor.error);
      expect(
        t.widget<ModalBarrier>(find.byType(ModalBarrier).last).color,
        Colors.black.withValues(alpha: 0.32),
      );
      await fechar(t, db);
    });

    testWidgets('medidas', (t) async {
      final db = await ir(t, 'T6');
      const subtitulo = 'Losartana · comprimido que pode partir';
      final sub = r(t, find.text(subtitulo));
      expect(sub.topLeft, const Offset(16, 80));
      expect(estilo(t, find.text(subtitulo)).fontSize, 17);
      final c1 = r(t, find.byType(Card).first);
      expect(c1.top, sub.bottom + 8 + 8);
      expect(c1.left, 16);
      expect(c1.width, 328);
      final hora = find.text('08:00');
      expect(r(t, hora).left, 32);
      expect(estilo(t, hora).fontSize, 30);
      expect(find.text('todos os dias'), findsNothing);
      final lixeira = find
          .widgetWithIcon(IconButton, Icons.delete_outline)
          .first;
      expect(t.getSize(lixeira), const Size(48, 48));
      expect(r(t, lixeira).right, c1.right - 16);
      final dose = find.text('Dose').first;
      expect(r(t, dose).left, 32);
      expect(estilo(t, dose).fontSize, 19);
      final menos1 = r(
        t,
        find.widgetWithIcon(IconButton, Icons.remove_circle_outline).first,
      );
      expect(menos1.top, r(t, lixeira).bottom + 16);
      Rect chipDe(String texto) => r(
        t,
        find
            .ancestor(
              of: find
                  .descendant(
                    of: find.byType(Card).first,
                    matching: find.text(texto),
                  )
                  .last,
              matching: find.byWidgetPredicate(
                (w) =>
                    w is Material &&
                    w.shape is RoundedRectangleBorder &&
                    (w.shape! as RoundedRectangleBorder).side.width == 2,
              ),
            )
            .first,
      );
      final quarto = chipDe('¼');
      expect(quarto.left, 32);
      expect(quarto.top, menos1.bottom + 16);
      expect(quarto.height, 40);
      expect(chipDe('½').left - quarto.right, 12);
      expect(
        estilo(t, find.text('1').at(1)).fontWeight,
        FontWeight.w700,
        reason: 'chip da dose atual marcado',
      );
      expect(estilo(t, find.text('½').first).fontWeight, FontWeight.w500);
      final dias = find.text('Dias da semana').first;
      expect(r(t, dias).top, quarto.bottom + 16);
      expect(estilo(t, dias).fontSize, 16);
      expect(estilo(t, dias).color, _cor.onSurfaceVariant);
      expect(chipDe('seg').top, r(t, dias).bottom + 8);
      expect(
        chipDe('sex').top,
        chipDe('seg').bottom + 12,
        reason: '12 entre linhas',
      );
      expect(c1.bottom, chipDe('sex').bottom + 16);
      expect(chipDe('seg').height, 40);
      expect(chipDe('seg').left, c1.left + 16);
      expect(estilo(t, find.text('seg').first).fontSize, 17);
      expect(estilo(t, find.text('seg').first).fontWeight, FontWeight.w700);
      expect(chipDe('ter').left - chipDe('seg').right, 12);
      expect(chipDe('½').size, quarto.size, reason: 'marcado do mesmo tamanho');
      expect(chipDe('seg').width, greaterThanOrEqualTo(48));
      final menos = find
          .widgetWithIcon(IconButton, Icons.remove_circle_outline)
          .first;
      final mais = find
          .widgetWithIcon(IconButton, Icons.add_circle_outline)
          .first;
      expect(t.getSize(menos), const Size(48, 48));
      expect(t.getSize(icone(menos)), const Size(28, 28));
      final valor = find.text('1').first;
      expect(estilo(t, valor).fontSize, 26);
      final caixa = r(
        t,
        find.ancestor(of: valor, matching: find.byType(ConstrainedBox)).first,
      );
      expect(caixa.width, 56);
      expect(caixa.left - r(t, menos).right, 12);
      expect(r(t, mais).left - caixa.right, 12);
      expect(r(t, valor).center.dx, closeTo(caixa.center.dx, 0.5));
      expect(r(t, mais).right, c1.right - 16);
      rodape(t, find.widgetWithText(FilledButton, 'Salvar'), 64);
      await t.scrollUntilVisible(
        find.text('Ao salvar, a data de recompra é recalculada.'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pump(const Duration(seconds: 1));
      final add = r(
        t,
        find.widgetWithText(OutlinedButton, 'Adicionar horário'),
      );
      expect(add.left, 16);
      expect(add.width, 328);
      expect(add.height, 56);
      await fechar(t, db);
    });
  });

  group('T10 Ajustes e T10b aviso de recompra', () {
    testWidgets('T10 medidas', (t) async {
      final db = await ir(t, 'T10');
      final titulo = r(t, find.text('Ajustes').first);
      expect(titulo.topLeft, const Offset(16, 80));
      Rect cardDe(String texto) => r(
        t,
        find.ancestor(of: find.text(texto), matching: find.byType(Card)),
      );
      final linhas = [
        (Icons.notifications_outlined, 'Notificações de dose', null),
        (
          Icons.shopping_cart_outlined,
          'Aviso de recompra',
          'Quando faltar 7 dias',
        ),
        (
          Icons.layers_outlined,
          'Alerta sobre outros apps',
          'Semáforo quando houver dose atrasada',
        ),
        (
          Icons.verified_user_outlined,
          'Permissões',
          'Notificações, alarme e bateria',
        ),
        (Icons.luggage_outlined, 'Modo viagem', 'Lista da mala e lembretes'),
      ];
      var acima = titulo.bottom + 4 + 8 - 24;
      for (final (ic, nome, detalhe) in linhas) {
        final card = cardDe(nome);
        expect(card.top, acima + 24, reason: nome);
        expect(card.left, 16);
        expect(card.width, 328);
        final icone = r(
          t,
          find.descendant(
            of: find.ancestor(of: find.text(nome), matching: find.byType(Card)),
            matching: find.byIcon(ic),
          ),
        );
        expect(icone.size, const Size(28, 28));
        expect(icone.left, 32);
        expect(icone.center.dy, closeTo(card.center.dy, 0.5));
        final n = find.text(nome);
        expect(r(t, n).left, icone.right + 12);
        expect(estilo(t, n).fontSize, 19);
        expect(estilo(t, n).fontWeight, FontWeight.w500);
        if (detalhe != null) {
          expect(r(t, n).top, card.top + 16);
          final sub = find.text(detalhe);
          expect(r(t, sub).left, icone.right + 12);
          expect(r(t, sub).top, r(t, n).bottom);
          expect(estilo(t, sub).fontSize, 16);
          expect(estilo(t, sub).color, _cor.onSurfaceVariant);
          expect(card.bottom, r(t, sub).bottom + 16);
          final seta = find.descendant(
            of: find.ancestor(of: n, matching: find.byType(Card)),
            matching: find.byIcon(Icons.chevron_right),
          );
          final chave = find.descendant(
            of: find.ancestor(of: n, matching: find.byType(Card)),
            matching: find.byType(Switch),
          );
          if (chave.evaluate().isEmpty) {
            expect(t.getSize(seta), const Size(28, 28));
            expect(r(t, seta).right, 344 - 16);
          } else {
            final caixa = r(
              t,
              find.ancestor(of: chave, matching: find.byType(SizedBox)).first,
            );
            expect(caixa.size, const Size(52, 32), reason: nome);
            expect(caixa.right, 344 - 16);
            expect(caixa.center.dy, closeTo(card.center.dy, 0.5));
          }
        }
        acima = card.bottom;
      }
      final chave = r(
        t,
        find
            .ancestor(of: find.byType(Switch), matching: find.byType(SizedBox))
            .first,
      );
      final card = cardDe('Notificações de dose');
      expect(chave.size, const Size(52, 32));
      expect(chave.right, 344 - 16);
      expect(card.height, 32 + 32);
      expect(chave.center.dy, closeTo(card.center.dy, 0.5));
      expect(
        r(t, find.text('Notificações de dose')).center.dy,
        closeTo(card.center.dy, 0.5),
      );
      expect(t.widget<Switch>(find.byType(Switch).first).value, isTrue);

      await t.tap(find.text('Notificações de dose'));
      await assentar(t);
      expect(t.widget<Switch>(find.byType(Switch).first).value, isFalse);
      expect(await t.runAsync(() => db.watchNotificarDoses().first), isFalse);

      expect(t.widget<Switch>(find.byType(Switch).at(1)).value, isFalse);
      await t.tap(find.text('Alerta sobre outros apps'));
      await assentar(t);
      expect(await t.runAsync(() => db.watchAlertaSobreApps().first), isTrue);
      expect(
        find.text('Para os lembretes tocarem na hora certa.'),
        findsNothing,
        reason: 'com a permissão, não abre o T15',
      );

      lerFaltando = () async => {};
      await _ir(t, 'Permissões');
      expect(find.text('Para os lembretes tocarem na hora certa.'), findsOne);
      await fechar(t, db);
    });

    testWidgets('T10b diálogo', (t) async {
      final db = await ir(t, 'T10b');
      final titulo = find.text('Avisar com quantos dias?');
      expect(estilo(t, titulo).fontSize, 24);
      final dlg = r(
        t,
        find
            .descendant(
              of: find.byType(Dialog),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(dlg.left, 24);
      expect(dlg.width, 312);
      expect(r(t, titulo).topLeft, Offset(48, dlg.top + 24));
      final texto = find.text(
        'O aviso de recompra aparece quando o remédio durar isso ou menos.',
      );
      expect(estilo(t, texto).fontSize, 17);
      expect(r(t, texto).top, r(t, titulo).bottom + 16);
      final valor = find.descendant(
        of: find.byType(Dialog),
        matching: find.text('7'),
      );
      expect(estilo(t, valor).fontSize, 26);
      final caixa = r(
        t,
        find.ancestor(of: valor, matching: find.byType(ConstrainedBox)).first,
      );
      expect(caixa.width, 72);
      expect(caixa.center.dx, 180, reason: 'contador centralizado');
      expect(
        find.descendant(of: find.byType(Dialog), matching: find.text('dias')),
        findsNothing,
        reason: 'título já diz a unidade',
      );
      final menos = r(
        t,
        find.widgetWithIcon(IconButton, Icons.remove_circle_outline).last,
      );
      expect(caixa.left - menos.right, 16);
      expect(menos.top, closeTo(r(t, texto).bottom + 16, 0.5));
      final cancelar = r(t, find.widgetWithText(OutlinedButton, 'Cancelar'));
      final salvar = r(t, find.widgetWithText(FilledButton, 'Salvar').last);
      expect(cancelar, Rect.fromLTWH(48, menos.bottom + 16, 128, 48));
      expect(salvar, Rect.fromLTWH(184, cancelar.top, 128, 48));
      expect(dlg.bottom, cancelar.bottom + 24);
      await t.tap(find.byTooltip('Menos').last);
      await t.pump();
      await t.tap(find.widgetWithText(FilledButton, 'Salvar').last);
      await assentar(t);
      expect(find.text('Quando faltar 6 dias'), findsOneWidget);
      await fechar(t, db);
    });
  });

  group('T1d aviso de permissão e T15 Permissões', () {
    testWidgets('T1d medidas', (t) async {
      final db = await ir(t, 'T1d');
      final sub = r(t, find.text('Quinta, 17 de dezembro'));
      final cartao = find.ancestor(
        of: find.text('Lembretes podem falhar'),
        matching: find.byType(Card),
      );
      final card = r(t, cartao);
      expect(card.top, sub.bottom + 8 + 8);
      expect(card.left, 16);
      expect(card.width, 328);
      expect(t.widget<Card>(cartao).color, const Color(0xFFF9DEDC));
      final ic = r(t, find.byIcon(Icons.notifications_off_outlined));
      expect(ic.size, const Size(28, 28));
      expect(ic.left, 32);
      final nome = find.text('Lembretes podem falhar');
      expect(r(t, nome).left, ic.right + 12);
      expect(r(t, nome).top, card.top + 16);
      expect(estilo(t, nome).fontSize, 19);
      expect(estilo(t, nome).fontWeight, FontWeight.w500);
      final falta = find.text('Faltam 2 permissões.');
      expect(r(t, falta).top, r(t, nome).bottom);
      expect(estilo(t, falta).fontSize, 16);
      expect(estilo(t, falta).color, _cor.onSurfaceVariant);
      expect(
        ic.center.dy,
        closeTo((r(t, nome).top + r(t, falta).bottom) / 2, 0.5),
      );
      final botao = r(
        t,
        find.widgetWithText(OutlinedButton, 'Ativar permissões'),
      );
      expect(botao.top, r(t, falta).bottom + 16);
      expect(botao.left, 32);
      expect(botao.width, 296);
      expect(botao.height, 48);
      expect(card.bottom, botao.bottom + 16);
      final recompra = r(
        t,
        find.ancestor(
          of: find.text('Losartana acabou'),
          matching: find.byType(Card),
        ),
      );
      expect(recompra.top, card.bottom + 24, reason: 'aviso antes da recompra');
      await fechar(t, db);
    });

    testWidgets('T15 medidas', (t) async {
      final db = await ir(t, 'T15');
      final pedidas = <Permissao>[];
      pedirPermissao = (p) async => pedidas.add(p);
      expect(t.getSize(find.byType(AppBar)).height, 64);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      final titulo = find.text('Permissões');
      expect(estilo(t, titulo).fontSize, 24);
      final sub = find.text('Para os lembretes tocarem na hora certa.');
      expect(r(t, sub).topLeft, const Offset(16, 64 + 16));
      expect(estilo(t, sub).fontSize, 17);
      expect(estilo(t, sub).color, _cor.onSurfaceVariant);

      final nomes = [
        'Notificações',
        'Alarme no horário exato',
        'Sem limite de bateria',
        'Mostrar sobre outros apps',
      ];
      final icones = [
        Icons.notifications_outlined,
        Icons.alarm_outlined,
        Icons.battery_full_outlined,
        Icons.layers_outlined,
      ];
      var acima = r(t, sub).bottom + 8 + 8 - 24;
      for (final (i, n) in nomes.indexed) {
        if (find.text(n).hitTestable().evaluate().isEmpty) {
          await t.scrollUntilVisible(
            find.text(n),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await t.pump();
          acima = r(
            t,
            find.ancestor(
              of: find.text(nomes[i - 1]),
              matching: find.byType(Card),
            ),
          ).bottom;
        }
        final card = r(
          t,
          find.ancestor(of: find.text(n), matching: find.byType(Card)),
        );
        expect(card.top, acima + 24, reason: n);
        expect(card.left, 16);
        expect(card.width, 328);
        final ic = r(t, find.byIcon(icones[i]));
        expect(ic.size, const Size(28, 28), reason: n);
        expect(ic.left, 32);
        expect(r(t, find.text(n)).left, ic.right + 12);
        expect(r(t, find.text(n)).top, card.top + 16);
        expect(estilo(t, find.text(n)).fontSize, 19);
        expect(estilo(t, find.text(n)).fontWeight, FontWeight.w500);
        final desligada = i == 1 || i == 2;
        final status = find.descendant(
          of: find.ancestor(of: find.text(n), matching: find.byType(Card)),
          matching: find.text(desligada ? 'Desativada' : 'Ativada'),
        );
        final marca = find.descendant(
          of: find.ancestor(of: find.text(n), matching: find.byType(Card)),
          matching: find.byIcon(
            desligada ? Icons.warning_amber : Icons.check_circle,
          ),
        );
        expect(t.getSize(marca), const Size(18, 18));
        expect(
          t.widget<Icon>(marca).color,
          desligada ? _cor.error : _cor.primary,
        );
        expect(r(t, marca).left, r(t, find.text(n)).left);
        expect(r(t, status).left, r(t, marca).right + 4);
        expect(r(t, status).top, closeTo(r(t, find.text(n)).bottom, 0.5));
        expect(estilo(t, status).fontSize, 16);
        expect(estilo(t, status).color, _cor.onSurfaceVariant);
        final ativar = find.descendant(
          of: find.ancestor(of: find.text(n), matching: find.byType(Card)),
          matching: find.widgetWithText(OutlinedButton, 'Ativar'),
        );
        if (desligada) {
          final b = r(t, ativar);
          expect(b.top, r(t, status).bottom + 16);
          expect(b.left, 32);
          expect(b.width, 296);
          expect(b.height, 48);
          expect(card.bottom, b.bottom + 16);
        } else {
          expect(ativar, findsNothing);
          expect(card.bottom, r(t, status).bottom + 16);
        }
        acima = card.bottom;
      }
      await t.tap(find.widgetWithText(OutlinedButton, 'Ativar').last);
      await assentar(t);
      expect(pedidas, [Permissao.bateria]);
      await fechar(t, db);
    });
  });

  group('T12, T19 e T20: viagens', () {
    Finder cardDe(String texto) =>
        find.ancestor(of: find.text(texto), matching: find.byType(Card));

    testWidgets('T12 medidas', (t) async {
      final db = await ir(t, 'T12');
      expect(t.getSize(find.byType(AppBar)).height, 64);
      expect(estilo(t, find.text('Planejar viagem')).fontSize, 24);
      var acima = const Rect.fromLTRB(16, 0, 344, 64);
      for (final (rotulo, valor) in [
        ('Destino (opcional)', 'Florianópolis'),
        ('Ida', '18/12/2026'),
        ('Volta', '24/12/2026'),
      ]) {
        final c = campo(t, rotulo);
        expect(c.top, closeTo(acima.bottom + 16, 0.5), reason: rotulo);
        expect(find.text(valor), findsOneWidget, reason: rotulo);
        acima = c;
      }
      final card = r(t, cardDe('7 dias de viagem'));
      expect(card, Rect.fromLTWH(16, acima.bottom + 16, 328, card.height));
      final ic = r(t, find.byIcon(Icons.event_outlined));
      expect(ic, Rect.fromLTWH(32, card.top + 16, 28, 28));
      final titulo = find.text('7 dias de viagem');
      expect(r(t, titulo).left, ic.right + 12);
      expect(r(t, titulo).center.dy, closeTo(ic.center.dy, 0.5));
      expect(estilo(t, titulo).fontSize, 19);
      expect(estilo(t, titulo).fontWeight, FontWeight.w500);
      final sm = find.text('Levar doses de 7 dias + 2 dias de margem.');
      expect(r(t, sm).topLeft, Offset(32, ic.bottom + 16));
      expect(estilo(t, sm).fontSize, 16);
      expect(estilo(t, sm).color, _cor.onSurfaceVariant);
      expect(card.bottom, r(t, sm).bottom + 16);
      final notas = campo(t, 'Anotações (opcional)', altura: 104);
      expect(notas.top, closeTo(card.bottom + 16, 0.5));
      expect(find.text('Levar o cartão do plano de saúde.'), findsOneWidget);
      expect(find.text('Apagar viagem'), findsNothing);
      final salvar = find.widgetWithText(FilledButton, 'Salvar viagem');
      rodape(t, salvar, 64);

      await t.tap(salvar);
      await assentar(t);
      final v = await _aViagem(t, db);
      expect(v.destino, 'Florianópolis');
      expect(v.anotacoes, 'Levar o cartão do plano de saúde.');
      expect(v.ida, DateTime(2026, 12, 18));
      expect(v.volta, DateTime(2026, 12, 24));
      expect(find.text('Lista da mala'), findsOneWidget, reason: 'abre o T20');
      await fechar(t, db);
    });

    testWidgets('T12b editar e T12c apagar', (t) async {
      final db = await ir(t, 'T12b');
      expect(estilo(t, find.text('Editar viagem')).fontSize, 24);
      expect(find.text('20/12/2026'), findsOneWidget);
      expect(find.text('Levar o cartão do plano de saúde.'), findsOneWidget);
      await t.scrollUntilVisible(
        find.text('Apagar viagem'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      final notas = campo(t, 'Anotações (opcional)', altura: 104);
      final apagar = find.widgetWithText(TextButton, 'Apagar viagem');
      expect(r(t, apagar).top, closeTo(notas.bottom + 16, 0.5));
      expect(estilo(t, find.text('Apagar viagem')).color, _cor.error);
      expect(
        t.widget<Icon>(find.byIcon(Icons.delete_outline)).color ??
            IconTheme.of(t.element(find.byIcon(Icons.delete_outline))).color,
        _cor.error,
      );
      rodape(t, find.widgetWithText(FilledButton, 'Salvar viagem'), 64);

      await t.tap(apagar);
      await assentar(t);
      expect(find.text('Apagar a viagem para Florianópolis?'), findsOneWidget);
      expect(
        find.text('A lista da mala e as anotações também serão apagadas.'),
        findsOneWidget,
      );
      await t.tap(find.widgetWithText(FilledButton, 'Apagar'));
      await assentar(t);
      expect(await t.runAsync(() => db.select(db.viagens).get()), isEmpty);
      expect(
        find.text('Nenhuma viagem ainda'),
        findsOneWidget,
        reason: 'volta ao T19',
      );
      await fechar(t, db);
    });

    testWidgets('T19 medidas', (t) async {
      final db = await ir(t, 'T19');
      expect(estilo(t, find.text('Viagens')).fontSize, 24);
      final proximas = r(t, find.text('Próximas'));
      expect(proximas.topLeft, const Offset(16, 64 + 16));
      expect(estilo(t, find.text('Próximas')).fontSize, 19);
      expect(estilo(t, find.text('Próximas')).color, _cor.onSurfaceVariant);
      final flo = r(t, cardDe('Florianópolis'));
      expect(flo, Rect.fromLTWH(16, proximas.bottom + 8, 328, flo.height));
      expect(find.text('20/12 a 27/12 · 8 dias'), findsOneWidget);
      final passadas = r(t, find.text('Passadas'));
      expect(passadas.top, flo.bottom + 32);
      final camp = r(t, cardDe('Campinas'));
      expect(camp.top, passadas.bottom + 8);
      expect(find.text('05/10 a 08/10 · 4 dias'), findsOneWidget);
      final sem = r(t, cardDe('Viagem sem destino'));
      expect(sem.top, camp.bottom + 24);
      expect(find.text('12/07 a 14/07 · 3 dias'), findsOneWidget);
      final ic = r(
        t,
        find.descendant(
          of: cardDe('Florianópolis'),
          matching: find.byIcon(Icons.luggage_outlined),
        ),
      );
      expect(ic, Rect.fromLTWH(32, flo.center.dy - 14, 28, 28));
      final fab = r(t, find.byType(FloatingActionButton));
      expect(fab.right, 344);
      expect(fab.bottom, 720 - 16);
      expect(fab.height, 64);
      expect(find.text('Nova viagem'), findsOneWidget);
      await fechar(t, db);
    });

    testWidgets('T19b vazio', (t) async {
      final db = await ir(t, 'T19b');
      expect(find.text('Nenhuma viagem ainda'), findsOneWidget);
      final mala = r(t, find.byIcon(Icons.luggage_outlined));
      expect(mala.size, const Size(72, 72));
      expect(mala.center.dx, 180);
      expect(
        estilo(t, find.text('Nenhuma viagem ainda')).fontWeight,
        FontWeight.w500,
      );
      final area = r(t, find.byType(EstadoVazio));
      expect(area.top, 64 + 8, reason: '8 do Padding + 8 do EstadoVazio = 16');
      expect(
        find.text('Planeje para saber quanto remédio levar.'),
        findsOneWidget,
      );
      rodapeVazio(t, 'Planejar viagem');
      expect(find.byType(FloatingActionButton), findsNothing);
      await fechar(t, db);
    });

    testWidgets('T20 medidas', (t) async {
      final db = await ir(t, 'T20');
      final pedidos = <String>[];
      abrirMapa = (d) async => pedidos.add(d);
      expect(estilo(t, find.text('Florianópolis')).fontSize, 24);
      final sub = find.text('20/12 a 27/12 · 8 dias');
      expect(r(t, sub).topLeft, const Offset(16, 80));
      expect(estilo(t, sub).fontSize, 17);
      expect(estilo(t, sub).color, _cor.onSurfaceVariant);
      final clima = r(t, cardDe('Clima em Florianópolis'));
      expect(
        clima,
        Rect.fromLTWH(16, r(t, sub).bottom + 8 + 8, 328, clima.height),
      );
      final nuvem = r(t, find.byIcon(Icons.filter_drama_outlined));
      expect(nuvem.left, 32);
      expect(r(t, find.text('Clima em Florianópolis')).left, nuvem.right + 12);
      expect(r(t, find.text('Clima em Florianópolis')).top, clima.top + 16);
      final previsao = find.text('Previsão para os dias da viagem');
      expect(
        r(t, previsao).top,
        r(t, find.text('Clima em Florianópolis')).bottom,
      );
      var x = 32.0;
      for (final (rotulo, valor) in [
        ('Mínima', '19°'),
        ('Máxima', '28°'),
        ('Chuva', '3 dias'),
      ]) {
        expect(r(t, find.text(rotulo)).left, closeTo(x, 0.01), reason: rotulo);
        expect(r(t, find.text(rotulo)).top, r(t, previsao).bottom + 16);
        expect(estilo(t, find.text(rotulo)).fontSize, 16);
        expect(r(t, find.text(valor)).left, closeTo(x, 0.01), reason: valor);
        expect(r(t, find.text(valor)).top, r(t, find.text(rotulo)).bottom);
        expect(estilo(t, find.text(valor)).fontSize, 24);
        expect(estilo(t, find.text(valor)).fontWeight, FontWeight.w500);
        x += (296 - 24) / 3 + 12;
      }
      final fonte = find.text('Fonte: Open-Meteo');
      expect(r(t, fonte).top, r(t, find.text('19°')).bottom + 16);
      expect(clima.bottom, r(t, fonte).bottom + 16);
      var acima = clima.bottom;
      for (final (ic, titulo, detalhe, fim) in [
        (
          Icons.luggage_outlined,
          'Lista da mala',
          '1 de 2 na mala · 1 falta comprar',
          Icons.chevron_right,
        ),
        (
          Icons.fact_check_outlined,
          'Conferência antes de sair',
          'Ainda não feita',
          Icons.chevron_right,
        ),
        (
          Icons.map_outlined,
          'Ver no mapa',
          'Abre o Google Maps em Florianópolis',
          Icons.open_in_new,
        ),
      ]) {
        final card = r(t, cardDe(titulo));
        expect(
          card,
          Rect.fromLTWH(16, acima + 24, 328, card.height),
          reason: titulo,
        );
        final icone = r(
          t,
          find.descendant(of: cardDe(titulo), matching: find.byIcon(ic)),
        );
        expect(icone.left, 32);
        expect(icone.center.dy, closeTo(card.center.dy, 0.5));
        expect(r(t, find.text(titulo)).left, icone.right + 12);
        expect(r(t, find.text(titulo)).top, card.top + 16);
        expect(estilo(t, find.text(titulo)).fontWeight, FontWeight.w500);
        expect(find.text(detalhe), findsOneWidget, reason: titulo);
        expect(r(t, find.text(detalhe)).top, r(t, find.text(titulo)).bottom);
        expect(card.bottom, r(t, find.text(detalhe)).bottom + 16);
        final seta = r(
          t,
          find.descendant(of: cardDe(titulo), matching: find.byIcon(fim)),
        );
        expect(seta.right, 344 - 16);
        acima = card.bottom;
      }
      final pos = t
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      pos.jumpTo(pos.maxScrollExtent);
      await t.pump();
      acima -= pos.pixels;
      final notas = cardDe('Anotações');
      expect(r(t, notas).top, acima + 24);
      final texto = find.text('Levar o cartão do plano de saúde.');
      expect(r(t, texto).top, r(t, find.byIcon(Icons.notes)).bottom + 16);
      expect(estilo(t, texto).fontSize, 19);
      expect(r(t, notas).bottom, r(t, texto).bottom + 16);
      final editar = find.widgetWithText(OutlinedButton, 'Editar viagem');
      rodape(t, editar, 56);

      await t.tap(find.text('Ver no mapa'));
      await assentar(t);
      expect(pedidos, ['Florianópolis']);
      await fechar(t, db);
    });
  });

  group('T20b e T20c: clima típico e sem internet', () {
    testWidgets('T20b típico da época', (t) async {
      final db = await ir(t, 'T20b');
      expect(find.text('10/03 a 17/03 · 8 dias'), findsOneWidget);
      expect(
        find.text('Típico da época: as mesmas datas em 2026'),
        findsOneWidget,
      );
      expect(find.text('20°'), findsOneWidget);
      expect(find.text('29°'), findsOneWidget);
      expect(find.text('2 dias'), findsOneWidget);
      expect(
        find.text('A previsão aparece 16 dias antes da ida. Fonte: Open-Meteo'),
        findsOneWidget,
      );
      await fechar(t, db);
    });

    testWidgets('destino não achado: sem card de clima e sem buraco', (
      t,
    ) async {
      buscarClima = (_, _) async => null;
      final db = await ir(t, 'T20');
      expect(find.text('Clima em Florianópolis'), findsNothing);
      final mala = find.ancestor(
        of: find.text('Lista da mala'),
        matching: find.byType(Card),
      );
      expect(
        r(t, mala).top,
        r(t, find.text('20/12 a 27/12 · 8 dias')).bottom + 8 + 8,
      );
      await fechar(t, db);
    });

    testWidgets('T20c sem internet', (t) async {
      final db = await ir(t, 'T20c');
      final card = find.ancestor(
        of: find.text('Clima em Florianópolis'),
        matching: find.byType(Card),
      );
      expect(
        find.descendant(
          of: card,
          matching: find.byIcon(Icons.cloud_off_outlined),
        ),
        findsOneWidget,
      );
      final aviso = find.text(
        'Sem internet agora. O clima aparece quando conectar.',
      );
      expect(aviso, findsOneWidget);
      expect(find.text('Mínima'), findsNothing);
      expect(r(t, card).bottom, r(t, aviso).bottom + 16);
      await fechar(t, db);
    });
  });

  group('T13 Lista da mala e T14 Antes de sair', () {
    testWidgets('T13 medidas', (t) async {
      final db = await ir(t, 'T13');
      final c = (
        error: const Color(0xFFB3261E),
        errorContainer: const Color(0xFFF9DEDC),
      );
      final sub = find.text('Viagem de 20/12 a 27/12');
      expect(r(t, sub).topLeft, const Offset(16, 80));
      expect(estilo(t, sub).fontSize, 17);
      expect(estilo(t, sub).color, _cor.onSurfaceVariant);
      Finder cardDe(String nome) =>
          find.ancestor(of: find.text(nome), matching: find.byType(Card));
      Finder em(String nome, Finder f) =>
          find.descendant(of: cardDe(nome), matching: f);

      final los = r(t, cardDe('Losartana'));
      expect(los, Rect.fromLTWH(16, r(t, sub).bottom + 8 + 8, 328, los.height));
      expect(t.widget<Card>(cardDe('Losartana')).color, c.errorContainer);
      final foto = r(t, em('Losartana', find.byType(FotoRemedio)));
      expect(foto, Rect.fromLTWH(32, los.top + 16, 64, 64));
      expect(r(t, find.text('Losartana')).left, foto.right + 12);
      final sm = find.text('Levar 20 · tem só 12');
      expect(r(t, sm).left, foto.right + 12);
      expect(estilo(t, sm).fontSize, 16);
      expect(estilo(t, sm).color, _cor.onSurfaceVariant);
      final selo = r(t, em('Losartana', find.byType(Selo)));
      expect(selo.topLeft, Offset(32, foto.bottom + 16));
      expect(t.widget<Selo>(em('Losartana', find.byType(Selo))).fundo, c.error);
      expect(find.text('Falta comprar'), findsOneWidget);
      final compra = r(
        t,
        find.widgetWithText(OutlinedButton, 'Registrar compra'),
      );
      expect(compra, Rect.fromLTWH(32, selo.bottom + 16, 296, 48));
      final vazio = r(
        t,
        em('Losartana', find.byIcon(Icons.check_box_outline_blank)),
      );
      final linha = r(
        t,
        find
            .ancestor(
              of: em('Losartana', find.text('Na mala')),
              matching: find.byType(InkWell),
            )
            .first,
      );
      expect(linha, Rect.fromLTWH(32, compra.bottom + 16, 296, 48));
      expect(vazio, Rect.fromLTWH(32, linha.center.dy - 14, 28, 28));
      expect(
        t
            .widget<Icon>(
              em('Losartana', find.byIcon(Icons.check_box_outline_blank)),
            )
            .color,
        _cor.onSurfaceVariant,
      );
      final naMala = em('Losartana', find.text('Na mala'));
      expect(r(t, naMala).left, vazio.right + 12);
      expect(estilo(t, naMala).fontSize, 19);
      expect(estilo(t, naMala).fontWeight, FontWeight.w400);
      expect(los.bottom, linha.bottom + 16);

      final met = r(t, cardDe('Metformina'));
      expect(met.top, los.bottom + 24);
      expect(
        t.widget<Card>(cardDe('Metformina')).color,
        isNot(c.errorContainer),
      );
      expect(find.text('Levar 10 comprimidos'), findsOneWidget);
      final fotoM = r(t, em('Metformina', find.byType(FotoRemedio)));
      final cheio = em('Metformina', find.byIcon(Icons.check_box));
      expect(r(t, cheio).center.dy, closeTo(fotoM.bottom + 16 + 24, 0.5));
      expect(t.widget<Icon>(cheio).color, _cor.primary);
      expect(met.bottom, fotoM.bottom + 16 + 48 + 16);
      rodape(
        t,
        find.widgetWithText(FilledButton, 'Conferir antes de sair'),
        64,
      );

      await t.tap(naMala);
      await assentar(t);
      final mala = await t.runAsync(() => db.mala(1));
      expect(
        mala!.firstWhere((i) => i.remedio.nome == 'Losartana').naMala,
        isTrue,
      );
      await fechar(t, db);
    });

    testWidgets('T14 medidas', (t) async {
      final db = await ir(t, 'T14');
      expect(estilo(t, find.text('Antes de sair')).fontSize, 24);
      final mala = r(t, find.byIcon(Icons.luggage_outlined));
      expect(mala, const Rect.fromLTWH(180 - 36, 80, 72, 72));
      expect(
        t.widget<Icon>(find.byIcon(Icons.luggage_outlined)).color,
        _cor.primary,
      );
      final titulo = find.text('Pegou os remédios?');
      expect(r(t, titulo).top, mala.bottom + 24);
      expect(r(t, titulo).center.dx, closeTo(180, 0.5));
      expect(estilo(t, titulo).fontSize, 30);
      expect(estilo(t, titulo).fontWeight, FontWeight.w500);
      final card = r(t, find.byType(Card));
      expect(
        card,
        Rect.fromLTWH(16, r(t, titulo).bottom + 24, 328, card.height),
      );
      final l1 = r(
        t,
        find
            .ancestor(
              of: find.text('Losartana · 20'),
              matching: find.byType(InkWell),
            )
            .first,
      );
      final l2 = r(
        t,
        find
            .ancestor(
              of: find.text('Metformina · 10'),
              matching: find.byType(InkWell),
            )
            .first,
      );
      expect(l1, Rect.fromLTWH(32, card.top + 16, 296, 48));
      expect(l2, Rect.fromLTWH(32, l1.bottom + 16, 296, 48));
      expect(card.bottom, l2.bottom + 16);
      expect(
        find.byIcon(Icons.check_box),
        findsOneWidget,
        reason: 'marcado na hora',
      );
      expect(find.byIcon(Icons.check_box_outline_blank), findsOneWidget);
      expect(estilo(t, find.text('Losartana · 20')).fontSize, 19);
      final peguei = find.widgetWithText(FilledButton, 'Peguei tudo');
      rodape(t, peguei, 64);
      final depois = r(
        t,
        find.widgetWithText(TextButton, 'Lembrar mais tarde'),
      );
      expect(depois, Rect.fromLTWH(16, r(t, peguei).bottom + 12, 328, 56));
      expect(depois.bottom, 720 - 16);

      await t.tap(peguei);
      await assentar(t);
      expect((await _aViagem(t, db)).conferidaEm, _agora);
      expect(find.text('Pegou os remédios?'), findsNothing);
      expect(
        find.text('Feita em 17/12 às 12:05'),
        findsOneWidget,
        reason: 'volta ao T20',
      );
      await fechar(t, db);
    });
  });

  testWidgets('T14 começa desmarcado; lembrar mais tarde adia 30 min', (
    t,
  ) async {
    final db = await ir(t, 'T13');
    await _ir(t, 'Conferir antes de sair');
    expect(find.byIcon(Icons.check_box), findsNothing);
    expect(find.byIcon(Icons.check_box_outline_blank), findsNWidgets(2));
    await t.tap(find.text('Lembrar mais tarde'));
    await assentar(t);
    final v = await _aViagem(t, db);
    expect(v.lembrarDepois, _agora.add(const Duration(minutes: 30)));
    expect(v.conferidaEm, isNull);
    expect(find.text('Pegou os remédios?'), findsNothing);
    await fechar(t, db);
  });

  group('T18 Ajustar estoque', () {
    testWidgets('medidas', (t) async {
      final db = await ir(t, 'T18');
      final titulo = find.text('Quantos comprimidos você tem?');
      expect(estilo(t, titulo).fontSize, 24);
      final dlg = r(
        t,
        find
            .descendant(
              of: find.byType(Dialog),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(dlg.left, 24);
      expect(dlg.width, 312);
      final texto = find.text('Conte o que tem em casa. O app calculava 0.');
      expect(r(t, texto).top, r(t, titulo).bottom + 16);
      final valor = find.descendant(
        of: find.byType(Dialog),
        matching: find.text('0'),
      );
      final caixa = r(
        t,
        find.ancestor(of: valor, matching: find.byType(ConstrainedBox)).first,
      );
      expect(caixa.width, 72);
      expect(caixa.center.dx, 180, reason: 'contador centralizado');
      final menos = r(
        t,
        find.widgetWithIcon(IconButton, Icons.remove_circle_outline).last,
      );
      expect(caixa.left - menos.right, 16);
      expect(menos.top, closeTo(r(t, texto).bottom + 16, 0.5));
      final cancelar = r(t, find.widgetWithText(OutlinedButton, 'Cancelar'));
      final salvar = r(t, find.widgetWithText(FilledButton, 'Salvar').last);
      expect(cancelar, Rect.fromLTWH(48, menos.bottom + 16, 128, 48));
      expect(salvar, Rect.fromLTWH(184, cancelar.top, 128, 48));
      await t.tap(find.byTooltip('Mais').last);
      await t.pump();
      await t.tap(find.widgetWithText(FilledButton, 'Salvar').last);
      await assentar(t);
      expect(find.text('¼ comprimido'), findsOneWidget, reason: 'ajuste grava');
      await fechar(t, db);
    });
  });

  group('T4c Detalhe sem horário', () {
    testWidgets('medidas e abre T6', (t) async {
      final db = await ir(t, 'T4c');
      final cards = find.byType(Card);
      expect(find.text('30 comprimidos'), findsOneWidget);
      expect(find.byType(Selo), findsNothing);
      final c2 = r(t, cards.at(1));
      expect(c2.top, r(t, cards.at(0)).bottom + 24);
      final titulo = r(t, find.text('Horários'));
      expect(titulo.topLeft, Offset(32, c2.top + 16));
      final nenhum = find.text('Nenhum horário marcado');
      expect(r(t, nenhum).topLeft, Offset(32, titulo.bottom + 16));
      expect(estilo(t, nenhum).fontSize, 16);
      expect(estilo(t, nenhum).color, _cor.onSurfaceVariant);
      final adicionar = find.widgetWithText(
        OutlinedButton,
        'Adicionar horários',
      );
      final a = r(t, adicionar);
      expect(a, Rect.fromLTWH(32, r(t, nenhum).bottom + 16, 296, 48));
      expect(c2.bottom, a.bottom + 16);
      expect(find.text('Mudar horários'), findsNothing);
      await t.ensureVisible(find.text('Nenhuma dose registrada'));
      await t.pumpAndSettle();
      expect(r(t, cards.at(2)).top, c2.bottom + 24);

      await t.ensureVisible(adicionar);
      await t.pumpAndSettle();
      await t.tap(adicionar);
      await assentar(t);
      expect(find.text('Adicionar horário'), findsOneWidget, reason: 'T6');
      await fechar(t, db);
    });
  });

  group('T4b, T17, T17b e T1e: dose extra', () {
    testWidgets('T4b medidas', (t) async {
      final db = await ir(t, 'T4b');
      expect(find.text('380 gotas'), findsOneWidget);
      final dura = find.text('Dura uns 570 dias');
      expect(dura, findsOneWidget, reason: '380 ÷ (20 ÷ 30)');
      expect(
        find.text('Uso: só quando precisa · média de 0,67 gota por dia'),
        findsOneWidget,
      );
      final qp = find.ancestor(
        of: find.text('Quando preciso'),
        matching: find.byType(Card),
      );
      expect(r(t, qp).top, r(t, find.byType(Card).first).bottom + 24);
      await t.ensureVisible(qp);
      await t.pumpAndSettle();
      final regra = find.text('20 gotas · a cada 6 horas · até 4 por dia');
      expect(estilo(t, regra).fontSize, 19);
      expect(r(t, regra).top, r(t, find.text('Quando preciso')).bottom + 16);
      final hoje = find.text('Hoje: 1 de 4 · última às 08:10');
      expect(r(t, hoje).top, r(t, regra).bottom + 16);
      expect(estilo(t, hoje).fontSize, 16);
      final horarios = find.ancestor(
        of: find.text('Horários'),
        matching: find.byType(Card),
      );
      await t.ensureVisible(horarios);
      await t.pumpAndSettle();
      expect(r(t, horarios).top, r(t, qp).bottom + 24, reason: 'depois');
      expect(
        find.widgetWithText(OutlinedButton, 'Adicionar horários'),
        findsOneWidget,
      );
      await t.ensureVisible(find.text('Extra · 20 gotas · dor'));
      await t.pumpAndSettle();
      final extra = find.byIcon(Icons.add_circle_outline).first;
      expect(t.widget<Icon>(extra).color, _cor.primary);
      expect(find.text('17/12 · 08:10'), findsOneWidget);
      final tomar = find.widgetWithText(FilledButton, 'Tomar dose extra');
      final comprar = find.widgetWithText(OutlinedButton, 'Comprar');
      final editar = find.widgetWithText(TextButton, 'Editar remédio');
      rodape(t, tomar, 64);
      rodape(t, comprar, 56);
      rodape(t, editar, 56);
      expect(r(t, comprar).top, r(t, tomar).bottom + 12);
      expect(r(t, editar).top, r(t, comprar).bottom + 12);
      expect(r(t, editar).bottom, 720 - 16);
      await fechar(t, db);
    });

    testWidgets('T17 folha', (t) async {
      final db = await ir(t, 'T17');
      final folha = r(t, find.byType(BottomSheet));
      expect(folha.left, 0);
      expect(folha.width, 360);
      expect(
        t.widget<ModalBarrier>(find.byType(ModalBarrier).last).color,
        Colors.black.withValues(alpha: 0.32),
      );
      final titulo = find.text('Dose extra de Dipirona');
      expect(estilo(t, titulo).fontSize, 24);
      final rotuloHora = find
          .ancestor(of: find.text('Hora'), matching: find.byType(ColoredBox))
          .first;
      expect(t.widget<ColoredBox>(rotuloHora).color, const Color(0xFFEAF0EA));
      expect(r(t, titulo).left, 24);
      final info = find.text(
        'Hoje: 1 de 4 · última às 08:10\nPode tomar a partir das 14:10',
      );
      expect(info, findsOneWidget);
      final caixaInfo = r(
        t,
        find.ancestor(of: info, matching: find.byType(Container)).first,
      );
      expect(caixaInfo.left, 24);
      expect(caixaInfo.width, 312);
      expect(caixaInfo.top, r(t, titulo).bottom + 16);
      final qtd = r(t, find.text('Quantidade'));
      expect(qtd.top, caixaInfo.bottom + 16);
      expect(find.text('20'), findsOneWidget);
      expect(find.text('gotas'), findsOneWidget, reason: 'unidade embaixo');
      final menos = r(
        t,
        find.widgetWithIcon(IconButton, Icons.remove_circle_outline).last,
      );
      expect(menos.top, closeTo(qtd.bottom + 8, 0.5));
      final hora = campo(t, 'Hora', x: 24, largura: 312);
      expect(hora.top, closeTo(menos.bottom + 16, 0.5));
      expect(find.text('Agora, 12:05'), findsOneWidget);
      final motivo = r(t, find.text('Motivo (opcional)'));
      expect(motivo.top, closeTo(hora.bottom + 16, 0.5));
      final dor = r(
        t,
        find
            .ancestor(of: find.text('Dor'), matching: find.byType(Material))
            .first,
      );
      expect(dor.top, closeTo(motivo.bottom + 8, 0.5));
      expect(dor.height, 40);
      final cancelar = r(t, find.widgetWithText(OutlinedButton, 'Cancelar'));
      final registrar = r(t, find.widgetWithText(FilledButton, 'Registrar'));
      expect(cancelar.top, closeTo(dor.bottom + 16, 0.5));
      expect(cancelar.height, 48);
      expect(cancelar.left, 24);
      expect(registrar.right, 336);
      expect(registrar.left - cancelar.right, 8);
      expect(cancelar.width, registrar.width);
      await fechar(t, db);
    });

    testWidgets('T17c escolher o remédio', (t) async {
      final db = await ir(t, 'T17c');
      final titulo = r(t, find.text('Dose extra'));
      final remedio = campo(t, 'Remédio', x: 24, largura: 312);
      expect(remedio.top, closeTo(titulo.bottom + 16, 0.5));
      expect(find.text('Dipirona'), findsWidgets);
      await fechar(t, db);
    });

    testWidgets('T17b aviso de intervalo', (t) async {
      final db = await ir(t, 'T17b');
      expect(find.text('Ainda não deu 6 horas'), findsOneWidget);
      expect(
        find.text('Dose extra de Dipirona'),
        findsOneWidget,
        reason: 'folha atrás',
      );
      expect(
        t.widget<ModalBarrier>(find.byType(ModalBarrier).last).color?.a ?? 0,
        0,
        reason: 'um véu só',
      );
      expect(
        find.text(
          'A última dose foi às 08:10. A próxima pode ser às 14:10.\n'
          'Se precisa agora, fale com seu médico.',
        ),
        findsOneWidget,
      );
      final fundo = find
          .descendant(
            of: find.widgetWithText(FilledButton, 'Registrar').last,
            matching: find.byType(Material),
          )
          .first;
      expect(t.widget<Material>(fundo).color, _cor.error);
      await t.tap(find.widgetWithText(FilledButton, 'Registrar').last);
      await assentar(t);
      expect(
        await t.runAsync(() => db.select(db.dosesExtras).get()),
        hasLength(2),
        reason: 'avisa, não proíbe',
      );
      await fechar(t, db);
    });

    testWidgets('T1f vazio com uso quando precisa', (t) async {
      final db = await ir(t, 'T1f');
      expect(find.text('Nenhuma dose hoje'), findsOneWidget);
      final botao = r(
        t,
        find.widgetWithText(OutlinedButton, 'Tomar dose extra'),
      );
      expect(botao.left, 16);
      expect(botao.width, 328);
      expect(botao.height, 56);
      expect(
        botao.top,
        r(t, find.text('Cadastre horários na aba Remédios.')).bottom + 12,
      );
      await fechar(t, db);
    });

    testWidgets('T1e Hoje com dose extra', (t) async {
      final db = await ir(t, 'T1e');
      final extra = find.ancestor(
        of: find.text('20 gotas · dor'),
        matching: find.byType(Card),
      );
      await t.scrollUntilVisible(
        find.text('20 gotas · dor'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.ensureVisible(extra);
      await t.pumpAndSettle();
      expect(
        find.descendant(of: extra, matching: find.text('08:10')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: extra, matching: find.text('Extra')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: extra, matching: find.byType(FilledButton)),
        findsNothing,
      );
      expect(
        r(t, extra).top,
        r(t, find.text('Agora', skipOffstage: false)).bottom + 8,
        reason: 'extra primeiro na seção Agora',
      );
      final botao = find.widgetWithText(OutlinedButton, 'Tomar dose extra');
      await t.scrollUntilVisible(
        botao,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
      expect(r(t, botao).height, 56);
      expect(r(t, botao).width, 328);
      await fechar(t, db);
    });
  });

  group('T7 Registrar compra', () {
    testWidgets('medidas', (t) async {
      final db = await ir(t, 'T7');
      final remedio = find.byType(DropdownButtonFormField<int>);
      final rRemedio = campo(t, 'Remédio');
      expect(rRemedio.top, 80);
      final escolhidoX = r(
        t,
        find.descendant(of: remedio, matching: find.text('Losartana')),
      );
      expect(escolhidoX.left, 30);
      final seta = r(
        t,
        find.descendant(
          of: remedio,
          matching: find.byIcon(Icons.arrow_drop_down),
        ),
      );
      final bordaRemedio = r(t, remedio);
      expect(seta, Rect.fromLTWH(306, bordaRemedio.top + 14, 28, 28));
      await t.tap(remedio);
      await t.pumpAndSettle();
      final menu = r(
        t,
        find
            .ancestor(
              of: find.text('Metformina').last,
              matching: find.byType(Material),
            )
            .last,
      );
      expect(
        menu.left,
        greaterThanOrEqualTo(16),
        reason: 'menu longe da borda',
      );
      expect(menu.right, lessThanOrEqualTo(344), reason: 'menu longe da borda');
      await t.tap(find.text('Losartana').last);
      await t.pumpAndSettle();
      final escolhido = find.descendant(
        of: remedio,
        matching: find.text('Losartana'),
      );
      expect(estilo(t, escolhido).fontSize, 19);
      expect(estilo(t, escolhido).fontWeight, FontWeight.w400);
      final emb = campo(t, 'Embalagem');
      expect(emb.top, closeTo(rRemedio.bottom + 16, 0.5));
      expect(find.text('Caixa'), findsWidgets);
      final menos = r(
        t,
        find.widgetWithIcon(IconButton, Icons.remove_circle_outline),
      );
      expect(menos.top, closeTo(emb.bottom + 16, 0.5));
      expect(menos.right, 344 - 48 - 12 - 56 - 12);
      expect(
        find.text('1'),
        findsOneWidget,
        reason: 'contador só com o número',
      );
      var acima = Rect.fromLTRB(16, menos.top, 344, menos.bottom);
      for (final rotulo in ['Comprimidos por caixa', 'Valor pago', 'Data']) {
        final c = campo(t, rotulo);
        expect(c.top, closeTo(acima.bottom + 16, 0.5), reason: rotulo);
        acima = c;
      }
      expect(find.text('17/12/2026'), findsOneWidget);
      rodape(t, find.widgetWithText(FilledButton, 'Salvar compra'), 64);
      await fechar(t, db);
    });
  });

  group('T7c Registrar compra em frasco', () {
    testWidgets('medidas', (t) async {
      final db = await ir(t, 'T7c');
      final remedio = campo(t, 'Remédio');
      final emb = campo(t, 'Embalagem');
      expect(emb.top, remedio.bottom + 16);
      expect(find.text('Frasco'), findsWidgets);
      final qtd = r(t, find.text('Quantidade'));
      expect(qtd.left, 16);
      expect(estilo(t, find.text('Quantidade')).fontSize, 19);
      final menos = r(
        t,
        find.widgetWithIcon(IconButton, Icons.remove_circle_outline),
      );
      expect(menos.size, const Size(48, 48));
      expect(
        t
            .widget<IconButton>(
              find.widgetWithIcon(IconButton, Icons.remove_circle_outline),
            )
            .onPressed,
        isNull,
        reason: '− desabilitado no valor mínimo',
      );
      expect(menos.top, closeTo(emb.bottom + 16, 0.5));
      final ml = campo(t, 'ml por frasco');
      expect(ml.top, closeTo(menos.bottom + 16, 0.5));
      final info = find.textContaining('400 gotas', findRichText: true);
      expect(info, findsOneWidget);
      expect(
        find.textContaining('20 ml × 20 gotas por ml', findRichText: true),
        findsOneWidget,
      );
      final caixa = r(
        t,
        find.ancestor(of: info, matching: find.byType(Container)).first,
      );
      expect(caixa, Rect.fromLTWH(16, ml.bottom + 16, 328, caixa.height));
      expect(r(t, info).left, 32);
      expect(r(t, info).top, caixa.top + 12);
      final span =
          (t.renderObject<RenderParagraph>(info).text as TextSpan)
                  .children!
                  .first
              as TextSpan;
      expect(span.style!.fontSize, 17);
      expect(span.style!.color, const Color(0xFF00210F));
      final valor = campo(t, 'Valor pago');
      expect(valor.top, caixa.bottom + 16);
      await fechar(t, db);
    });
  });

  group('T7b Editar compra', () {
    testWidgets('medidas', (t) async {
      final db = await ir(t, 'T7b');
      expect(find.text('Editar compra'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(DropdownButtonFormField<int>),
          matching: find.text('Metformina'),
        ),
        findsOneWidget,
      );
      expect(find.text('42'), findsOneWidget);
      expect(find.text('18,50'), findsOneWidget);
      expect(find.text('02/12/2026'), findsOneWidget);
      final apagar = find.widgetWithText(TextButton, 'Apagar compra');
      expect(r(t, apagar).top, campo(t, 'Data').bottom + 16);
      expect(r(t, apagar).left, 16);
      expect(r(t, apagar).width, 328);
      expect(r(t, apagar).height, 56);
      expect(estilo(t, find.text('Apagar compra')).color, _cor.error);
      rodape(t, find.widgetWithText(FilledButton, 'Salvar compra'), 64);
      await fechar(t, db);
    });
  });

  group('T8 Compras', () {
    testWidgets('medidas', (t) async {
      final db = await ir(t, 'T8');
      final titulo = r(t, find.text('Compras').first);
      expect(titulo.topLeft, const Offset(16, 80));
      final c1 = r(t, find.byType(Card).first);
      expect(c1.top, titulo.bottom + 4 + 8);
      expect(estilo(t, find.text('Gasto em dezembro')).fontSize, 16);
      expect(estilo(t, find.textContaining('18,50').first).fontSize, 34);
      expect(find.text('1 compra'), findsOneWidget);
      final c2 = r(t, find.byType(Card).at(1));
      expect(c2.top, c1.bottom + 24);
      expect(r(t, find.byType(FotoRemedio).first).size, const Size(64, 64));
      expect(find.text('42 comprimidos'), findsOneWidget);
      expect(find.text('02/12/2026'), findsOneWidget);
      expect(r(t, find.textContaining('18,50').last).right, c2.right - 16);
      final fab = find.byType(FloatingActionButton);
      expect(r(t, fab).right, 344);
      expect(r(t, fab).bottom, 720 - 80 - 16);
      expect(r(t, fab).height, 64);
      expect(t.getSize(icone(fab)), const Size(28, 28));
      await fechar(t, db);
    });

    testWidgets('T8b vazio', (t) async {
      final db = await ir(t, 'T8b');
      expect(find.text('Nenhuma compra registrada'), findsOneWidget);
      final vazio = find.descendant(
        of: find.byType(EstadoVazio),
        matching: find.byIcon(Icons.receipt_long_outlined),
      );
      expect(t.getSize(vazio), const Size(72, 72));
      expect(find.byType(FloatingActionButton), findsNothing);
      rodapeVazio(t, 'Registrar compra');
      await fechar(t, db);
    });
  });

  group('T9 Ler código', () {
    void visor(WidgetTester t, double fundo) {
      final escuro = find.byWidgetPredicate(
        (w) => w is ColoredBox && w.color == const Color(0xFF171D19),
      );
      final area = r(t, escuro);
      expect(area, Rect.fromLTRB(0, 64, 360, fundo));
      final moldura = find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.constraints ==
                const BoxConstraints.tightFor(width: 280, height: 160),
      );
      final m = r(t, moldura);
      expect(m.size, const Size(280, 160));
      expect(m.center.dx, 180);
      final borda = t.widget<Container>(moldura).decoration! as BoxDecoration;
      expect(borda.border, Border.all(color: Colors.white, width: 4));
      expect(borda.borderRadius, BorderRadius.circular(16));
      final texto = find.text(
        'Aponte a câmera para o código de barras da caixa',
      );
      expect(r(t, texto).top, m.bottom + 24);
      expect(r(t, texto).center.dx, 180);
      expect(estilo(t, texto).fontSize, 19);
      expect(estilo(t, texto).color, Colors.white);
      expect(
        m.top - area.top,
        closeTo(area.bottom - r(t, texto).bottom, 0.5),
        reason: 'centrado na vertical',
      );
    }

    void digitar(WidgetTester t) {
      final b = find.widgetWithText(OutlinedButton, 'Digitar à mão');
      rodape(t, b, 56);
      expect(r(t, b).bottom, 720 - 16);
      expect(
        t.getSize(find.byIcon(Icons.keyboard_outlined)),
        const Size(28, 28),
      );
      expect(estilo(t, find.text('Digitar à mão')).color, _cor.primary);
    }

    testWidgets('T9 lendo', (t) async {
      final db = await ir(t, 'T9');
      expect(r(t, find.text('Ler código')).left, 72);
      visor(t, 720 - 16 - 56 - 16);
      digitar(t);
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(Card), findsNothing);
      await fechar(t, db);
    });

    testWidgets('T9b código não encontrado', (t) async {
      final db = await ir(t, 'T9b');
      final tentar = find.widgetWithText(FilledButton, 'Tentar de novo');
      rodape(t, tentar, 64);
      expect(t.getSize(find.byIcon(Icons.refresh)), const Size(28, 28));
      final card = r(t, find.byType(Card));
      expect(card.left, 16);
      expect(card.width, 328);
      expect(card.bottom, r(t, tentar).top - 16);
      visor(t, card.top - 16);
      expect(t.widget<Card>(find.byType(Card)).color, const Color(0xFFF9DEDC));
      final erro = r(t, find.byIcon(Icons.error_outline));
      expect(erro.size, const Size(28, 28));
      expect(erro.left, 32);
      final titulo = find.text('Código não encontrado');
      expect(r(t, titulo).left, erro.right + 12);
      expect(r(t, titulo).top, card.top + 16);
      expect(estilo(t, titulo).fontSize, 19);
      expect(estilo(t, titulo).fontWeight, FontWeight.w500);
      final det = find.text('Tente de novo ou digite o nome do remédio.');
      expect(r(t, det).top, r(t, titulo).bottom);
      expect(r(t, det).bottom, card.bottom - 16);
      expect(estilo(t, det).fontSize, 16);
      expect(estilo(t, det).color, _cor.onSurfaceVariant);
      expect(
        r(t, find.widgetWithText(OutlinedButton, 'Digitar à mão')).top,
        r(t, tentar).bottom + 12,
      );
      digitar(t);

      buscarCaixa = (_) async => (
        nome: 'Losartana Potássica',
        tipo: null,
        dosagem: '50',
        unidade: 'mg',
      );
      _lerCodigo!('7891317427542');
      await assentar(t);
      expect(
        find.text('Código não encontrado'),
        findsOneWidget,
        reason: 'só lê de novo depois de "Tentar de novo"',
      );
      await _ir(t, 'Tentar de novo');
      expect(find.byType(Card), findsNothing);
      _lerCodigo!('7891317427542');
      await assentar(t);
      expect(find.text('Novo remédio'), findsOneWidget);
      await fechar(t, db);
    });

    testWidgets('T9c câmera negada', (t) async {
      final db = await ir(t, 'T9c');
      var pedidos = 0;
      abrirAjustesDaCamera = () async => pedidos++;
      final vazio = find.descendant(
        of: find.byType(EstadoVazio),
        matching: find.byIcon(Icons.no_photography_outlined),
      );
      expect(t.getSize(vazio), const Size(72, 72));
      expect(r(t, vazio).center.dx, 180);
      expect(t.widget<Icon>(vazio).color, _cor.primary);
      expect(r(t, find.byType(EstadoVazio)).top, 64 + 8);
      final frase = find.text('Sem acesso à câmera');
      expect(estilo(t, frase).fontSize, 19);
      expect(estilo(t, frase).fontWeight, FontWeight.w500);
      expect(r(t, frase).top, r(t, vazio).bottom + 12);
      final det = find.text(
        'Para ler o código, permita o uso da câmera nos ajustes do celular.',
      );
      expect(r(t, det).top, r(t, frase).bottom + 12);
      expect(estilo(t, det).fontSize, 16);
      expect(estilo(t, det).color, _cor.onSurfaceVariant);
      final permitir = find.widgetWithText(FilledButton, 'Permitir câmera');
      rodape(t, permitir, 64);
      expect(
        t.getSize(find.byIcon(Icons.photo_camera_outlined)),
        const Size(28, 28),
      );
      expect(
        r(t, find.widgetWithText(OutlinedButton, 'Digitar à mão')).top,
        r(t, permitir).bottom + 12,
      );
      digitar(t);
      await t.tap(permitir);
      await assentar(t);
      expect(pedidos, 1);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await assentar(t);
      expect(find.text('Sem acesso à câmera'), findsNothing);
      expect(
        find.text('Aponte a câmera para o código de barras da caixa'),
        findsOneWidget,
      );
      await fechar(t, db);
    });

    testWidgets('a caixa lida preenche o T5', (t) async {
      final db = await ir(t, 'T9');
      buscarCaixa = (_) async => (
        nome: 'Dipirona Monoidratada',
        tipo: Tipo.gotas,
        dosagem: '500',
        unidade: 'mg/ml',
      );
      _lerCodigo!('7894916143202');
      _lerCodigo!('7894916143202');
      await t.pump();
      _lerCodigo!('7894916143202');
      await assentar(t);
      expect(find.text('Novo remédio'), findsOneWidget, reason: 'sai uma vez');
      expect(find.text('Dipirona Monoidratada'), findsOneWidget);
      expect(find.text('Gotas'), findsWidgets);
      expect(find.text('500'), findsOneWidget);
      expect(find.text('mg/ml'), findsWidgets);
      expect(find.text('Gotas por ml'), findsOneWidget);
      await _ir(t, 'Ler código da caixa');
      await _ir(t, 'Digitar à mão');
      expect(find.text('Dipirona Monoidratada'), findsOneWidget);
      await fechar(t, db);
    });
  });

  group('T16 Backup', () {
    Rect cardBackup(WidgetTester t) => r(
      t,
      find.ancestor(
        of: find.text('Último backup'),
        matching: find.byType(Card),
      ),
    );

    void tela(WidgetTester t, String data) {
      final card = cardBackup(t);
      expect(card, Rect.fromLTWH(16, 80, 328, card.height));
      final ic = r(t, find.byIcon(Icons.backup_outlined).first);
      expect(ic, Rect.fromLTWH(32, card.center.dy - 14, 28, 28));
      final rot = find.text('Último backup');
      expect(r(t, rot).left, ic.right + 12);
      expect(r(t, rot).top, card.top + 16);
      expect(estilo(t, rot).fontSize, 16);
      expect(estilo(t, rot).color, _cor.onSurfaceVariant);
      final d = find.text(data);
      expect(r(t, d).left, ic.right + 12);
      expect(r(t, d).top, r(t, rot).bottom);
      expect(card.bottom, r(t, d).bottom + 16);
      expect(estilo(t, d).fontSize, 19);
      expect(estilo(t, d).fontWeight, FontWeight.w500);
      final fazer = find.widgetWithText(FilledButton, 'Fazer backup agora');
      final restaurar = find.widgetWithText(OutlinedButton, 'Restaurar backup');
      rodape(t, fazer, 64);
      rodape(t, restaurar, 56);
      expect(r(t, restaurar).bottom, 720 - 16);
      expect(r(t, fazer).bottom, r(t, restaurar).top - 12);
      expect(
        t.getSize(
          find.descendant(
            of: fazer,
            matching: find.byIcon(Icons.backup_outlined),
          ),
        ),
        const Size(28, 28),
      );
      expect(
        t.getSize(find.byIcon(Icons.settings_backup_restore)),
        const Size(28, 28),
      );
    }

    void aviso(WidgetTester t, String texto) {
      final caixa = find
          .descendant(
            of: find.byType(SnackBar),
            matching: find.byType(Material),
          )
          .first;
      final sb = r(t, caixa);
      expect(sb.left, 16);
      expect(sb.width, 328);
      expect(sb.bottom, 720 - 16 - 56 - 12 - 64 - 16 - 12);
      final txt = find.text(texto);
      expect(r(t, txt).left, 32);
      expect(r(t, txt).top, sb.top + 14);
      expect(estilo(t, txt).fontSize, 17);
      expect(estilo(t, txt).color, Colors.white);
      expect(t.widget<Material>(caixa).color, const Color(0xFF2D322E));
    }

    testWidgets('T10 card do backup', (t) async {
      final db = await ir(t, 'T10');
      final pos = t
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      pos.jumpTo(pos.maxScrollExtent);
      await t.pump();
      Finder cardDe(String s) =>
          find.ancestor(of: find.text(s), matching: find.byType(Card));
      final card = r(t, cardDe('Backup dos dados'));
      expect(card.top, r(t, cardDe('Modo viagem')).bottom + 24);
      expect(card.left, 16);
      expect(card.width, 328);
      expect(card.height, 16 + 28 + 16);
      final ic = r(
        t,
        find.descendant(
          of: cardDe('Backup dos dados'),
          matching: find.byIcon(Icons.backup_outlined),
        ),
      );
      expect(ic, Rect.fromLTWH(32, card.center.dy - 14, 28, 28));
      final n = find.text('Backup dos dados');
      expect(r(t, n).left, ic.right + 12);
      expect(r(t, n).center.dy, closeTo(card.center.dy, 0.5));
      expect(estilo(t, n).fontWeight, FontWeight.w500);
      final seta = find.descendant(
        of: cardDe('Backup dos dados'),
        matching: find.byIcon(Icons.chevron_right),
      );
      expect(r(t, seta).right, 344 - 16);
      await fechar(t, db);
    });

    testWidgets('T16 e T16c', (t) async {
      final db = await ir(t, 'T16c');
      tela(t, 'Nenhum ainda');
      final nomes = <String>[];
      salvarArquivo = (origem, nome) async {
        nomes.add(nome);
        return true;
      };
      await t.tap(find.text('Fazer backup agora'));
      for (var i = 0; i < 3; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await assentar(t);
      }
      expect(nomes, ['remeder-2026-12-17.db']);
      tela(t, '17/12/2026 às 12:05');
      expect(find.byType(SnackBar), findsNothing);
      await fechar(t, db);
    });

    testWidgets('T16b confirmação', (t) async {
      final db = await ir(t, 'T16b');
      tela(t, '17/12/2026 às 09:30');
      expect(find.text('Restaurar o backup de 17/12?'), findsOneWidget);
      expect(find.text('Os dados atuais serão trocados.'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Cancelar'), findsOneWidget);
      final ok = find.widgetWithText(FilledButton, 'Restaurar');
      expect(t.getSize(ok).height, 48);
      expect(
        t.widget<FilledButton>(ok).style?.backgroundColor?.resolve({}),
        _cor.primary,
      );
      await _ir(t, 'Cancelar');
      final nomes = await t.runAsync(
        () async =>
            (await db.select(db.remedios).get()).map((r) => r.nome).toList(),
      );
      expect(nomes, ['Losartana', 'Metformina'], reason: 'nada restaurado');
      expect(File('${_pasta.path}/restaurar.db').existsSync(), isFalse);
      await fechar(t, db);
    });

    testWidgets('T16d arquivo que não é backup', (t) async {
      final db = await ir(t, 'T16d');
      expect(find.byType(Dialog), findsNothing);
      aviso(t, 'Este arquivo não é um backup do Remeder.');
      await fechar(t, db);
    });

    testWidgets('T16e restaurado', (t) async {
      final db = await ir(t, 'T16e');
      aviso(t, 'Backup de 17/12 restaurado.');
      final nomes = await t.runAsync(
        () async =>
            (await db.select(db.remedios).get()).map((r) => r.nome).toList(),
      );
      expect(nomes, ['Dipirona']);
      await fechar(t, db);
    });
  });

  group('texto 2,0x sem cortar', () {
    for (final tela in _telas.keys) {
      testWidgets(tela, (t) async {
        final db = await ir(t, tela, escala: 2);
        expect(t.takeException(), isNull);
        final partidas = {..._palavrasPartidas(t)};
        final rolagem = find.byType(Scrollable).hitTestable();
        for (var i = 0; i < 20 && rolagem.evaluate().isNotEmpty; i++) {
          final pos = t.state<ScrollableState>(rolagem.first).position;
          final antes = pos.pixels;
          await t.drag(rolagem.first, const Offset(0, -300));
          await t.pump();
          partidas.addAll(_palavrasPartidas(t));
          if (pos.pixels == antes) break;
        }
        expect(t.takeException(), isNull, reason: 'fim da lista');
        expect(partidas, isEmpty, reason: 'palavra partida no meio');
        for (final e in find.byType(FloatingActionButton).evaluate()) {
          final fab = t.getRect(find.byWidget(e.widget));
          expect(fab.left, greaterThanOrEqualTo(16), reason: 'FAB cabe');
          expect(fab.right, 344);
        }
        await fechar(t, db);
      });
    }
  });

  group('guidelines de acessibilidade', () {
    for (final tela in _telas.keys) {
      testWidgets(tela, (t) async {
        final semantica = t.ensureSemantics();
        final db = await ir(t, tela);
        await expectLater(t, meetsGuideline(androidTapTargetGuideline));
        await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(t, meetsGuideline(textContrastGuideline));
        semantica.dispose();
        await fechar(t, db);
      });
    }
  });

  group('goldens (aprovar ao lado do quadro)', () {
    for (final tela in _telas.keys) {
      testWidgets(tela, (t) async {
        final db = await ir(t, tela);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/$tela.png'),
        );
        await fechar(t, db);
      });
    }
  });
}

void _conteudoCentrado(WidgetTester t, Finder botao) {
  final b = t.getRect(botao);
  final partes = [
    ...find.descendant(of: botao, matching: find.byType(Icon)).evaluate(),
    ...find.descendant(of: botao, matching: find.byType(RichText)).evaluate(),
  ].map((e) => t.getRect(find.byElementPredicate((x) => x == e)));
  final c = partes.reduce((a, b) => a.expandToInclude(b)).center.dx;
  expect(c, closeTo(b.center.dx, 0.5), reason: 'ícone e rótulo no centro');
}

void rodapeVazio(WidgetTester t, String texto) {
  _conteudoCentrado(t, find.widgetWithText(FilledButton, texto));
  final b = t.getRect(find.widgetWithText(FilledButton, texto));
  expect(b.left, 16);
  expect(b.width, 328);
  expect(b.height, 64);
}
