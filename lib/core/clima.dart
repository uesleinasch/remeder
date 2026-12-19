import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'banco.dart';
import 'viagem.dart';

const diasDePrevisao = 16;
const _chuvaMinimaMm = 1.0;

class Clima {
  const Clima({
    required this.minima,
    required this.maxima,
    required this.diasDeChuva,
    this.anoTipico,
  });
  final double minima;
  final double maxima;
  final int diasDeChuva;
  final int? anoTipico;

  bool get tipico => anoTipico != null;
}

Clima resumirClima(Map<String, Object?> resposta, {int? anoTipico}) {
  final diario = resposta['daily']! as Map<String, Object?>;
  List<double> serie(String nome) => [
    for (final v in diario[nome]! as List)
      if (v != null) (v as num).toDouble(),
  ];
  return Clima(
    minima: serie('temperature_2m_min').reduce(math.min),
    maxima: serie('temperature_2m_max').reduce(math.max),
    diasDeChuva: serie('precipitation_sum')
        .where((mm) => mm >= _chuvaMinimaMm)
        .length,
    anoTipico: anoTipico,
  );
}

String _dia(DateTime d) =>
    '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

typedef JanelaDoClima = ({DateTime inicio, DateTime fim, int? anoTipico});

JanelaDoClima? janelaDoClima(Viagem v, DateTime hoje) {
  if (passou(v, hoje)) return null;
  final inicio = diasEntre(hoje, v.ida) < 0 ? hoje : v.ida;
  if (diasEntre(hoje, inicio) < diasDePrevisao) {
    final ultimo = DateTime(
      hoje.year,
      hoje.month,
      hoje.day + diasDePrevisao - 1,
    );
    return (
      inicio: inicio,
      fim: diasEntre(v.volta, ultimo) < 0 ? ultimo : v.volta,
      anoTipico: null,
    );
  }
  DateTime anoAntes(DateTime d) => DateTime(d.year - 1, d.month, d.day);
  return (
    inicio: anoAntes(v.ida),
    fim: anoAntes(v.volta),
    anoTipico: v.ida.year - 1,
  );
}

// null: viagem passada ou destino não achado (o card some); erro de rede sobe (T20c).
Future<Clima?> Function(Viagem v, DateTime hoje) buscarClima = _buscar;

Future<Clima?> _buscar(Viagem v, DateTime hoje) async {
  final destino = v.destino;
  if (destino == null || passou(v, hoje)) return null;
  final lugar = await _json(
    Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': destino,
      'count': '1',
      'language': 'pt',
    }),
  );
  final achados = lugar['results'] as List?;
  if (achados == null || achados.isEmpty) return null;
  final ponto = achados.first as Map<String, Object?>;
  final local = {
    'latitude': '${ponto['latitude']}',
    'longitude': '${ponto['longitude']}',
    'daily': 'temperature_2m_max,temperature_2m_min,precipitation_sum',
    'timezone': 'auto',
  };
  final janela = janelaDoClima(v, hoje)!;
  final (host, caminho) = janela.anoTipico == null
      ? ('api.open-meteo.com', '/v1/forecast')
      : ('archive-api.open-meteo.com', '/v1/archive');
  return resumirClima(
    await _json(
      Uri.https(host, caminho, {
        ...local,
        'start_date': _dia(janela.inicio),
        'end_date': _dia(janela.fim),
      }),
    ),
    anoTipico: janela.anoTipico,
  );
}

Future<Map<String, Object?>> _json(Uri uri) async {
  final cliente = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final resposta = await (await cliente.getUrl(uri))
        .close()
        .timeout(const Duration(seconds: 15));
    if (resposta.statusCode != 200) {
      throw HttpException('Open-Meteo ${resposta.statusCode}', uri: uri);
    }
    return jsonDecode(await resposta.transform(utf8.decoder).join())
        as Map<String, Object?>;
  } finally {
    cliente.close();
  }
}
