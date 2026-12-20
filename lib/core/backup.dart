import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import 'banco.dart';
import 'doses.dart' show relogio;

const _canal = MethodChannel('remeder/backup');

Future<bool> Function(String origem, String nome) salvarArquivo =
    (origem, nome) async =>
        await _canal.invokeMethod<bool>('salvar', {
          'origem': origem,
          'nome': nome,
        }) ??
        false;

Future<String?> Function(String destino) escolherArquivo = (destino) =>
    _canal.invokeMethod<String>('abrir', {'destino': destino});

Future<String> Function() pastaDoBackup = () async =>
    (await getTemporaryDirectory()).path;

Future<DateTime?> dataDoBackup(String caminho) async {
  final copia = Banco(NativeDatabase(File(caminho)));
  try {
    return (await copia.select(copia.preferencias).getSingleOrNull())
        ?.ultimoBackup;
  } on Object {
    return null;
  } finally {
    await copia.close();
  }
}

extension BackupQueries on Banco {
  Stream<DateTime?> watchUltimoBackup() =>
      select(preferencias).watchSingleOrNull().map((p) => p?.ultimoBackup);

  Future<void> _marcarBackup(DateTime? quando) => into(preferencias)
      .insertOnConflictUpdate(
        PreferenciasCompanion.insert(
          id: const Value(1),
          ultimoBackup: Value(quando),
        ),
      );

  Future<bool> fazerBackup(String pasta) async {
    final agora = relogio();
    final arquivo = File('$pasta/remeder-backup.db');
    if (arquivo.existsSync()) arquivo.deleteSync();
    try {
      await customStatement('VACUUM INTO ?', [arquivo.path]);
      final copia = Banco(NativeDatabase(arquivo));
      try {
        await copia._marcarBackup(agora);
      } finally {
        await copia.close();
      }
      final salvo = await salvarArquivo(
        arquivo.path,
        'remeder-${DateFormat('yyyy-MM-dd').format(agora)}.db',
      );
      if (salvo) await _marcarBackup(agora);
      return salvo;
    } on PlatformException {
      return false;
    } finally {
      if (arquivo.existsSync()) arquivo.deleteSync();
    }
  }

  /// [caminho] precisa ter passado por [dataDoBackup], que o deixa na versão atual.
  Future<void> restaurar(String caminho) async {
    await customStatement('ATTACH DATABASE ? AS bk', [caminho]);
    try {
      await transaction(() async {
        await customStatement('PRAGMA defer_foreign_keys = ON');
        for (final t in allTables.toList().reversed) {
          await customStatement('DELETE FROM main.${t.actualTableName}');
        }
        for (final t in allTables) {
          final colunas = t.$columns.map((c) => '"${c.name}"').join(', ');
          await customStatement(
            'INSERT INTO main.${t.actualTableName} ($colunas) '
            'SELECT $colunas FROM bk.${t.actualTableName}',
          );
        }
      });
    } finally {
      await customStatement('DETACH DATABASE bk');
    }
    markTablesUpdated(allTables);
  }
}
