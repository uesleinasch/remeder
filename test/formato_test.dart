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
}
