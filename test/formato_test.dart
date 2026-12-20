import 'package:flutter_test/flutter_test.dart';
import 'package:remeder/core/formato.dart';
import 'package:remeder/core/tipo.dart';

void main() {
  test('centavosDe aceita vírgula ou ponto como decimal', () {
    expect(centavosDe('24,90'), 2490);
    expect(centavosDe('24.90'), 2490);
    expect(centavosDe('24.9'), 2490);
    expect(centavosDe('R\$ 1.234,56'), 123456);
    expect(centavosDe('1.234'), 123400);
    expect(centavosDe('1.234.56'), 123456);
    expect(centavosDe(''), null);
  });

  test('quantidade no singular ou plural do tipo, com fração', () {
    expect(quantidadeTexto(1, Tipo.comprimido), '1 comprimido');
    expect(quantidadeTexto(0.5, Tipo.comprimido), '½ comprimido');
    expect(quantidadeTexto(12.5, Tipo.comprimido), '12 ½ comprimidos');
    expect(quantidadeTexto(1.75, Tipo.comprimido), '1 ¾ comprimidos');
    expect(quantidadeTexto(0, Tipo.capsula), '0 cápsulas');
    expect(quantidadeTexto(30, Tipo.sache), '30 sachês');
    expect(quantidadeTexto(2.5, Tipo.liquido), '2,5 ml');
    expect(quantidadeTexto(0.5, Tipo.liquido), '0,5 ml');
    expect(quantidadeTexto(7.3, Tipo.liquido), '7,3 ml');
    expect(quantidadeTexto(1, Tipo.gotas), '1 gota');
    expect(quantidadeTexto(400, Tipo.gotas), '400 gotas');
    expect(numeroTexto(1500), '1.500');
  });

  test('acaba hoje, em 1 dia ou em N dias', () {
    expect(acabaEm(0), 'acaba hoje');
    expect(acabaEm(1), 'acaba em 1 dia');
    expect(acabaEm(5), 'acaba em 5 dias');
    expect(diaMesCurto(DateTime(2026, 12, 22)), '22 dez');
  });

  test('quando: hoje, ontem ou data', () {
    final agora = DateTime(2026, 12, 17, 12, 5);
    expect(quandoTexto(DateTime(2026, 12, 17, 8), agora), 'Hoje, 08:00');
    expect(quandoTexto(DateTime(2026, 12, 16, 20), agora), 'Ontem, 20:00');
    expect(
      quandoTexto(DateTime(2026, 12, 1, 8, 30), agora),
      '01/12/2026, 08:30',
    );
  });
}
