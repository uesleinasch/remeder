import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:remeder/core/caixa.dart';
import 'package:remeder/core/tipo.dart';

void main() {
  test('lê nome, tipo e dosagem da apresentação', () {
    final casos = {
      '7891317427542;LOSARTANA POTÁSSICA;50 MG COM REV CT BL AL PLAS OPC X 30':
          ('Losartana Potássica', Tipo.comprimido, '50', 'mg'),
      '7894916143202;DIPIRONA MONOIDRATADA;500 MG/ML SOL OR CT FR GOT PLAS OPC X 20 ML':
          ('Dipirona Monoidratada', Tipo.gotas, '500', 'mg/ml'),
      '7890000000001;AMOXICILINA;250 MG/5 ML PO SUS OR CT FR VD AMB X 150 ML': (
        'Amoxicilina',
        Tipo.liquido,
        '250',
        'mg/5ml',
      ),
      '7890000000002;OMEPRAZOL;20 MG CAP DURA LIB RETARD CT FR PLAS X 28': (
        'Omeprazol',
        Tipo.capsula,
        '20',
        'mg',
      ),
      '7890000000003;SAIS PARA REIDRATAÇÃO ORAL;27,9 G PO SOL OR CT 50 ENV X 27,9 G':
          ('Sais Para Reidratação Oral', Tipo.sache, '27,9', 'g'),
      '7890000000004;COLECALCIFEROL;7000 UI COM CT BL AL PLAS X 4': (
        'Colecalciferol',
        Tipo.comprimido,
        '7000',
        'UI',
      ),
      '7890000000005;LEVOTIROXINA SÓDICA;0,025 MG COM CT BL AL AL X 30': (
        'Levotiroxina Sódica',
        Tipo.comprimido,
        '0,025',
        'mg',
      ),
      '7891317445287;LOSARTANA POTÁSSICA + HIDROCLOROTIAZIDA;(50 + 12,5) MG COM REV CT BL AL PLAS OPC X 30':
          (
            'Losartana Potássica + Hidroclorotiazida',
            Tipo.comprimido,
            null,
            null,
          ),
      '7890000000006;ALGO DE BEBER;0,45 MG + 20 MG COM REV LIB PROL CT ENV AL X 30':
          ('Algo de Beber', Tipo.comprimido, null, null),
      '7891106000956;BAYCUTEN N;10 MG/G + 0,443 MG/G CREM DERM CT BG AL X 40 G':
          ('Baycuten N', null, null, null),
      '7890000000007;KALYDECO;50 MG GRAN OR CT ENV AL AL X 56': (
        'Kalydeco',
        Tipo.sache,
        '50',
        'mg',
      ),
    };
    for (final MapEntry(key: linha, value: (nome, tipo, dose, unidade))
        in casos.entries) {
      final c = lerCaixa(linha);
      expect(
        (c.nome, c.tipo, c.dosagem, c.unidade),
        (nome, tipo, dose, unidade),
        reason: linha,
      );
    }
  });

  test('acha a linha pelo código lido', () {
    const tabela =
        '\n0000078905108;POMADA;20% POM\n'
        '7891317427542;LOSARTANA POTÁSSICA;50 MG COM\n'
        '7894916143202;DIPIRONA;500 MG/ML SOL OR GOT';
    expect(
      linhaDoCodigo(tabela, '7891317427542'),
      '7891317427542;LOSARTANA POTÁSSICA;50 MG COM',
    );
    expect(linhaDoCodigo(tabela, '78905108'), '0000078905108;POMADA;20% POM');
    expect(
      linhaDoCodigo(tabela, '7894916143202'),
      '7894916143202;DIPIRONA;500 MG/ML SOL OR GOT',
    );
    expect(linhaDoCodigo(tabela, '7891317427543'), isNull);
    expect(
      linhaDoCodigo(tabela, '1317427542'),
      isNull,
      reason: 'meio de código',
    );
    expect(linhaDoCodigo(tabela, 'LOSARTANA'), isNull);
    expect(linhaDoCodigo(tabela, ''), isNull);
  });

  test('a tabela do app tem a Losartana da caixa', () {
    final tabela = '\n${File('assets/cmed.txt').readAsStringSync()}';
    final c = lerCaixa(linhaDoCodigo(tabela, '7891317427542')!);
    expect(
      (c.nome, c.tipo, c.dosagem, c.unidade),
      ('Losartana Potássica', Tipo.comprimido, '50', 'mg'),
    );
  });
}
