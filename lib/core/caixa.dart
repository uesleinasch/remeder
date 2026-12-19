import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'tipo.dart';

typedef Caixa = ({String nome, Tipo? tipo, String? dosagem, String? unidade});

String? _tabela;

Future<Caixa?> Function(String codigo) buscarCaixa = (codigo) async {
  _tabela ??= '\n${await rootBundle.loadString('assets/cmed.txt')}';
  final linha = linhaDoCodigo(_tabela!, codigo);
  return linha == null ? null : lerCaixa(linha);
};

String? linhaDoCodigo(String tabela, String codigo) {
  if (!RegExp(r'^\d{8,13}$').hasMatch(codigo)) return null;
  final i = tabela.indexOf('\n${codigo.padLeft(13, '0')};');
  if (i < 0) return null;
  final fim = tabela.indexOf('\n', i + 1);
  return tabela.substring(i + 1, fim < 0 ? null : fim);
}

final _dose = RegExp(
  r'^([\d,]+) ?(MG|MCG|G|UI)(?:/ ?(ML|5 ?ML|GOTA|GT))?(?= [^+])',
);
final _formas = {
  RegExp(r'\b(COM|DRG)\b'): Tipo.comprimido,
  RegExp(r'\bCAP\b'): Tipo.capsula,
  RegExp(r'\b(GOT|GTS)\b'): Tipo.gotas,
  RegExp(r'\bENV\b'): Tipo.sache,
  RegExp(r'\b(SOL|SUS|EMU) OR\b|\b(XPE|ELX)\b'): Tipo.liquido,
};
const _miudas = {'de', 'da', 'do', 'das', 'dos', 'e', 'com'};

Caixa lerCaixa(String linha) {
  final partes = linha.split(';');
  final apresentacao = partes.last;
  final nome = partes[1]
      .toLowerCase()
      .split(' ')
      .map(
        (p) => p.isEmpty || _miudas.contains(p)
            ? p
            : p[0].toUpperCase() + p.substring(1),
      )
      .join(' ');
  final d = _dose.firstMatch(apresentacao);
  final por = switch (d?[3]?.replaceAll(' ', '')) {
    null => '',
    'ML' => '/ml',
    '5ML' => '/5ml',
    _ => '/gota',
  };
  return (
    nome: nome,
    tipo: [
      for (final MapEntry(key: forma, value: tipo) in _formas.entries)
        if (forma.hasMatch(apresentacao)) tipo,
    ].firstOrNull,
    dosagem: d?[1],
    unidade: d == null
        ? null
        : (d[2] == 'UI' ? 'UI' : d[2]!.toLowerCase()) + por,
  );
}

Widget Function({
  required ValueChanged<String> aoLer,
  required VoidCallback aoNegar,
})
cameraDeCodigo = _camera;

Widget _camera({
  required ValueChanged<String> aoLer,
  required VoidCallback aoNegar,
}) => MobileScanner(
  onDetect: (c) {
    final codigo = c.barcodes.firstOrNull?.rawValue;
    if (codigo != null) aoLer(codigo);
  },
  errorBuilder: (context, erro) {
    if (erro.errorCode == MobileScannerErrorCode.permissionDenied) {
      WidgetsBinding.instance.addPostFrameCallback((_) => aoNegar());
    }
    return const SizedBox.shrink();
  },
);
