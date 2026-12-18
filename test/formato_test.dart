import 'package:flutter_test/flutter_test.dart';
import 'package:remeder/core/formato.dart';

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

  test('quantidade com a forma no plural', () {
    expect(quantidadeTexto(1, 'Comprimido'), '1 comprimido');
    expect(quantidadeTexto(12, 'Comprimido'), '12 comprimidos');
    expect(quantidadeTexto(2, 'Cápsula'), '2 cápsulas');
    expect(quantidadeTexto(2, 'Xarope'), '2 xaropes');
    expect(quantidadeTexto(2, 'gotas'), '2 gotas');
    expect(quantidadeTexto(0, null), '0 unidades');
    expect(quantidadeTexto(1, ''), '1 unidade');
    expect(quantidadeTexto(30, 'Sachê'), '30 sachês');
    expect(
      quantidadeTexto(30, 'comprimido revestido'),
      '30 comprimidos revestidos',
    );
    expect(quantidadeTexto(2, 'injeção'), '2 injeções');
    expect(
      quantidadeTexto(2, 'Comprimido de liberação prolongada'),
      '2 comprimidos de liberação prolongada',
    );
    expect(quantidadeTexto(2, 'Solução oral'), '2 soluções orais');
    expect(quantidadeTexto(1, 'Gotas orais'), '1 gota oral');
    expect(quantidadeTexto(1, 'gotas'), '1 gota');
    expect(quantidadeTexto(5, 'ml'), '5 ml');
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
