import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remeder/core/backup.dart';
import 'package:remeder/core/banco.dart';
import 'package:remeder/core/doses.dart';

void main() {
  late Directory pasta;
  late Banco db;
  final salvar = salvarArquivo;
  final quando = DateTime(2026, 12, 17, 9, 30);
  setUp(() {
    pasta = Directory.systemTemp.createTempSync('backup');
    db = Banco(NativeDatabase.memory());
    relogio = () => quando;
  });
  tearDown(() async {
    await db.close();
    pasta.deleteSync(recursive: true);
    salvarArquivo = salvar;
    relogio = DateTime.now;
  });

  Future<void> semear(Banco b, String nome) async {
    final r = await b
        .into(b.remedios)
        .insert(RemediosCompanion.insert(nome: nome));
    final h = await b
        .into(b.horarios)
        .insert(HorariosCompanion.insert(remedioId: r, minutoDoDia: 480));
    await b.registrarDose(h, DateTime(2026, 12, 16, 8));
    final v = await b
        .into(b.viagens)
        .insert(
          ViagensCompanion.insert(
            ida: DateTime(2027, 1, 2),
            volta: DateTime(2027, 1, 9),
            destino: const Value('Recife'),
          ),
        );
    await b
        .into(b.malas)
        .insert(MalasCompanion.insert(viagemId: v, remedioId: r));
  }

  test('faz backup, lê a data e restaura por cima de outros dados', () async {
    await semear(db, 'Losartana');
    final salvos = <String>[];
    salvarArquivo = (origem, nome) async {
      salvos.add(nome);
      File(origem).copySync('${pasta.path}/$nome');
      return true;
    };
    expect(await db.fazerBackup(pasta.path), isTrue);
    expect(salvos, ['remeder-2026-12-17.db']);
    expect(await db.watchUltimoBackup().first, quando);
    expect(File('${pasta.path}/remeder-backup.db').existsSync(), isFalse);

    final outro = Banco(NativeDatabase.memory());
    addTearDown(outro.close);
    await semear(outro, 'Metformina');
    await semear(outro, 'Dipirona');
    final copia = '${pasta.path}/remeder-2026-12-17.db';
    expect(await dataDoBackup(copia), quando);
    await outro.restaurar(copia);
    final remedios = await outro.select(outro.remedios).get();
    expect(remedios.map((r) => r.nome), ['Losartana']);
    expect(await outro.select(outro.doses).get(), hasLength(1));
    expect(await outro.select(outro.malas).get(), hasLength(1));
    expect(await outro.watchUltimoBackup().first, quando);
  });

  test('backup cancelado ou com erro não marca data', () async {
    salvarArquivo = (_, _) async => false;
    expect(await db.fazerBackup(pasta.path), isFalse);
    expect(await db.watchUltimoBackup().first, isNull);
    salvarArquivo = (_, _) async => throw PlatformException(code: 'arquivo');
    expect(await db.fazerBackup(pasta.path), isFalse);
    expect(await db.watchUltimoBackup().first, isNull);
    expect(pasta.listSync(), isEmpty);
  });

  test('arquivo que não é backup do Remeder não tem data', () async {
    final texto = File('${pasta.path}/nota.txt')..writeAsStringSync('oi');
    expect(await dataDoBackup(texto.path), isNull);
    final semData = '${pasta.path}/banco.db';
    final outro = Banco(NativeDatabase(File(semData)));
    await semear(outro, 'Losartana');
    await outro.close();
    expect(await dataDoBackup(semData), isNull, reason: 'banco, não backup');
  });
}
