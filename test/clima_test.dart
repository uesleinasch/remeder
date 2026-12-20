import 'package:flutter_test/flutter_test.dart';
import 'package:remeder/core/banco.dart';
import 'package:remeder/core/clima.dart';

void main() {
  final hoje = DateTime(2026, 12, 17, 12, 5);
  Viagem viagem(DateTime ida, DateTime volta) =>
      Viagem(id: 1, destino: 'Florianópolis', ida: ida, volta: volta);

  test('resumo: mínima, máxima e dias com chuva de 1 mm ou mais', () {
    final c = resumirClima({
      'daily': {
        'temperature_2m_min': [21.4, 19.2, null, 20.0],
        'temperature_2m_max': [27.9, 28.3, null, 26.1],
        'precipitation_sum': [0.0, 4.2, null, 1.0],
      },
    }, anoTipico: 2025);
    expect((c.minima, c.maxima, c.diasDeChuva), (19.2, 28.3, 2));
    expect(c.tipico, isTrue);
  });

  test(
    'janela: previsão até 16 dias; depois, o ano passado; passada, nada',
    () {
      final perto = janelaDoClima(
        viagem(DateTime(2026, 12, 20), DateTime(2026, 12, 27)),
        hoje,
      )!;
      expect(perto, (
        inicio: DateTime(2026, 12, 20),
        fim: DateTime(2026, 12, 27),
        anoTipico: null,
      ));

      final cortada = janelaDoClima(
        viagem(DateTime(2026, 12, 28), DateTime(2027, 1, 10)),
        hoje,
      )!;
      expect(cortada.fim, DateTime(2027, 1, 1), reason: 'hoje + 15');
      expect(cortada.anoTipico, isNull);

      final andando = janelaDoClima(
        viagem(DateTime(2026, 12, 15), DateTime(2026, 12, 19)),
        hoje,
      )!;
      expect(andando.inicio, hoje, reason: 'em viagem: de hoje em diante');

      final longe = janelaDoClima(
        viagem(DateTime(2027, 3, 10), DateTime(2027, 3, 17)),
        hoje,
      )!;
      expect(longe, (
        inicio: DateTime(2026, 3, 10),
        fim: DateTime(2026, 3, 17),
        anoTipico: 2026,
      ));

      expect(
        janelaDoClima(
          viagem(DateTime(2026, 10, 5), DateTime(2026, 10, 8)),
          hoje,
        ),
        isNull,
      );
    },
  );

  test('busca no Open-Meteo: texto todo, depois a cidade e o resto', () {
    expect(buscasDoDestino('são paulo-sp'), ['são paulo-sp', 'são paulo']);
    expect(
      buscasDoDestino(
        'Rua Augusta, 500 - Consolação, São Paulo - SP, 01305-000',
      ),
      [
        'Rua Augusta, 500 - Consolação, São Paulo - SP, 01305-000',
        'São Paulo',
        'Consolação',
        'Rua Augusta',
      ],
    );
    expect(buscasDoDestino('Florianópolis'), ['Florianópolis']);
  });
}
