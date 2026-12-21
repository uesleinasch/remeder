import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:path_provider/path_provider.dart';

import 'banco.dart';
import 'estoque.dart';
import 'formato.dart';

const diasDoMedidorCheio = 30;

extension TelaInicialQueries on Banco {
  Future<List<Map<String, Object?>>> itensDaTelaInicial() async {
    final lista = [
      for (final r in await select(remedios).get()) (r, await previsao(r.id)),
    ];
    int ordem(Previsao p) => p.estoque <= 0
        ? -1
        : p.consumoPorDia <= 0
        ? 1 << 30
        : p.diasRestantes!;
    lista.sort((a, b) {
      final c = ordem(a.$2).compareTo(ordem(b.$2));
      return c != 0 ? c : a.$1.nome.compareTo(b.$1.nome);
    });
    return [for (final (r, p) in lista) _item(r, p)];
  }
}

Map<String, Object?> _item(Remedio r, Previsao p) {
  final tipo = r.tipoRemedio;
  final numero = doseTexto(p.estoque < 0 ? 0.0 : p.estoque, tipo);
  final acabou = p.estoque <= 0;
  final semUso = p.consumoPorDia <= 0;
  final dias = p.diasRestantes ?? 0;
  return {
    'id': r.id,
    'nome': r.nome,
    'numero': numero,
    'unidade': tipo.abreviado,
    'situacao': acabou
        ? 'Acabou'
        : semUso
        ? (r.seNecessario ? 'Só quando precisa' : 'Sem horário')
        : switch (dias) {
            0 => 'Acaba hoje',
            1 => '1 dia restante',
            _ => '$dias dias restantes',
          },
    'curto': acabou
        ? 'Acabou'
        : semUso
        ? '$numero ${tipo.abreviado}'
        : switch (dias) {
            0 => 'Hoje',
            1 => '1 dia',
            _ => '$dias dias',
          },
    'nivel': acabou
        ? 0
        : semUso
        ? null
        : (100 * min(dias, diasDoMedidorCheio) / diasDoMedidorCheio).round(),
    'alerta': acabou || (!semUso && p.acabando),
  };
}

// Lido pelos widgets em TelaInicial.kt; RemederApplication.kt vê o rename e repinta.
Future<void> gravarTelaInicial(Banco banco) async {
  final dir = await getApplicationSupportDirectory();
  final tmp = File('${dir.path}/tela_inicial.json.tmp');
  await tmp.writeAsString(jsonEncode(await banco.itensDaTelaInicial()));
  await tmp.rename('${dir.path}/tela_inicial.json');
}
