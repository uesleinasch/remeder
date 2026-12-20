// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'banco.dart';

// ignore_for_file: type=lint
class $RemediosTable extends Remedios with TableInfo<$RemediosTable, Remedio> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemediosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dosagemMeta = const VerificationMeta(
    'dosagem',
  );
  @override
  late final GeneratedColumn<String> dosagem = GeneratedColumn<String>(
    'dosagem',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('comprimido'),
  );
  static const VerificationMeta _podePartirMeta = const VerificationMeta(
    'podePartir',
  );
  @override
  late final GeneratedColumn<bool> podePartir = GeneratedColumn<bool>(
    'pode_partir',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pode_partir" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _gotasPorMlMeta = const VerificationMeta(
    'gotasPorMl',
  );
  @override
  late final GeneratedColumn<int> gotasPorMl = GeneratedColumn<int>(
    'gotas_por_ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(20),
  );
  static const VerificationMeta _seNecessarioMeta = const VerificationMeta(
    'seNecessario',
  );
  @override
  late final GeneratedColumn<bool> seNecessario = GeneratedColumn<bool>(
    'se_necessario',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("se_necessario" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _doseSeNecessarioMeta = const VerificationMeta(
    'doseSeNecessario',
  );
  @override
  late final GeneratedColumn<double> doseSeNecessario = GeneratedColumn<double>(
    'dose_se_necessario',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _intervaloMinHorasMeta = const VerificationMeta(
    'intervaloMinHoras',
  );
  @override
  late final GeneratedColumn<int> intervaloMinHoras = GeneratedColumn<int>(
    'intervalo_min_horas',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxPorDiaMeta = const VerificationMeta(
    'maxPorDia',
  );
  @override
  late final GeneratedColumn<int> maxPorDia = GeneratedColumn<int>(
    'max_por_dia',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _codigoBarrasMeta = const VerificationMeta(
    'codigoBarras',
  );
  @override
  late final GeneratedColumn<String> codigoBarras = GeneratedColumn<String>(
    'codigo_barras',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fotoPathMeta = const VerificationMeta(
    'fotoPath',
  );
  @override
  late final GeneratedColumn<String> fotoPath = GeneratedColumn<String>(
    'foto_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nome,
    dosagem,
    tipo,
    podePartir,
    gotasPorMl,
    seNecessario,
    doseSeNecessario,
    intervaloMinHoras,
    maxPorDia,
    codigoBarras,
    fotoPath,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'remedios';
  @override
  VerificationContext validateIntegrity(
    Insertable<Remedio> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('dosagem')) {
      context.handle(
        _dosagemMeta,
        dosagem.isAcceptableOrUnknown(data['dosagem']!, _dosagemMeta),
      );
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    }
    if (data.containsKey('pode_partir')) {
      context.handle(
        _podePartirMeta,
        podePartir.isAcceptableOrUnknown(data['pode_partir']!, _podePartirMeta),
      );
    }
    if (data.containsKey('gotas_por_ml')) {
      context.handle(
        _gotasPorMlMeta,
        gotasPorMl.isAcceptableOrUnknown(
          data['gotas_por_ml']!,
          _gotasPorMlMeta,
        ),
      );
    }
    if (data.containsKey('se_necessario')) {
      context.handle(
        _seNecessarioMeta,
        seNecessario.isAcceptableOrUnknown(
          data['se_necessario']!,
          _seNecessarioMeta,
        ),
      );
    }
    if (data.containsKey('dose_se_necessario')) {
      context.handle(
        _doseSeNecessarioMeta,
        doseSeNecessario.isAcceptableOrUnknown(
          data['dose_se_necessario']!,
          _doseSeNecessarioMeta,
        ),
      );
    }
    if (data.containsKey('intervalo_min_horas')) {
      context.handle(
        _intervaloMinHorasMeta,
        intervaloMinHoras.isAcceptableOrUnknown(
          data['intervalo_min_horas']!,
          _intervaloMinHorasMeta,
        ),
      );
    }
    if (data.containsKey('max_por_dia')) {
      context.handle(
        _maxPorDiaMeta,
        maxPorDia.isAcceptableOrUnknown(data['max_por_dia']!, _maxPorDiaMeta),
      );
    }
    if (data.containsKey('codigo_barras')) {
      context.handle(
        _codigoBarrasMeta,
        codigoBarras.isAcceptableOrUnknown(
          data['codigo_barras']!,
          _codigoBarrasMeta,
        ),
      );
    }
    if (data.containsKey('foto_path')) {
      context.handle(
        _fotoPathMeta,
        fotoPath.isAcceptableOrUnknown(data['foto_path']!, _fotoPathMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Remedio map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Remedio(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      dosagem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dosagem'],
      ),
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      podePartir: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pode_partir'],
      )!,
      gotasPorMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gotas_por_ml'],
      )!,
      seNecessario: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}se_necessario'],
      )!,
      doseSeNecessario: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}dose_se_necessario'],
      )!,
      intervaloMinHoras: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intervalo_min_horas'],
      ),
      maxPorDia: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_por_dia'],
      ),
      codigoBarras: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}codigo_barras'],
      ),
      fotoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}foto_path'],
      ),
    );
  }

  @override
  $RemediosTable createAlias(String alias) {
    return $RemediosTable(attachedDatabase, alias);
  }
}

class Remedio extends DataClass implements Insertable<Remedio> {
  final int id;
  final String nome;
  final String? dosagem;
  final String tipo;
  final bool podePartir;
  final int gotasPorMl;
  final bool seNecessario;
  final double doseSeNecessario;
  final int? intervaloMinHoras;
  final int? maxPorDia;
  final String? codigoBarras;
  final String? fotoPath;
  const Remedio({
    required this.id,
    required this.nome,
    this.dosagem,
    required this.tipo,
    required this.podePartir,
    required this.gotasPorMl,
    required this.seNecessario,
    required this.doseSeNecessario,
    this.intervaloMinHoras,
    this.maxPorDia,
    this.codigoBarras,
    this.fotoPath,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    if (!nullToAbsent || dosagem != null) {
      map['dosagem'] = Variable<String>(dosagem);
    }
    map['tipo'] = Variable<String>(tipo);
    map['pode_partir'] = Variable<bool>(podePartir);
    map['gotas_por_ml'] = Variable<int>(gotasPorMl);
    map['se_necessario'] = Variable<bool>(seNecessario);
    map['dose_se_necessario'] = Variable<double>(doseSeNecessario);
    if (!nullToAbsent || intervaloMinHoras != null) {
      map['intervalo_min_horas'] = Variable<int>(intervaloMinHoras);
    }
    if (!nullToAbsent || maxPorDia != null) {
      map['max_por_dia'] = Variable<int>(maxPorDia);
    }
    if (!nullToAbsent || codigoBarras != null) {
      map['codigo_barras'] = Variable<String>(codigoBarras);
    }
    if (!nullToAbsent || fotoPath != null) {
      map['foto_path'] = Variable<String>(fotoPath);
    }
    return map;
  }

  RemediosCompanion toCompanion(bool nullToAbsent) {
    return RemediosCompanion(
      id: Value(id),
      nome: Value(nome),
      dosagem: dosagem == null && nullToAbsent
          ? const Value.absent()
          : Value(dosagem),
      tipo: Value(tipo),
      podePartir: Value(podePartir),
      gotasPorMl: Value(gotasPorMl),
      seNecessario: Value(seNecessario),
      doseSeNecessario: Value(doseSeNecessario),
      intervaloMinHoras: intervaloMinHoras == null && nullToAbsent
          ? const Value.absent()
          : Value(intervaloMinHoras),
      maxPorDia: maxPorDia == null && nullToAbsent
          ? const Value.absent()
          : Value(maxPorDia),
      codigoBarras: codigoBarras == null && nullToAbsent
          ? const Value.absent()
          : Value(codigoBarras),
      fotoPath: fotoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(fotoPath),
    );
  }

  factory Remedio.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Remedio(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      dosagem: serializer.fromJson<String?>(json['dosagem']),
      tipo: serializer.fromJson<String>(json['tipo']),
      podePartir: serializer.fromJson<bool>(json['podePartir']),
      gotasPorMl: serializer.fromJson<int>(json['gotasPorMl']),
      seNecessario: serializer.fromJson<bool>(json['seNecessario']),
      doseSeNecessario: serializer.fromJson<double>(json['doseSeNecessario']),
      intervaloMinHoras: serializer.fromJson<int?>(json['intervaloMinHoras']),
      maxPorDia: serializer.fromJson<int?>(json['maxPorDia']),
      codigoBarras: serializer.fromJson<String?>(json['codigoBarras']),
      fotoPath: serializer.fromJson<String?>(json['fotoPath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'dosagem': serializer.toJson<String?>(dosagem),
      'tipo': serializer.toJson<String>(tipo),
      'podePartir': serializer.toJson<bool>(podePartir),
      'gotasPorMl': serializer.toJson<int>(gotasPorMl),
      'seNecessario': serializer.toJson<bool>(seNecessario),
      'doseSeNecessario': serializer.toJson<double>(doseSeNecessario),
      'intervaloMinHoras': serializer.toJson<int?>(intervaloMinHoras),
      'maxPorDia': serializer.toJson<int?>(maxPorDia),
      'codigoBarras': serializer.toJson<String?>(codigoBarras),
      'fotoPath': serializer.toJson<String?>(fotoPath),
    };
  }

  Remedio copyWith({
    int? id,
    String? nome,
    Value<String?> dosagem = const Value.absent(),
    String? tipo,
    bool? podePartir,
    int? gotasPorMl,
    bool? seNecessario,
    double? doseSeNecessario,
    Value<int?> intervaloMinHoras = const Value.absent(),
    Value<int?> maxPorDia = const Value.absent(),
    Value<String?> codigoBarras = const Value.absent(),
    Value<String?> fotoPath = const Value.absent(),
  }) => Remedio(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    dosagem: dosagem.present ? dosagem.value : this.dosagem,
    tipo: tipo ?? this.tipo,
    podePartir: podePartir ?? this.podePartir,
    gotasPorMl: gotasPorMl ?? this.gotasPorMl,
    seNecessario: seNecessario ?? this.seNecessario,
    doseSeNecessario: doseSeNecessario ?? this.doseSeNecessario,
    intervaloMinHoras: intervaloMinHoras.present
        ? intervaloMinHoras.value
        : this.intervaloMinHoras,
    maxPorDia: maxPorDia.present ? maxPorDia.value : this.maxPorDia,
    codigoBarras: codigoBarras.present ? codigoBarras.value : this.codigoBarras,
    fotoPath: fotoPath.present ? fotoPath.value : this.fotoPath,
  );
  Remedio copyWithCompanion(RemediosCompanion data) {
    return Remedio(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      dosagem: data.dosagem.present ? data.dosagem.value : this.dosagem,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      podePartir: data.podePartir.present
          ? data.podePartir.value
          : this.podePartir,
      gotasPorMl: data.gotasPorMl.present
          ? data.gotasPorMl.value
          : this.gotasPorMl,
      seNecessario: data.seNecessario.present
          ? data.seNecessario.value
          : this.seNecessario,
      doseSeNecessario: data.doseSeNecessario.present
          ? data.doseSeNecessario.value
          : this.doseSeNecessario,
      intervaloMinHoras: data.intervaloMinHoras.present
          ? data.intervaloMinHoras.value
          : this.intervaloMinHoras,
      maxPorDia: data.maxPorDia.present ? data.maxPorDia.value : this.maxPorDia,
      codigoBarras: data.codigoBarras.present
          ? data.codigoBarras.value
          : this.codigoBarras,
      fotoPath: data.fotoPath.present ? data.fotoPath.value : this.fotoPath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Remedio(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('dosagem: $dosagem, ')
          ..write('tipo: $tipo, ')
          ..write('podePartir: $podePartir, ')
          ..write('gotasPorMl: $gotasPorMl, ')
          ..write('seNecessario: $seNecessario, ')
          ..write('doseSeNecessario: $doseSeNecessario, ')
          ..write('intervaloMinHoras: $intervaloMinHoras, ')
          ..write('maxPorDia: $maxPorDia, ')
          ..write('codigoBarras: $codigoBarras, ')
          ..write('fotoPath: $fotoPath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nome,
    dosagem,
    tipo,
    podePartir,
    gotasPorMl,
    seNecessario,
    doseSeNecessario,
    intervaloMinHoras,
    maxPorDia,
    codigoBarras,
    fotoPath,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Remedio &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.dosagem == this.dosagem &&
          other.tipo == this.tipo &&
          other.podePartir == this.podePartir &&
          other.gotasPorMl == this.gotasPorMl &&
          other.seNecessario == this.seNecessario &&
          other.doseSeNecessario == this.doseSeNecessario &&
          other.intervaloMinHoras == this.intervaloMinHoras &&
          other.maxPorDia == this.maxPorDia &&
          other.codigoBarras == this.codigoBarras &&
          other.fotoPath == this.fotoPath);
}

class RemediosCompanion extends UpdateCompanion<Remedio> {
  final Value<int> id;
  final Value<String> nome;
  final Value<String?> dosagem;
  final Value<String> tipo;
  final Value<bool> podePartir;
  final Value<int> gotasPorMl;
  final Value<bool> seNecessario;
  final Value<double> doseSeNecessario;
  final Value<int?> intervaloMinHoras;
  final Value<int?> maxPorDia;
  final Value<String?> codigoBarras;
  final Value<String?> fotoPath;
  const RemediosCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.dosagem = const Value.absent(),
    this.tipo = const Value.absent(),
    this.podePartir = const Value.absent(),
    this.gotasPorMl = const Value.absent(),
    this.seNecessario = const Value.absent(),
    this.doseSeNecessario = const Value.absent(),
    this.intervaloMinHoras = const Value.absent(),
    this.maxPorDia = const Value.absent(),
    this.codigoBarras = const Value.absent(),
    this.fotoPath = const Value.absent(),
  });
  RemediosCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    this.dosagem = const Value.absent(),
    this.tipo = const Value.absent(),
    this.podePartir = const Value.absent(),
    this.gotasPorMl = const Value.absent(),
    this.seNecessario = const Value.absent(),
    this.doseSeNecessario = const Value.absent(),
    this.intervaloMinHoras = const Value.absent(),
    this.maxPorDia = const Value.absent(),
    this.codigoBarras = const Value.absent(),
    this.fotoPath = const Value.absent(),
  }) : nome = Value(nome);
  static Insertable<Remedio> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<String>? dosagem,
    Expression<String>? tipo,
    Expression<bool>? podePartir,
    Expression<int>? gotasPorMl,
    Expression<bool>? seNecessario,
    Expression<double>? doseSeNecessario,
    Expression<int>? intervaloMinHoras,
    Expression<int>? maxPorDia,
    Expression<String>? codigoBarras,
    Expression<String>? fotoPath,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (dosagem != null) 'dosagem': dosagem,
      if (tipo != null) 'tipo': tipo,
      if (podePartir != null) 'pode_partir': podePartir,
      if (gotasPorMl != null) 'gotas_por_ml': gotasPorMl,
      if (seNecessario != null) 'se_necessario': seNecessario,
      if (doseSeNecessario != null) 'dose_se_necessario': doseSeNecessario,
      if (intervaloMinHoras != null) 'intervalo_min_horas': intervaloMinHoras,
      if (maxPorDia != null) 'max_por_dia': maxPorDia,
      if (codigoBarras != null) 'codigo_barras': codigoBarras,
      if (fotoPath != null) 'foto_path': fotoPath,
    });
  }

  RemediosCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<String?>? dosagem,
    Value<String>? tipo,
    Value<bool>? podePartir,
    Value<int>? gotasPorMl,
    Value<bool>? seNecessario,
    Value<double>? doseSeNecessario,
    Value<int?>? intervaloMinHoras,
    Value<int?>? maxPorDia,
    Value<String?>? codigoBarras,
    Value<String?>? fotoPath,
  }) {
    return RemediosCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      dosagem: dosagem ?? this.dosagem,
      tipo: tipo ?? this.tipo,
      podePartir: podePartir ?? this.podePartir,
      gotasPorMl: gotasPorMl ?? this.gotasPorMl,
      seNecessario: seNecessario ?? this.seNecessario,
      doseSeNecessario: doseSeNecessario ?? this.doseSeNecessario,
      intervaloMinHoras: intervaloMinHoras ?? this.intervaloMinHoras,
      maxPorDia: maxPorDia ?? this.maxPorDia,
      codigoBarras: codigoBarras ?? this.codigoBarras,
      fotoPath: fotoPath ?? this.fotoPath,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (dosagem.present) {
      map['dosagem'] = Variable<String>(dosagem.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (podePartir.present) {
      map['pode_partir'] = Variable<bool>(podePartir.value);
    }
    if (gotasPorMl.present) {
      map['gotas_por_ml'] = Variable<int>(gotasPorMl.value);
    }
    if (seNecessario.present) {
      map['se_necessario'] = Variable<bool>(seNecessario.value);
    }
    if (doseSeNecessario.present) {
      map['dose_se_necessario'] = Variable<double>(doseSeNecessario.value);
    }
    if (intervaloMinHoras.present) {
      map['intervalo_min_horas'] = Variable<int>(intervaloMinHoras.value);
    }
    if (maxPorDia.present) {
      map['max_por_dia'] = Variable<int>(maxPorDia.value);
    }
    if (codigoBarras.present) {
      map['codigo_barras'] = Variable<String>(codigoBarras.value);
    }
    if (fotoPath.present) {
      map['foto_path'] = Variable<String>(fotoPath.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemediosCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('dosagem: $dosagem, ')
          ..write('tipo: $tipo, ')
          ..write('podePartir: $podePartir, ')
          ..write('gotasPorMl: $gotasPorMl, ')
          ..write('seNecessario: $seNecessario, ')
          ..write('doseSeNecessario: $doseSeNecessario, ')
          ..write('intervaloMinHoras: $intervaloMinHoras, ')
          ..write('maxPorDia: $maxPorDia, ')
          ..write('codigoBarras: $codigoBarras, ')
          ..write('fotoPath: $fotoPath')
          ..write(')'))
        .toString();
  }
}

class $ComprasTable extends Compras with TableInfo<$ComprasTable, Compra> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ComprasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _remedioIdMeta = const VerificationMeta(
    'remedioId',
  );
  @override
  late final GeneratedColumn<int> remedioId = GeneratedColumn<int>(
    'remedio_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES remedios (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _quantidadeMeta = const VerificationMeta(
    'quantidade',
  );
  @override
  late final GeneratedColumn<double> quantidade = GeneratedColumn<double>(
    'quantidade',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _embalagemMeta = const VerificationMeta(
    'embalagem',
  );
  @override
  late final GeneratedColumn<String> embalagem = GeneratedColumn<String>(
    'embalagem',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('caixa'),
  );
  static const VerificationMeta _embalagensMeta = const VerificationMeta(
    'embalagens',
  );
  @override
  late final GeneratedColumn<int> embalagens = GeneratedColumn<int>(
    'embalagens',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _porEmbalagemMeta = const VerificationMeta(
    'porEmbalagem',
  );
  @override
  late final GeneratedColumn<double> porEmbalagem = GeneratedColumn<double>(
    'por_embalagem',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _valorCentavosMeta = const VerificationMeta(
    'valorCentavos',
  );
  @override
  late final GeneratedColumn<int> valorCentavos = GeneratedColumn<int>(
    'valor_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<DateTime> data = GeneratedColumn<DateTime>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remedioId,
    quantidade,
    embalagem,
    embalagens,
    porEmbalagem,
    valorCentavos,
    data,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'compras';
  @override
  VerificationContext validateIntegrity(
    Insertable<Compra> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remedio_id')) {
      context.handle(
        _remedioIdMeta,
        remedioId.isAcceptableOrUnknown(data['remedio_id']!, _remedioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_remedioIdMeta);
    }
    if (data.containsKey('quantidade')) {
      context.handle(
        _quantidadeMeta,
        quantidade.isAcceptableOrUnknown(data['quantidade']!, _quantidadeMeta),
      );
    } else if (isInserting) {
      context.missing(_quantidadeMeta);
    }
    if (data.containsKey('embalagem')) {
      context.handle(
        _embalagemMeta,
        embalagem.isAcceptableOrUnknown(data['embalagem']!, _embalagemMeta),
      );
    }
    if (data.containsKey('embalagens')) {
      context.handle(
        _embalagensMeta,
        embalagens.isAcceptableOrUnknown(data['embalagens']!, _embalagensMeta),
      );
    }
    if (data.containsKey('por_embalagem')) {
      context.handle(
        _porEmbalagemMeta,
        porEmbalagem.isAcceptableOrUnknown(
          data['por_embalagem']!,
          _porEmbalagemMeta,
        ),
      );
    }
    if (data.containsKey('valor_centavos')) {
      context.handle(
        _valorCentavosMeta,
        valorCentavos.isAcceptableOrUnknown(
          data['valor_centavos']!,
          _valorCentavosMeta,
        ),
      );
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Compra map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Compra(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remedioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remedio_id'],
      )!,
      quantidade: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantidade'],
      )!,
      embalagem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}embalagem'],
      )!,
      embalagens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}embalagens'],
      )!,
      porEmbalagem: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}por_embalagem'],
      ),
      valorCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor_centavos'],
      ),
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}data'],
      )!,
    );
  }

  @override
  $ComprasTable createAlias(String alias) {
    return $ComprasTable(attachedDatabase, alias);
  }
}

class Compra extends DataClass implements Insertable<Compra> {
  final int id;
  final int remedioId;
  final double quantidade;
  final String embalagem;
  final int embalagens;
  final double? porEmbalagem;
  final int? valorCentavos;
  final DateTime data;
  const Compra({
    required this.id,
    required this.remedioId,
    required this.quantidade,
    required this.embalagem,
    required this.embalagens,
    this.porEmbalagem,
    this.valorCentavos,
    required this.data,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['remedio_id'] = Variable<int>(remedioId);
    map['quantidade'] = Variable<double>(quantidade);
    map['embalagem'] = Variable<String>(embalagem);
    map['embalagens'] = Variable<int>(embalagens);
    if (!nullToAbsent || porEmbalagem != null) {
      map['por_embalagem'] = Variable<double>(porEmbalagem);
    }
    if (!nullToAbsent || valorCentavos != null) {
      map['valor_centavos'] = Variable<int>(valorCentavos);
    }
    map['data'] = Variable<DateTime>(data);
    return map;
  }

  ComprasCompanion toCompanion(bool nullToAbsent) {
    return ComprasCompanion(
      id: Value(id),
      remedioId: Value(remedioId),
      quantidade: Value(quantidade),
      embalagem: Value(embalagem),
      embalagens: Value(embalagens),
      porEmbalagem: porEmbalagem == null && nullToAbsent
          ? const Value.absent()
          : Value(porEmbalagem),
      valorCentavos: valorCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(valorCentavos),
      data: Value(data),
    );
  }

  factory Compra.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Compra(
      id: serializer.fromJson<int>(json['id']),
      remedioId: serializer.fromJson<int>(json['remedioId']),
      quantidade: serializer.fromJson<double>(json['quantidade']),
      embalagem: serializer.fromJson<String>(json['embalagem']),
      embalagens: serializer.fromJson<int>(json['embalagens']),
      porEmbalagem: serializer.fromJson<double?>(json['porEmbalagem']),
      valorCentavos: serializer.fromJson<int?>(json['valorCentavos']),
      data: serializer.fromJson<DateTime>(json['data']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remedioId': serializer.toJson<int>(remedioId),
      'quantidade': serializer.toJson<double>(quantidade),
      'embalagem': serializer.toJson<String>(embalagem),
      'embalagens': serializer.toJson<int>(embalagens),
      'porEmbalagem': serializer.toJson<double?>(porEmbalagem),
      'valorCentavos': serializer.toJson<int?>(valorCentavos),
      'data': serializer.toJson<DateTime>(data),
    };
  }

  Compra copyWith({
    int? id,
    int? remedioId,
    double? quantidade,
    String? embalagem,
    int? embalagens,
    Value<double?> porEmbalagem = const Value.absent(),
    Value<int?> valorCentavos = const Value.absent(),
    DateTime? data,
  }) => Compra(
    id: id ?? this.id,
    remedioId: remedioId ?? this.remedioId,
    quantidade: quantidade ?? this.quantidade,
    embalagem: embalagem ?? this.embalagem,
    embalagens: embalagens ?? this.embalagens,
    porEmbalagem: porEmbalagem.present ? porEmbalagem.value : this.porEmbalagem,
    valorCentavos: valorCentavos.present
        ? valorCentavos.value
        : this.valorCentavos,
    data: data ?? this.data,
  );
  Compra copyWithCompanion(ComprasCompanion data) {
    return Compra(
      id: data.id.present ? data.id.value : this.id,
      remedioId: data.remedioId.present ? data.remedioId.value : this.remedioId,
      quantidade: data.quantidade.present
          ? data.quantidade.value
          : this.quantidade,
      embalagem: data.embalagem.present ? data.embalagem.value : this.embalagem,
      embalagens: data.embalagens.present
          ? data.embalagens.value
          : this.embalagens,
      porEmbalagem: data.porEmbalagem.present
          ? data.porEmbalagem.value
          : this.porEmbalagem,
      valorCentavos: data.valorCentavos.present
          ? data.valorCentavos.value
          : this.valorCentavos,
      data: data.data.present ? data.data.value : this.data,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Compra(')
          ..write('id: $id, ')
          ..write('remedioId: $remedioId, ')
          ..write('quantidade: $quantidade, ')
          ..write('embalagem: $embalagem, ')
          ..write('embalagens: $embalagens, ')
          ..write('porEmbalagem: $porEmbalagem, ')
          ..write('valorCentavos: $valorCentavos, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    remedioId,
    quantidade,
    embalagem,
    embalagens,
    porEmbalagem,
    valorCentavos,
    data,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Compra &&
          other.id == this.id &&
          other.remedioId == this.remedioId &&
          other.quantidade == this.quantidade &&
          other.embalagem == this.embalagem &&
          other.embalagens == this.embalagens &&
          other.porEmbalagem == this.porEmbalagem &&
          other.valorCentavos == this.valorCentavos &&
          other.data == this.data);
}

class ComprasCompanion extends UpdateCompanion<Compra> {
  final Value<int> id;
  final Value<int> remedioId;
  final Value<double> quantidade;
  final Value<String> embalagem;
  final Value<int> embalagens;
  final Value<double?> porEmbalagem;
  final Value<int?> valorCentavos;
  final Value<DateTime> data;
  const ComprasCompanion({
    this.id = const Value.absent(),
    this.remedioId = const Value.absent(),
    this.quantidade = const Value.absent(),
    this.embalagem = const Value.absent(),
    this.embalagens = const Value.absent(),
    this.porEmbalagem = const Value.absent(),
    this.valorCentavos = const Value.absent(),
    this.data = const Value.absent(),
  });
  ComprasCompanion.insert({
    this.id = const Value.absent(),
    required int remedioId,
    required double quantidade,
    this.embalagem = const Value.absent(),
    this.embalagens = const Value.absent(),
    this.porEmbalagem = const Value.absent(),
    this.valorCentavos = const Value.absent(),
    required DateTime data,
  }) : remedioId = Value(remedioId),
       quantidade = Value(quantidade),
       data = Value(data);
  static Insertable<Compra> custom({
    Expression<int>? id,
    Expression<int>? remedioId,
    Expression<double>? quantidade,
    Expression<String>? embalagem,
    Expression<int>? embalagens,
    Expression<double>? porEmbalagem,
    Expression<int>? valorCentavos,
    Expression<DateTime>? data,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remedioId != null) 'remedio_id': remedioId,
      if (quantidade != null) 'quantidade': quantidade,
      if (embalagem != null) 'embalagem': embalagem,
      if (embalagens != null) 'embalagens': embalagens,
      if (porEmbalagem != null) 'por_embalagem': porEmbalagem,
      if (valorCentavos != null) 'valor_centavos': valorCentavos,
      if (data != null) 'data': data,
    });
  }

  ComprasCompanion copyWith({
    Value<int>? id,
    Value<int>? remedioId,
    Value<double>? quantidade,
    Value<String>? embalagem,
    Value<int>? embalagens,
    Value<double?>? porEmbalagem,
    Value<int?>? valorCentavos,
    Value<DateTime>? data,
  }) {
    return ComprasCompanion(
      id: id ?? this.id,
      remedioId: remedioId ?? this.remedioId,
      quantidade: quantidade ?? this.quantidade,
      embalagem: embalagem ?? this.embalagem,
      embalagens: embalagens ?? this.embalagens,
      porEmbalagem: porEmbalagem ?? this.porEmbalagem,
      valorCentavos: valorCentavos ?? this.valorCentavos,
      data: data ?? this.data,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remedioId.present) {
      map['remedio_id'] = Variable<int>(remedioId.value);
    }
    if (quantidade.present) {
      map['quantidade'] = Variable<double>(quantidade.value);
    }
    if (embalagem.present) {
      map['embalagem'] = Variable<String>(embalagem.value);
    }
    if (embalagens.present) {
      map['embalagens'] = Variable<int>(embalagens.value);
    }
    if (porEmbalagem.present) {
      map['por_embalagem'] = Variable<double>(porEmbalagem.value);
    }
    if (valorCentavos.present) {
      map['valor_centavos'] = Variable<int>(valorCentavos.value);
    }
    if (data.present) {
      map['data'] = Variable<DateTime>(data.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ComprasCompanion(')
          ..write('id: $id, ')
          ..write('remedioId: $remedioId, ')
          ..write('quantidade: $quantidade, ')
          ..write('embalagem: $embalagem, ')
          ..write('embalagens: $embalagens, ')
          ..write('porEmbalagem: $porEmbalagem, ')
          ..write('valorCentavos: $valorCentavos, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }
}

class $HorariosTable extends Horarios with TableInfo<$HorariosTable, Horario> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HorariosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _remedioIdMeta = const VerificationMeta(
    'remedioId',
  );
  @override
  late final GeneratedColumn<int> remedioId = GeneratedColumn<int>(
    'remedio_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES remedios (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _minutoDoDiaMeta = const VerificationMeta(
    'minutoDoDia',
  );
  @override
  late final GeneratedColumn<int> minutoDoDia = GeneratedColumn<int>(
    'minuto_do_dia',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unidadesPorDoseMeta = const VerificationMeta(
    'unidadesPorDose',
  );
  @override
  late final GeneratedColumn<double> unidadesPorDose = GeneratedColumn<double>(
    'unidades_por_dose',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _diasSemanaMascaraMeta = const VerificationMeta(
    'diasSemanaMascara',
  );
  @override
  late final GeneratedColumn<int> diasSemanaMascara = GeneratedColumn<int>(
    'dias_semana_mascara',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(127),
  );
  static const VerificationMeta _ativoMeta = const VerificationMeta('ativo');
  @override
  late final GeneratedColumn<bool> ativo = GeneratedColumn<bool>(
    'ativo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ativo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _validoDesdeMeta = const VerificationMeta(
    'validoDesde',
  );
  @override
  late final GeneratedColumn<DateTime> validoDesde = GeneratedColumn<DateTime>(
    'valido_desde',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: () => relogio(),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remedioId,
    minutoDoDia,
    unidadesPorDose,
    diasSemanaMascara,
    ativo,
    validoDesde,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'horarios';
  @override
  VerificationContext validateIntegrity(
    Insertable<Horario> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remedio_id')) {
      context.handle(
        _remedioIdMeta,
        remedioId.isAcceptableOrUnknown(data['remedio_id']!, _remedioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_remedioIdMeta);
    }
    if (data.containsKey('minuto_do_dia')) {
      context.handle(
        _minutoDoDiaMeta,
        minutoDoDia.isAcceptableOrUnknown(
          data['minuto_do_dia']!,
          _minutoDoDiaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_minutoDoDiaMeta);
    }
    if (data.containsKey('unidades_por_dose')) {
      context.handle(
        _unidadesPorDoseMeta,
        unidadesPorDose.isAcceptableOrUnknown(
          data['unidades_por_dose']!,
          _unidadesPorDoseMeta,
        ),
      );
    }
    if (data.containsKey('dias_semana_mascara')) {
      context.handle(
        _diasSemanaMascaraMeta,
        diasSemanaMascara.isAcceptableOrUnknown(
          data['dias_semana_mascara']!,
          _diasSemanaMascaraMeta,
        ),
      );
    }
    if (data.containsKey('ativo')) {
      context.handle(
        _ativoMeta,
        ativo.isAcceptableOrUnknown(data['ativo']!, _ativoMeta),
      );
    }
    if (data.containsKey('valido_desde')) {
      context.handle(
        _validoDesdeMeta,
        validoDesde.isAcceptableOrUnknown(
          data['valido_desde']!,
          _validoDesdeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Horario map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Horario(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remedioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remedio_id'],
      )!,
      minutoDoDia: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minuto_do_dia'],
      )!,
      unidadesPorDose: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}unidades_por_dose'],
      )!,
      diasSemanaMascara: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dias_semana_mascara'],
      )!,
      ativo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ativo'],
      )!,
      validoDesde: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}valido_desde'],
      )!,
    );
  }

  @override
  $HorariosTable createAlias(String alias) {
    return $HorariosTable(attachedDatabase, alias);
  }
}

class Horario extends DataClass implements Insertable<Horario> {
  final int id;
  final int remedioId;
  final int minutoDoDia;
  final double unidadesPorDose;
  final int diasSemanaMascara;
  final bool ativo;
  final DateTime validoDesde;
  const Horario({
    required this.id,
    required this.remedioId,
    required this.minutoDoDia,
    required this.unidadesPorDose,
    required this.diasSemanaMascara,
    required this.ativo,
    required this.validoDesde,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['remedio_id'] = Variable<int>(remedioId);
    map['minuto_do_dia'] = Variable<int>(minutoDoDia);
    map['unidades_por_dose'] = Variable<double>(unidadesPorDose);
    map['dias_semana_mascara'] = Variable<int>(diasSemanaMascara);
    map['ativo'] = Variable<bool>(ativo);
    map['valido_desde'] = Variable<DateTime>(validoDesde);
    return map;
  }

  HorariosCompanion toCompanion(bool nullToAbsent) {
    return HorariosCompanion(
      id: Value(id),
      remedioId: Value(remedioId),
      minutoDoDia: Value(minutoDoDia),
      unidadesPorDose: Value(unidadesPorDose),
      diasSemanaMascara: Value(diasSemanaMascara),
      ativo: Value(ativo),
      validoDesde: Value(validoDesde),
    );
  }

  factory Horario.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Horario(
      id: serializer.fromJson<int>(json['id']),
      remedioId: serializer.fromJson<int>(json['remedioId']),
      minutoDoDia: serializer.fromJson<int>(json['minutoDoDia']),
      unidadesPorDose: serializer.fromJson<double>(json['unidadesPorDose']),
      diasSemanaMascara: serializer.fromJson<int>(json['diasSemanaMascara']),
      ativo: serializer.fromJson<bool>(json['ativo']),
      validoDesde: serializer.fromJson<DateTime>(json['validoDesde']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remedioId': serializer.toJson<int>(remedioId),
      'minutoDoDia': serializer.toJson<int>(minutoDoDia),
      'unidadesPorDose': serializer.toJson<double>(unidadesPorDose),
      'diasSemanaMascara': serializer.toJson<int>(diasSemanaMascara),
      'ativo': serializer.toJson<bool>(ativo),
      'validoDesde': serializer.toJson<DateTime>(validoDesde),
    };
  }

  Horario copyWith({
    int? id,
    int? remedioId,
    int? minutoDoDia,
    double? unidadesPorDose,
    int? diasSemanaMascara,
    bool? ativo,
    DateTime? validoDesde,
  }) => Horario(
    id: id ?? this.id,
    remedioId: remedioId ?? this.remedioId,
    minutoDoDia: minutoDoDia ?? this.minutoDoDia,
    unidadesPorDose: unidadesPorDose ?? this.unidadesPorDose,
    diasSemanaMascara: diasSemanaMascara ?? this.diasSemanaMascara,
    ativo: ativo ?? this.ativo,
    validoDesde: validoDesde ?? this.validoDesde,
  );
  Horario copyWithCompanion(HorariosCompanion data) {
    return Horario(
      id: data.id.present ? data.id.value : this.id,
      remedioId: data.remedioId.present ? data.remedioId.value : this.remedioId,
      minutoDoDia: data.minutoDoDia.present
          ? data.minutoDoDia.value
          : this.minutoDoDia,
      unidadesPorDose: data.unidadesPorDose.present
          ? data.unidadesPorDose.value
          : this.unidadesPorDose,
      diasSemanaMascara: data.diasSemanaMascara.present
          ? data.diasSemanaMascara.value
          : this.diasSemanaMascara,
      ativo: data.ativo.present ? data.ativo.value : this.ativo,
      validoDesde: data.validoDesde.present
          ? data.validoDesde.value
          : this.validoDesde,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Horario(')
          ..write('id: $id, ')
          ..write('remedioId: $remedioId, ')
          ..write('minutoDoDia: $minutoDoDia, ')
          ..write('unidadesPorDose: $unidadesPorDose, ')
          ..write('diasSemanaMascara: $diasSemanaMascara, ')
          ..write('ativo: $ativo, ')
          ..write('validoDesde: $validoDesde')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    remedioId,
    minutoDoDia,
    unidadesPorDose,
    diasSemanaMascara,
    ativo,
    validoDesde,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Horario &&
          other.id == this.id &&
          other.remedioId == this.remedioId &&
          other.minutoDoDia == this.minutoDoDia &&
          other.unidadesPorDose == this.unidadesPorDose &&
          other.diasSemanaMascara == this.diasSemanaMascara &&
          other.ativo == this.ativo &&
          other.validoDesde == this.validoDesde);
}

class HorariosCompanion extends UpdateCompanion<Horario> {
  final Value<int> id;
  final Value<int> remedioId;
  final Value<int> minutoDoDia;
  final Value<double> unidadesPorDose;
  final Value<int> diasSemanaMascara;
  final Value<bool> ativo;
  final Value<DateTime> validoDesde;
  const HorariosCompanion({
    this.id = const Value.absent(),
    this.remedioId = const Value.absent(),
    this.minutoDoDia = const Value.absent(),
    this.unidadesPorDose = const Value.absent(),
    this.diasSemanaMascara = const Value.absent(),
    this.ativo = const Value.absent(),
    this.validoDesde = const Value.absent(),
  });
  HorariosCompanion.insert({
    this.id = const Value.absent(),
    required int remedioId,
    required int minutoDoDia,
    this.unidadesPorDose = const Value.absent(),
    this.diasSemanaMascara = const Value.absent(),
    this.ativo = const Value.absent(),
    this.validoDesde = const Value.absent(),
  }) : remedioId = Value(remedioId),
       minutoDoDia = Value(minutoDoDia);
  static Insertable<Horario> custom({
    Expression<int>? id,
    Expression<int>? remedioId,
    Expression<int>? minutoDoDia,
    Expression<double>? unidadesPorDose,
    Expression<int>? diasSemanaMascara,
    Expression<bool>? ativo,
    Expression<DateTime>? validoDesde,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remedioId != null) 'remedio_id': remedioId,
      if (minutoDoDia != null) 'minuto_do_dia': minutoDoDia,
      if (unidadesPorDose != null) 'unidades_por_dose': unidadesPorDose,
      if (diasSemanaMascara != null) 'dias_semana_mascara': diasSemanaMascara,
      if (ativo != null) 'ativo': ativo,
      if (validoDesde != null) 'valido_desde': validoDesde,
    });
  }

  HorariosCompanion copyWith({
    Value<int>? id,
    Value<int>? remedioId,
    Value<int>? minutoDoDia,
    Value<double>? unidadesPorDose,
    Value<int>? diasSemanaMascara,
    Value<bool>? ativo,
    Value<DateTime>? validoDesde,
  }) {
    return HorariosCompanion(
      id: id ?? this.id,
      remedioId: remedioId ?? this.remedioId,
      minutoDoDia: minutoDoDia ?? this.minutoDoDia,
      unidadesPorDose: unidadesPorDose ?? this.unidadesPorDose,
      diasSemanaMascara: diasSemanaMascara ?? this.diasSemanaMascara,
      ativo: ativo ?? this.ativo,
      validoDesde: validoDesde ?? this.validoDesde,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remedioId.present) {
      map['remedio_id'] = Variable<int>(remedioId.value);
    }
    if (minutoDoDia.present) {
      map['minuto_do_dia'] = Variable<int>(minutoDoDia.value);
    }
    if (unidadesPorDose.present) {
      map['unidades_por_dose'] = Variable<double>(unidadesPorDose.value);
    }
    if (diasSemanaMascara.present) {
      map['dias_semana_mascara'] = Variable<int>(diasSemanaMascara.value);
    }
    if (ativo.present) {
      map['ativo'] = Variable<bool>(ativo.value);
    }
    if (validoDesde.present) {
      map['valido_desde'] = Variable<DateTime>(validoDesde.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HorariosCompanion(')
          ..write('id: $id, ')
          ..write('remedioId: $remedioId, ')
          ..write('minutoDoDia: $minutoDoDia, ')
          ..write('unidadesPorDose: $unidadesPorDose, ')
          ..write('diasSemanaMascara: $diasSemanaMascara, ')
          ..write('ativo: $ativo, ')
          ..write('validoDesde: $validoDesde')
          ..write(')'))
        .toString();
  }
}

class $DosesTable extends Doses with TableInfo<$DosesTable, Dose> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DosesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _horarioIdMeta = const VerificationMeta(
    'horarioId',
  );
  @override
  late final GeneratedColumn<int> horarioId = GeneratedColumn<int>(
    'horario_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES horarios (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _previstaParaMeta = const VerificationMeta(
    'previstaPara',
  );
  @override
  late final GeneratedColumn<DateTime> previstaPara = GeneratedColumn<DateTime>(
    'prevista_para',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tomadaEmMeta = const VerificationMeta(
    'tomadaEm',
  );
  @override
  late final GeneratedColumn<DateTime> tomadaEm = GeneratedColumn<DateTime>(
    'tomada_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _puladaMeta = const VerificationMeta('pulada');
  @override
  late final GeneratedColumn<bool> pulada = GeneratedColumn<bool>(
    'pulada',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pulada" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _unidadesMeta = const VerificationMeta(
    'unidades',
  );
  @override
  late final GeneratedColumn<double> unidades = GeneratedColumn<double>(
    'unidades',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    horarioId,
    previstaPara,
    tomadaEm,
    pulada,
    unidades,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'doses';
  @override
  VerificationContext validateIntegrity(
    Insertable<Dose> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('horario_id')) {
      context.handle(
        _horarioIdMeta,
        horarioId.isAcceptableOrUnknown(data['horario_id']!, _horarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_horarioIdMeta);
    }
    if (data.containsKey('prevista_para')) {
      context.handle(
        _previstaParaMeta,
        previstaPara.isAcceptableOrUnknown(
          data['prevista_para']!,
          _previstaParaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_previstaParaMeta);
    }
    if (data.containsKey('tomada_em')) {
      context.handle(
        _tomadaEmMeta,
        tomadaEm.isAcceptableOrUnknown(data['tomada_em']!, _tomadaEmMeta),
      );
    }
    if (data.containsKey('pulada')) {
      context.handle(
        _puladaMeta,
        pulada.isAcceptableOrUnknown(data['pulada']!, _puladaMeta),
      );
    }
    if (data.containsKey('unidades')) {
      context.handle(
        _unidadesMeta,
        unidades.isAcceptableOrUnknown(data['unidades']!, _unidadesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {horarioId, previstaPara},
  ];
  @override
  Dose map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Dose(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      horarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}horario_id'],
      )!,
      previstaPara: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}prevista_para'],
      )!,
      tomadaEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tomada_em'],
      ),
      pulada: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pulada'],
      )!,
      unidades: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}unidades'],
      )!,
    );
  }

  @override
  $DosesTable createAlias(String alias) {
    return $DosesTable(attachedDatabase, alias);
  }
}

class Dose extends DataClass implements Insertable<Dose> {
  final int id;
  final int horarioId;
  final DateTime previstaPara;
  final DateTime? tomadaEm;
  final bool pulada;
  final double unidades;
  const Dose({
    required this.id,
    required this.horarioId,
    required this.previstaPara,
    this.tomadaEm,
    required this.pulada,
    required this.unidades,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['horario_id'] = Variable<int>(horarioId);
    map['prevista_para'] = Variable<DateTime>(previstaPara);
    if (!nullToAbsent || tomadaEm != null) {
      map['tomada_em'] = Variable<DateTime>(tomadaEm);
    }
    map['pulada'] = Variable<bool>(pulada);
    map['unidades'] = Variable<double>(unidades);
    return map;
  }

  DosesCompanion toCompanion(bool nullToAbsent) {
    return DosesCompanion(
      id: Value(id),
      horarioId: Value(horarioId),
      previstaPara: Value(previstaPara),
      tomadaEm: tomadaEm == null && nullToAbsent
          ? const Value.absent()
          : Value(tomadaEm),
      pulada: Value(pulada),
      unidades: Value(unidades),
    );
  }

  factory Dose.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Dose(
      id: serializer.fromJson<int>(json['id']),
      horarioId: serializer.fromJson<int>(json['horarioId']),
      previstaPara: serializer.fromJson<DateTime>(json['previstaPara']),
      tomadaEm: serializer.fromJson<DateTime?>(json['tomadaEm']),
      pulada: serializer.fromJson<bool>(json['pulada']),
      unidades: serializer.fromJson<double>(json['unidades']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'horarioId': serializer.toJson<int>(horarioId),
      'previstaPara': serializer.toJson<DateTime>(previstaPara),
      'tomadaEm': serializer.toJson<DateTime?>(tomadaEm),
      'pulada': serializer.toJson<bool>(pulada),
      'unidades': serializer.toJson<double>(unidades),
    };
  }

  Dose copyWith({
    int? id,
    int? horarioId,
    DateTime? previstaPara,
    Value<DateTime?> tomadaEm = const Value.absent(),
    bool? pulada,
    double? unidades,
  }) => Dose(
    id: id ?? this.id,
    horarioId: horarioId ?? this.horarioId,
    previstaPara: previstaPara ?? this.previstaPara,
    tomadaEm: tomadaEm.present ? tomadaEm.value : this.tomadaEm,
    pulada: pulada ?? this.pulada,
    unidades: unidades ?? this.unidades,
  );
  Dose copyWithCompanion(DosesCompanion data) {
    return Dose(
      id: data.id.present ? data.id.value : this.id,
      horarioId: data.horarioId.present ? data.horarioId.value : this.horarioId,
      previstaPara: data.previstaPara.present
          ? data.previstaPara.value
          : this.previstaPara,
      tomadaEm: data.tomadaEm.present ? data.tomadaEm.value : this.tomadaEm,
      pulada: data.pulada.present ? data.pulada.value : this.pulada,
      unidades: data.unidades.present ? data.unidades.value : this.unidades,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Dose(')
          ..write('id: $id, ')
          ..write('horarioId: $horarioId, ')
          ..write('previstaPara: $previstaPara, ')
          ..write('tomadaEm: $tomadaEm, ')
          ..write('pulada: $pulada, ')
          ..write('unidades: $unidades')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, horarioId, previstaPara, tomadaEm, pulada, unidades);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Dose &&
          other.id == this.id &&
          other.horarioId == this.horarioId &&
          other.previstaPara == this.previstaPara &&
          other.tomadaEm == this.tomadaEm &&
          other.pulada == this.pulada &&
          other.unidades == this.unidades);
}

class DosesCompanion extends UpdateCompanion<Dose> {
  final Value<int> id;
  final Value<int> horarioId;
  final Value<DateTime> previstaPara;
  final Value<DateTime?> tomadaEm;
  final Value<bool> pulada;
  final Value<double> unidades;
  const DosesCompanion({
    this.id = const Value.absent(),
    this.horarioId = const Value.absent(),
    this.previstaPara = const Value.absent(),
    this.tomadaEm = const Value.absent(),
    this.pulada = const Value.absent(),
    this.unidades = const Value.absent(),
  });
  DosesCompanion.insert({
    this.id = const Value.absent(),
    required int horarioId,
    required DateTime previstaPara,
    this.tomadaEm = const Value.absent(),
    this.pulada = const Value.absent(),
    this.unidades = const Value.absent(),
  }) : horarioId = Value(horarioId),
       previstaPara = Value(previstaPara);
  static Insertable<Dose> custom({
    Expression<int>? id,
    Expression<int>? horarioId,
    Expression<DateTime>? previstaPara,
    Expression<DateTime>? tomadaEm,
    Expression<bool>? pulada,
    Expression<double>? unidades,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (horarioId != null) 'horario_id': horarioId,
      if (previstaPara != null) 'prevista_para': previstaPara,
      if (tomadaEm != null) 'tomada_em': tomadaEm,
      if (pulada != null) 'pulada': pulada,
      if (unidades != null) 'unidades': unidades,
    });
  }

  DosesCompanion copyWith({
    Value<int>? id,
    Value<int>? horarioId,
    Value<DateTime>? previstaPara,
    Value<DateTime?>? tomadaEm,
    Value<bool>? pulada,
    Value<double>? unidades,
  }) {
    return DosesCompanion(
      id: id ?? this.id,
      horarioId: horarioId ?? this.horarioId,
      previstaPara: previstaPara ?? this.previstaPara,
      tomadaEm: tomadaEm ?? this.tomadaEm,
      pulada: pulada ?? this.pulada,
      unidades: unidades ?? this.unidades,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (horarioId.present) {
      map['horario_id'] = Variable<int>(horarioId.value);
    }
    if (previstaPara.present) {
      map['prevista_para'] = Variable<DateTime>(previstaPara.value);
    }
    if (tomadaEm.present) {
      map['tomada_em'] = Variable<DateTime>(tomadaEm.value);
    }
    if (pulada.present) {
      map['pulada'] = Variable<bool>(pulada.value);
    }
    if (unidades.present) {
      map['unidades'] = Variable<double>(unidades.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DosesCompanion(')
          ..write('id: $id, ')
          ..write('horarioId: $horarioId, ')
          ..write('previstaPara: $previstaPara, ')
          ..write('tomadaEm: $tomadaEm, ')
          ..write('pulada: $pulada, ')
          ..write('unidades: $unidades')
          ..write(')'))
        .toString();
  }
}

class $DosesExtrasTable extends DosesExtras
    with TableInfo<$DosesExtrasTable, DosesExtra> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DosesExtrasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _remedioIdMeta = const VerificationMeta(
    'remedioId',
  );
  @override
  late final GeneratedColumn<int> remedioId = GeneratedColumn<int>(
    'remedio_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES remedios (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _quantidadeMeta = const VerificationMeta(
    'quantidade',
  );
  @override
  late final GeneratedColumn<double> quantidade = GeneratedColumn<double>(
    'quantidade',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tomadaEmMeta = const VerificationMeta(
    'tomadaEm',
  );
  @override
  late final GeneratedColumn<DateTime> tomadaEm = GeneratedColumn<DateTime>(
    'tomada_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _motivoMeta = const VerificationMeta('motivo');
  @override
  late final GeneratedColumn<String> motivo = GeneratedColumn<String>(
    'motivo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remedioId,
    quantidade,
    tomadaEm,
    motivo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'doses_extras';
  @override
  VerificationContext validateIntegrity(
    Insertable<DosesExtra> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remedio_id')) {
      context.handle(
        _remedioIdMeta,
        remedioId.isAcceptableOrUnknown(data['remedio_id']!, _remedioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_remedioIdMeta);
    }
    if (data.containsKey('quantidade')) {
      context.handle(
        _quantidadeMeta,
        quantidade.isAcceptableOrUnknown(data['quantidade']!, _quantidadeMeta),
      );
    } else if (isInserting) {
      context.missing(_quantidadeMeta);
    }
    if (data.containsKey('tomada_em')) {
      context.handle(
        _tomadaEmMeta,
        tomadaEm.isAcceptableOrUnknown(data['tomada_em']!, _tomadaEmMeta),
      );
    } else if (isInserting) {
      context.missing(_tomadaEmMeta);
    }
    if (data.containsKey('motivo')) {
      context.handle(
        _motivoMeta,
        motivo.isAcceptableOrUnknown(data['motivo']!, _motivoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DosesExtra map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DosesExtra(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remedioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remedio_id'],
      )!,
      quantidade: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantidade'],
      )!,
      tomadaEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tomada_em'],
      )!,
      motivo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motivo'],
      ),
    );
  }

  @override
  $DosesExtrasTable createAlias(String alias) {
    return $DosesExtrasTable(attachedDatabase, alias);
  }
}

class DosesExtra extends DataClass implements Insertable<DosesExtra> {
  final int id;
  final int remedioId;
  final double quantidade;
  final DateTime tomadaEm;
  final String? motivo;
  const DosesExtra({
    required this.id,
    required this.remedioId,
    required this.quantidade,
    required this.tomadaEm,
    this.motivo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['remedio_id'] = Variable<int>(remedioId);
    map['quantidade'] = Variable<double>(quantidade);
    map['tomada_em'] = Variable<DateTime>(tomadaEm);
    if (!nullToAbsent || motivo != null) {
      map['motivo'] = Variable<String>(motivo);
    }
    return map;
  }

  DosesExtrasCompanion toCompanion(bool nullToAbsent) {
    return DosesExtrasCompanion(
      id: Value(id),
      remedioId: Value(remedioId),
      quantidade: Value(quantidade),
      tomadaEm: Value(tomadaEm),
      motivo: motivo == null && nullToAbsent
          ? const Value.absent()
          : Value(motivo),
    );
  }

  factory DosesExtra.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DosesExtra(
      id: serializer.fromJson<int>(json['id']),
      remedioId: serializer.fromJson<int>(json['remedioId']),
      quantidade: serializer.fromJson<double>(json['quantidade']),
      tomadaEm: serializer.fromJson<DateTime>(json['tomadaEm']),
      motivo: serializer.fromJson<String?>(json['motivo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remedioId': serializer.toJson<int>(remedioId),
      'quantidade': serializer.toJson<double>(quantidade),
      'tomadaEm': serializer.toJson<DateTime>(tomadaEm),
      'motivo': serializer.toJson<String?>(motivo),
    };
  }

  DosesExtra copyWith({
    int? id,
    int? remedioId,
    double? quantidade,
    DateTime? tomadaEm,
    Value<String?> motivo = const Value.absent(),
  }) => DosesExtra(
    id: id ?? this.id,
    remedioId: remedioId ?? this.remedioId,
    quantidade: quantidade ?? this.quantidade,
    tomadaEm: tomadaEm ?? this.tomadaEm,
    motivo: motivo.present ? motivo.value : this.motivo,
  );
  DosesExtra copyWithCompanion(DosesExtrasCompanion data) {
    return DosesExtra(
      id: data.id.present ? data.id.value : this.id,
      remedioId: data.remedioId.present ? data.remedioId.value : this.remedioId,
      quantidade: data.quantidade.present
          ? data.quantidade.value
          : this.quantidade,
      tomadaEm: data.tomadaEm.present ? data.tomadaEm.value : this.tomadaEm,
      motivo: data.motivo.present ? data.motivo.value : this.motivo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DosesExtra(')
          ..write('id: $id, ')
          ..write('remedioId: $remedioId, ')
          ..write('quantidade: $quantidade, ')
          ..write('tomadaEm: $tomadaEm, ')
          ..write('motivo: $motivo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, remedioId, quantidade, tomadaEm, motivo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DosesExtra &&
          other.id == this.id &&
          other.remedioId == this.remedioId &&
          other.quantidade == this.quantidade &&
          other.tomadaEm == this.tomadaEm &&
          other.motivo == this.motivo);
}

class DosesExtrasCompanion extends UpdateCompanion<DosesExtra> {
  final Value<int> id;
  final Value<int> remedioId;
  final Value<double> quantidade;
  final Value<DateTime> tomadaEm;
  final Value<String?> motivo;
  const DosesExtrasCompanion({
    this.id = const Value.absent(),
    this.remedioId = const Value.absent(),
    this.quantidade = const Value.absent(),
    this.tomadaEm = const Value.absent(),
    this.motivo = const Value.absent(),
  });
  DosesExtrasCompanion.insert({
    this.id = const Value.absent(),
    required int remedioId,
    required double quantidade,
    required DateTime tomadaEm,
    this.motivo = const Value.absent(),
  }) : remedioId = Value(remedioId),
       quantidade = Value(quantidade),
       tomadaEm = Value(tomadaEm);
  static Insertable<DosesExtra> custom({
    Expression<int>? id,
    Expression<int>? remedioId,
    Expression<double>? quantidade,
    Expression<DateTime>? tomadaEm,
    Expression<String>? motivo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remedioId != null) 'remedio_id': remedioId,
      if (quantidade != null) 'quantidade': quantidade,
      if (tomadaEm != null) 'tomada_em': tomadaEm,
      if (motivo != null) 'motivo': motivo,
    });
  }

  DosesExtrasCompanion copyWith({
    Value<int>? id,
    Value<int>? remedioId,
    Value<double>? quantidade,
    Value<DateTime>? tomadaEm,
    Value<String?>? motivo,
  }) {
    return DosesExtrasCompanion(
      id: id ?? this.id,
      remedioId: remedioId ?? this.remedioId,
      quantidade: quantidade ?? this.quantidade,
      tomadaEm: tomadaEm ?? this.tomadaEm,
      motivo: motivo ?? this.motivo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remedioId.present) {
      map['remedio_id'] = Variable<int>(remedioId.value);
    }
    if (quantidade.present) {
      map['quantidade'] = Variable<double>(quantidade.value);
    }
    if (tomadaEm.present) {
      map['tomada_em'] = Variable<DateTime>(tomadaEm.value);
    }
    if (motivo.present) {
      map['motivo'] = Variable<String>(motivo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DosesExtrasCompanion(')
          ..write('id: $id, ')
          ..write('remedioId: $remedioId, ')
          ..write('quantidade: $quantidade, ')
          ..write('tomadaEm: $tomadaEm, ')
          ..write('motivo: $motivo')
          ..write(')'))
        .toString();
  }
}

class $AjustesEstoqueTable extends AjustesEstoque
    with TableInfo<$AjustesEstoqueTable, AjustesEstoqueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AjustesEstoqueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _remedioIdMeta = const VerificationMeta(
    'remedioId',
  );
  @override
  late final GeneratedColumn<int> remedioId = GeneratedColumn<int>(
    'remedio_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES remedios (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _diferencaMeta = const VerificationMeta(
    'diferenca',
  );
  @override
  late final GeneratedColumn<double> diferenca = GeneratedColumn<double>(
    'diferenca',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<DateTime> data = GeneratedColumn<DateTime>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, remedioId, diferenca, data];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ajustes_estoque';
  @override
  VerificationContext validateIntegrity(
    Insertable<AjustesEstoqueData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remedio_id')) {
      context.handle(
        _remedioIdMeta,
        remedioId.isAcceptableOrUnknown(data['remedio_id']!, _remedioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_remedioIdMeta);
    }
    if (data.containsKey('diferenca')) {
      context.handle(
        _diferencaMeta,
        diferenca.isAcceptableOrUnknown(data['diferenca']!, _diferencaMeta),
      );
    } else if (isInserting) {
      context.missing(_diferencaMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AjustesEstoqueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AjustesEstoqueData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remedioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remedio_id'],
      )!,
      diferenca: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}diferenca'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}data'],
      )!,
    );
  }

  @override
  $AjustesEstoqueTable createAlias(String alias) {
    return $AjustesEstoqueTable(attachedDatabase, alias);
  }
}

class AjustesEstoqueData extends DataClass
    implements Insertable<AjustesEstoqueData> {
  final int id;
  final int remedioId;
  final double diferenca;
  final DateTime data;
  const AjustesEstoqueData({
    required this.id,
    required this.remedioId,
    required this.diferenca,
    required this.data,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['remedio_id'] = Variable<int>(remedioId);
    map['diferenca'] = Variable<double>(diferenca);
    map['data'] = Variable<DateTime>(data);
    return map;
  }

  AjustesEstoqueCompanion toCompanion(bool nullToAbsent) {
    return AjustesEstoqueCompanion(
      id: Value(id),
      remedioId: Value(remedioId),
      diferenca: Value(diferenca),
      data: Value(data),
    );
  }

  factory AjustesEstoqueData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AjustesEstoqueData(
      id: serializer.fromJson<int>(json['id']),
      remedioId: serializer.fromJson<int>(json['remedioId']),
      diferenca: serializer.fromJson<double>(json['diferenca']),
      data: serializer.fromJson<DateTime>(json['data']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remedioId': serializer.toJson<int>(remedioId),
      'diferenca': serializer.toJson<double>(diferenca),
      'data': serializer.toJson<DateTime>(data),
    };
  }

  AjustesEstoqueData copyWith({
    int? id,
    int? remedioId,
    double? diferenca,
    DateTime? data,
  }) => AjustesEstoqueData(
    id: id ?? this.id,
    remedioId: remedioId ?? this.remedioId,
    diferenca: diferenca ?? this.diferenca,
    data: data ?? this.data,
  );
  AjustesEstoqueData copyWithCompanion(AjustesEstoqueCompanion data) {
    return AjustesEstoqueData(
      id: data.id.present ? data.id.value : this.id,
      remedioId: data.remedioId.present ? data.remedioId.value : this.remedioId,
      diferenca: data.diferenca.present ? data.diferenca.value : this.diferenca,
      data: data.data.present ? data.data.value : this.data,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AjustesEstoqueData(')
          ..write('id: $id, ')
          ..write('remedioId: $remedioId, ')
          ..write('diferenca: $diferenca, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, remedioId, diferenca, data);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AjustesEstoqueData &&
          other.id == this.id &&
          other.remedioId == this.remedioId &&
          other.diferenca == this.diferenca &&
          other.data == this.data);
}

class AjustesEstoqueCompanion extends UpdateCompanion<AjustesEstoqueData> {
  final Value<int> id;
  final Value<int> remedioId;
  final Value<double> diferenca;
  final Value<DateTime> data;
  const AjustesEstoqueCompanion({
    this.id = const Value.absent(),
    this.remedioId = const Value.absent(),
    this.diferenca = const Value.absent(),
    this.data = const Value.absent(),
  });
  AjustesEstoqueCompanion.insert({
    this.id = const Value.absent(),
    required int remedioId,
    required double diferenca,
    required DateTime data,
  }) : remedioId = Value(remedioId),
       diferenca = Value(diferenca),
       data = Value(data);
  static Insertable<AjustesEstoqueData> custom({
    Expression<int>? id,
    Expression<int>? remedioId,
    Expression<double>? diferenca,
    Expression<DateTime>? data,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remedioId != null) 'remedio_id': remedioId,
      if (diferenca != null) 'diferenca': diferenca,
      if (data != null) 'data': data,
    });
  }

  AjustesEstoqueCompanion copyWith({
    Value<int>? id,
    Value<int>? remedioId,
    Value<double>? diferenca,
    Value<DateTime>? data,
  }) {
    return AjustesEstoqueCompanion(
      id: id ?? this.id,
      remedioId: remedioId ?? this.remedioId,
      diferenca: diferenca ?? this.diferenca,
      data: data ?? this.data,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remedioId.present) {
      map['remedio_id'] = Variable<int>(remedioId.value);
    }
    if (diferenca.present) {
      map['diferenca'] = Variable<double>(diferenca.value);
    }
    if (data.present) {
      map['data'] = Variable<DateTime>(data.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AjustesEstoqueCompanion(')
          ..write('id: $id, ')
          ..write('remedioId: $remedioId, ')
          ..write('diferenca: $diferenca, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }
}

class $PreferenciasTable extends Preferencias
    with TableInfo<$PreferenciasTable, Preferencia> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreferenciasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _diasAvisoRecompraMeta = const VerificationMeta(
    'diasAvisoRecompra',
  );
  @override
  late final GeneratedColumn<int> diasAvisoRecompra = GeneratedColumn<int>(
    'dias_aviso_recompra',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(7),
  );
  static const VerificationMeta _notificarDosesMeta = const VerificationMeta(
    'notificarDoses',
  );
  @override
  late final GeneratedColumn<bool> notificarDoses = GeneratedColumn<bool>(
    'notificar_doses',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notificar_doses" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _alertaSobreAppsMeta = const VerificationMeta(
    'alertaSobreApps',
  );
  @override
  late final GeneratedColumn<bool> alertaSobreApps = GeneratedColumn<bool>(
    'alerta_sobre_apps',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("alerta_sobre_apps" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _ultimoBackupMeta = const VerificationMeta(
    'ultimoBackup',
  );
  @override
  late final GeneratedColumn<DateTime> ultimoBackup = GeneratedColumn<DateTime>(
    'ultimo_backup',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    diasAvisoRecompra,
    notificarDoses,
    alertaSobreApps,
    ultimoBackup,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'preferencias';
  @override
  VerificationContext validateIntegrity(
    Insertable<Preferencia> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('dias_aviso_recompra')) {
      context.handle(
        _diasAvisoRecompraMeta,
        diasAvisoRecompra.isAcceptableOrUnknown(
          data['dias_aviso_recompra']!,
          _diasAvisoRecompraMeta,
        ),
      );
    }
    if (data.containsKey('notificar_doses')) {
      context.handle(
        _notificarDosesMeta,
        notificarDoses.isAcceptableOrUnknown(
          data['notificar_doses']!,
          _notificarDosesMeta,
        ),
      );
    }
    if (data.containsKey('alerta_sobre_apps')) {
      context.handle(
        _alertaSobreAppsMeta,
        alertaSobreApps.isAcceptableOrUnknown(
          data['alerta_sobre_apps']!,
          _alertaSobreAppsMeta,
        ),
      );
    }
    if (data.containsKey('ultimo_backup')) {
      context.handle(
        _ultimoBackupMeta,
        ultimoBackup.isAcceptableOrUnknown(
          data['ultimo_backup']!,
          _ultimoBackupMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Preferencia map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Preferencia(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      diasAvisoRecompra: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dias_aviso_recompra'],
      )!,
      notificarDoses: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notificar_doses'],
      )!,
      alertaSobreApps: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}alerta_sobre_apps'],
      )!,
      ultimoBackup: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ultimo_backup'],
      ),
    );
  }

  @override
  $PreferenciasTable createAlias(String alias) {
    return $PreferenciasTable(attachedDatabase, alias);
  }
}

class Preferencia extends DataClass implements Insertable<Preferencia> {
  final int id;
  final int diasAvisoRecompra;
  final bool notificarDoses;
  final bool alertaSobreApps;
  final DateTime? ultimoBackup;
  const Preferencia({
    required this.id,
    required this.diasAvisoRecompra,
    required this.notificarDoses,
    required this.alertaSobreApps,
    this.ultimoBackup,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['dias_aviso_recompra'] = Variable<int>(diasAvisoRecompra);
    map['notificar_doses'] = Variable<bool>(notificarDoses);
    map['alerta_sobre_apps'] = Variable<bool>(alertaSobreApps);
    if (!nullToAbsent || ultimoBackup != null) {
      map['ultimo_backup'] = Variable<DateTime>(ultimoBackup);
    }
    return map;
  }

  PreferenciasCompanion toCompanion(bool nullToAbsent) {
    return PreferenciasCompanion(
      id: Value(id),
      diasAvisoRecompra: Value(diasAvisoRecompra),
      notificarDoses: Value(notificarDoses),
      alertaSobreApps: Value(alertaSobreApps),
      ultimoBackup: ultimoBackup == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimoBackup),
    );
  }

  factory Preferencia.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Preferencia(
      id: serializer.fromJson<int>(json['id']),
      diasAvisoRecompra: serializer.fromJson<int>(json['diasAvisoRecompra']),
      notificarDoses: serializer.fromJson<bool>(json['notificarDoses']),
      alertaSobreApps: serializer.fromJson<bool>(json['alertaSobreApps']),
      ultimoBackup: serializer.fromJson<DateTime?>(json['ultimoBackup']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'diasAvisoRecompra': serializer.toJson<int>(diasAvisoRecompra),
      'notificarDoses': serializer.toJson<bool>(notificarDoses),
      'alertaSobreApps': serializer.toJson<bool>(alertaSobreApps),
      'ultimoBackup': serializer.toJson<DateTime?>(ultimoBackup),
    };
  }

  Preferencia copyWith({
    int? id,
    int? diasAvisoRecompra,
    bool? notificarDoses,
    bool? alertaSobreApps,
    Value<DateTime?> ultimoBackup = const Value.absent(),
  }) => Preferencia(
    id: id ?? this.id,
    diasAvisoRecompra: diasAvisoRecompra ?? this.diasAvisoRecompra,
    notificarDoses: notificarDoses ?? this.notificarDoses,
    alertaSobreApps: alertaSobreApps ?? this.alertaSobreApps,
    ultimoBackup: ultimoBackup.present ? ultimoBackup.value : this.ultimoBackup,
  );
  Preferencia copyWithCompanion(PreferenciasCompanion data) {
    return Preferencia(
      id: data.id.present ? data.id.value : this.id,
      diasAvisoRecompra: data.diasAvisoRecompra.present
          ? data.diasAvisoRecompra.value
          : this.diasAvisoRecompra,
      notificarDoses: data.notificarDoses.present
          ? data.notificarDoses.value
          : this.notificarDoses,
      alertaSobreApps: data.alertaSobreApps.present
          ? data.alertaSobreApps.value
          : this.alertaSobreApps,
      ultimoBackup: data.ultimoBackup.present
          ? data.ultimoBackup.value
          : this.ultimoBackup,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Preferencia(')
          ..write('id: $id, ')
          ..write('diasAvisoRecompra: $diasAvisoRecompra, ')
          ..write('notificarDoses: $notificarDoses, ')
          ..write('alertaSobreApps: $alertaSobreApps, ')
          ..write('ultimoBackup: $ultimoBackup')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    diasAvisoRecompra,
    notificarDoses,
    alertaSobreApps,
    ultimoBackup,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Preferencia &&
          other.id == this.id &&
          other.diasAvisoRecompra == this.diasAvisoRecompra &&
          other.notificarDoses == this.notificarDoses &&
          other.alertaSobreApps == this.alertaSobreApps &&
          other.ultimoBackup == this.ultimoBackup);
}

class PreferenciasCompanion extends UpdateCompanion<Preferencia> {
  final Value<int> id;
  final Value<int> diasAvisoRecompra;
  final Value<bool> notificarDoses;
  final Value<bool> alertaSobreApps;
  final Value<DateTime?> ultimoBackup;
  const PreferenciasCompanion({
    this.id = const Value.absent(),
    this.diasAvisoRecompra = const Value.absent(),
    this.notificarDoses = const Value.absent(),
    this.alertaSobreApps = const Value.absent(),
    this.ultimoBackup = const Value.absent(),
  });
  PreferenciasCompanion.insert({
    this.id = const Value.absent(),
    this.diasAvisoRecompra = const Value.absent(),
    this.notificarDoses = const Value.absent(),
    this.alertaSobreApps = const Value.absent(),
    this.ultimoBackup = const Value.absent(),
  });
  static Insertable<Preferencia> custom({
    Expression<int>? id,
    Expression<int>? diasAvisoRecompra,
    Expression<bool>? notificarDoses,
    Expression<bool>? alertaSobreApps,
    Expression<DateTime>? ultimoBackup,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (diasAvisoRecompra != null) 'dias_aviso_recompra': diasAvisoRecompra,
      if (notificarDoses != null) 'notificar_doses': notificarDoses,
      if (alertaSobreApps != null) 'alerta_sobre_apps': alertaSobreApps,
      if (ultimoBackup != null) 'ultimo_backup': ultimoBackup,
    });
  }

  PreferenciasCompanion copyWith({
    Value<int>? id,
    Value<int>? diasAvisoRecompra,
    Value<bool>? notificarDoses,
    Value<bool>? alertaSobreApps,
    Value<DateTime?>? ultimoBackup,
  }) {
    return PreferenciasCompanion(
      id: id ?? this.id,
      diasAvisoRecompra: diasAvisoRecompra ?? this.diasAvisoRecompra,
      notificarDoses: notificarDoses ?? this.notificarDoses,
      alertaSobreApps: alertaSobreApps ?? this.alertaSobreApps,
      ultimoBackup: ultimoBackup ?? this.ultimoBackup,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (diasAvisoRecompra.present) {
      map['dias_aviso_recompra'] = Variable<int>(diasAvisoRecompra.value);
    }
    if (notificarDoses.present) {
      map['notificar_doses'] = Variable<bool>(notificarDoses.value);
    }
    if (alertaSobreApps.present) {
      map['alerta_sobre_apps'] = Variable<bool>(alertaSobreApps.value);
    }
    if (ultimoBackup.present) {
      map['ultimo_backup'] = Variable<DateTime>(ultimoBackup.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreferenciasCompanion(')
          ..write('id: $id, ')
          ..write('diasAvisoRecompra: $diasAvisoRecompra, ')
          ..write('notificarDoses: $notificarDoses, ')
          ..write('alertaSobreApps: $alertaSobreApps, ')
          ..write('ultimoBackup: $ultimoBackup')
          ..write(')'))
        .toString();
  }
}

class $AdiamentosTable extends Adiamentos
    with TableInfo<$AdiamentosTable, Adiamento> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdiamentosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _horarioIdMeta = const VerificationMeta(
    'horarioId',
  );
  @override
  late final GeneratedColumn<int> horarioId = GeneratedColumn<int>(
    'horario_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES horarios (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _previstaParaMeta = const VerificationMeta(
    'previstaPara',
  );
  @override
  late final GeneratedColumn<DateTime> previstaPara = GeneratedColumn<DateTime>(
    'prevista_para',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vezesMeta = const VerificationMeta('vezes');
  @override
  late final GeneratedColumn<int> vezes = GeneratedColumn<int>(
    'vezes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ateMeta = const VerificationMeta('ate');
  @override
  late final GeneratedColumn<DateTime> ate = GeneratedColumn<DateTime>(
    'ate',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    horarioId,
    previstaPara,
    vezes,
    ate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'adiamentos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Adiamento> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('horario_id')) {
      context.handle(
        _horarioIdMeta,
        horarioId.isAcceptableOrUnknown(data['horario_id']!, _horarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_horarioIdMeta);
    }
    if (data.containsKey('prevista_para')) {
      context.handle(
        _previstaParaMeta,
        previstaPara.isAcceptableOrUnknown(
          data['prevista_para']!,
          _previstaParaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_previstaParaMeta);
    }
    if (data.containsKey('vezes')) {
      context.handle(
        _vezesMeta,
        vezes.isAcceptableOrUnknown(data['vezes']!, _vezesMeta),
      );
    } else if (isInserting) {
      context.missing(_vezesMeta);
    }
    if (data.containsKey('ate')) {
      context.handle(
        _ateMeta,
        ate.isAcceptableOrUnknown(data['ate']!, _ateMeta),
      );
    } else if (isInserting) {
      context.missing(_ateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {horarioId, previstaPara},
  ];
  @override
  Adiamento map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Adiamento(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      horarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}horario_id'],
      )!,
      previstaPara: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}prevista_para'],
      )!,
      vezes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vezes'],
      )!,
      ate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ate'],
      )!,
    );
  }

  @override
  $AdiamentosTable createAlias(String alias) {
    return $AdiamentosTable(attachedDatabase, alias);
  }
}

class Adiamento extends DataClass implements Insertable<Adiamento> {
  final int id;
  final int horarioId;
  final DateTime previstaPara;
  final int vezes;
  final DateTime ate;
  const Adiamento({
    required this.id,
    required this.horarioId,
    required this.previstaPara,
    required this.vezes,
    required this.ate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['horario_id'] = Variable<int>(horarioId);
    map['prevista_para'] = Variable<DateTime>(previstaPara);
    map['vezes'] = Variable<int>(vezes);
    map['ate'] = Variable<DateTime>(ate);
    return map;
  }

  AdiamentosCompanion toCompanion(bool nullToAbsent) {
    return AdiamentosCompanion(
      id: Value(id),
      horarioId: Value(horarioId),
      previstaPara: Value(previstaPara),
      vezes: Value(vezes),
      ate: Value(ate),
    );
  }

  factory Adiamento.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Adiamento(
      id: serializer.fromJson<int>(json['id']),
      horarioId: serializer.fromJson<int>(json['horarioId']),
      previstaPara: serializer.fromJson<DateTime>(json['previstaPara']),
      vezes: serializer.fromJson<int>(json['vezes']),
      ate: serializer.fromJson<DateTime>(json['ate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'horarioId': serializer.toJson<int>(horarioId),
      'previstaPara': serializer.toJson<DateTime>(previstaPara),
      'vezes': serializer.toJson<int>(vezes),
      'ate': serializer.toJson<DateTime>(ate),
    };
  }

  Adiamento copyWith({
    int? id,
    int? horarioId,
    DateTime? previstaPara,
    int? vezes,
    DateTime? ate,
  }) => Adiamento(
    id: id ?? this.id,
    horarioId: horarioId ?? this.horarioId,
    previstaPara: previstaPara ?? this.previstaPara,
    vezes: vezes ?? this.vezes,
    ate: ate ?? this.ate,
  );
  Adiamento copyWithCompanion(AdiamentosCompanion data) {
    return Adiamento(
      id: data.id.present ? data.id.value : this.id,
      horarioId: data.horarioId.present ? data.horarioId.value : this.horarioId,
      previstaPara: data.previstaPara.present
          ? data.previstaPara.value
          : this.previstaPara,
      vezes: data.vezes.present ? data.vezes.value : this.vezes,
      ate: data.ate.present ? data.ate.value : this.ate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Adiamento(')
          ..write('id: $id, ')
          ..write('horarioId: $horarioId, ')
          ..write('previstaPara: $previstaPara, ')
          ..write('vezes: $vezes, ')
          ..write('ate: $ate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, horarioId, previstaPara, vezes, ate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Adiamento &&
          other.id == this.id &&
          other.horarioId == this.horarioId &&
          other.previstaPara == this.previstaPara &&
          other.vezes == this.vezes &&
          other.ate == this.ate);
}

class AdiamentosCompanion extends UpdateCompanion<Adiamento> {
  final Value<int> id;
  final Value<int> horarioId;
  final Value<DateTime> previstaPara;
  final Value<int> vezes;
  final Value<DateTime> ate;
  const AdiamentosCompanion({
    this.id = const Value.absent(),
    this.horarioId = const Value.absent(),
    this.previstaPara = const Value.absent(),
    this.vezes = const Value.absent(),
    this.ate = const Value.absent(),
  });
  AdiamentosCompanion.insert({
    this.id = const Value.absent(),
    required int horarioId,
    required DateTime previstaPara,
    required int vezes,
    required DateTime ate,
  }) : horarioId = Value(horarioId),
       previstaPara = Value(previstaPara),
       vezes = Value(vezes),
       ate = Value(ate);
  static Insertable<Adiamento> custom({
    Expression<int>? id,
    Expression<int>? horarioId,
    Expression<DateTime>? previstaPara,
    Expression<int>? vezes,
    Expression<DateTime>? ate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (horarioId != null) 'horario_id': horarioId,
      if (previstaPara != null) 'prevista_para': previstaPara,
      if (vezes != null) 'vezes': vezes,
      if (ate != null) 'ate': ate,
    });
  }

  AdiamentosCompanion copyWith({
    Value<int>? id,
    Value<int>? horarioId,
    Value<DateTime>? previstaPara,
    Value<int>? vezes,
    Value<DateTime>? ate,
  }) {
    return AdiamentosCompanion(
      id: id ?? this.id,
      horarioId: horarioId ?? this.horarioId,
      previstaPara: previstaPara ?? this.previstaPara,
      vezes: vezes ?? this.vezes,
      ate: ate ?? this.ate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (horarioId.present) {
      map['horario_id'] = Variable<int>(horarioId.value);
    }
    if (previstaPara.present) {
      map['prevista_para'] = Variable<DateTime>(previstaPara.value);
    }
    if (vezes.present) {
      map['vezes'] = Variable<int>(vezes.value);
    }
    if (ate.present) {
      map['ate'] = Variable<DateTime>(ate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdiamentosCompanion(')
          ..write('id: $id, ')
          ..write('horarioId: $horarioId, ')
          ..write('previstaPara: $previstaPara, ')
          ..write('vezes: $vezes, ')
          ..write('ate: $ate')
          ..write(')'))
        .toString();
  }
}

class $ViagensTable extends Viagens with TableInfo<$ViagensTable, Viagem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ViagensTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _destinoMeta = const VerificationMeta(
    'destino',
  );
  @override
  late final GeneratedColumn<String> destino = GeneratedColumn<String>(
    'destino',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idaMeta = const VerificationMeta('ida');
  @override
  late final GeneratedColumn<DateTime> ida = GeneratedColumn<DateTime>(
    'ida',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _voltaMeta = const VerificationMeta('volta');
  @override
  late final GeneratedColumn<DateTime> volta = GeneratedColumn<DateTime>(
    'volta',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anotacoesMeta = const VerificationMeta(
    'anotacoes',
  );
  @override
  late final GeneratedColumn<String> anotacoes = GeneratedColumn<String>(
    'anotacoes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conferidaEmMeta = const VerificationMeta(
    'conferidaEm',
  );
  @override
  late final GeneratedColumn<DateTime> conferidaEm = GeneratedColumn<DateTime>(
    'conferida_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lembrarDepoisMeta = const VerificationMeta(
    'lembrarDepois',
  );
  @override
  late final GeneratedColumn<DateTime> lembrarDepois =
      GeneratedColumn<DateTime>(
        'lembrar_depois',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    destino,
    ida,
    volta,
    anotacoes,
    conferidaEm,
    lembrarDepois,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'viagens';
  @override
  VerificationContext validateIntegrity(
    Insertable<Viagem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('destino')) {
      context.handle(
        _destinoMeta,
        destino.isAcceptableOrUnknown(data['destino']!, _destinoMeta),
      );
    }
    if (data.containsKey('ida')) {
      context.handle(
        _idaMeta,
        ida.isAcceptableOrUnknown(data['ida']!, _idaMeta),
      );
    } else if (isInserting) {
      context.missing(_idaMeta);
    }
    if (data.containsKey('volta')) {
      context.handle(
        _voltaMeta,
        volta.isAcceptableOrUnknown(data['volta']!, _voltaMeta),
      );
    } else if (isInserting) {
      context.missing(_voltaMeta);
    }
    if (data.containsKey('anotacoes')) {
      context.handle(
        _anotacoesMeta,
        anotacoes.isAcceptableOrUnknown(data['anotacoes']!, _anotacoesMeta),
      );
    }
    if (data.containsKey('conferida_em')) {
      context.handle(
        _conferidaEmMeta,
        conferidaEm.isAcceptableOrUnknown(
          data['conferida_em']!,
          _conferidaEmMeta,
        ),
      );
    }
    if (data.containsKey('lembrar_depois')) {
      context.handle(
        _lembrarDepoisMeta,
        lembrarDepois.isAcceptableOrUnknown(
          data['lembrar_depois']!,
          _lembrarDepoisMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Viagem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Viagem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      destino: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destino'],
      ),
      ida: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ida'],
      )!,
      volta: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}volta'],
      )!,
      anotacoes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anotacoes'],
      ),
      conferidaEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}conferida_em'],
      ),
      lembrarDepois: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}lembrar_depois'],
      ),
    );
  }

  @override
  $ViagensTable createAlias(String alias) {
    return $ViagensTable(attachedDatabase, alias);
  }
}

class Viagem extends DataClass implements Insertable<Viagem> {
  final int id;
  final String? destino;
  final DateTime ida;
  final DateTime volta;
  final String? anotacoes;
  final DateTime? conferidaEm;
  final DateTime? lembrarDepois;
  const Viagem({
    required this.id,
    this.destino,
    required this.ida,
    required this.volta,
    this.anotacoes,
    this.conferidaEm,
    this.lembrarDepois,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || destino != null) {
      map['destino'] = Variable<String>(destino);
    }
    map['ida'] = Variable<DateTime>(ida);
    map['volta'] = Variable<DateTime>(volta);
    if (!nullToAbsent || anotacoes != null) {
      map['anotacoes'] = Variable<String>(anotacoes);
    }
    if (!nullToAbsent || conferidaEm != null) {
      map['conferida_em'] = Variable<DateTime>(conferidaEm);
    }
    if (!nullToAbsent || lembrarDepois != null) {
      map['lembrar_depois'] = Variable<DateTime>(lembrarDepois);
    }
    return map;
  }

  ViagensCompanion toCompanion(bool nullToAbsent) {
    return ViagensCompanion(
      id: Value(id),
      destino: destino == null && nullToAbsent
          ? const Value.absent()
          : Value(destino),
      ida: Value(ida),
      volta: Value(volta),
      anotacoes: anotacoes == null && nullToAbsent
          ? const Value.absent()
          : Value(anotacoes),
      conferidaEm: conferidaEm == null && nullToAbsent
          ? const Value.absent()
          : Value(conferidaEm),
      lembrarDepois: lembrarDepois == null && nullToAbsent
          ? const Value.absent()
          : Value(lembrarDepois),
    );
  }

  factory Viagem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Viagem(
      id: serializer.fromJson<int>(json['id']),
      destino: serializer.fromJson<String?>(json['destino']),
      ida: serializer.fromJson<DateTime>(json['ida']),
      volta: serializer.fromJson<DateTime>(json['volta']),
      anotacoes: serializer.fromJson<String?>(json['anotacoes']),
      conferidaEm: serializer.fromJson<DateTime?>(json['conferidaEm']),
      lembrarDepois: serializer.fromJson<DateTime?>(json['lembrarDepois']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'destino': serializer.toJson<String?>(destino),
      'ida': serializer.toJson<DateTime>(ida),
      'volta': serializer.toJson<DateTime>(volta),
      'anotacoes': serializer.toJson<String?>(anotacoes),
      'conferidaEm': serializer.toJson<DateTime?>(conferidaEm),
      'lembrarDepois': serializer.toJson<DateTime?>(lembrarDepois),
    };
  }

  Viagem copyWith({
    int? id,
    Value<String?> destino = const Value.absent(),
    DateTime? ida,
    DateTime? volta,
    Value<String?> anotacoes = const Value.absent(),
    Value<DateTime?> conferidaEm = const Value.absent(),
    Value<DateTime?> lembrarDepois = const Value.absent(),
  }) => Viagem(
    id: id ?? this.id,
    destino: destino.present ? destino.value : this.destino,
    ida: ida ?? this.ida,
    volta: volta ?? this.volta,
    anotacoes: anotacoes.present ? anotacoes.value : this.anotacoes,
    conferidaEm: conferidaEm.present ? conferidaEm.value : this.conferidaEm,
    lembrarDepois: lembrarDepois.present
        ? lembrarDepois.value
        : this.lembrarDepois,
  );
  Viagem copyWithCompanion(ViagensCompanion data) {
    return Viagem(
      id: data.id.present ? data.id.value : this.id,
      destino: data.destino.present ? data.destino.value : this.destino,
      ida: data.ida.present ? data.ida.value : this.ida,
      volta: data.volta.present ? data.volta.value : this.volta,
      anotacoes: data.anotacoes.present ? data.anotacoes.value : this.anotacoes,
      conferidaEm: data.conferidaEm.present
          ? data.conferidaEm.value
          : this.conferidaEm,
      lembrarDepois: data.lembrarDepois.present
          ? data.lembrarDepois.value
          : this.lembrarDepois,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Viagem(')
          ..write('id: $id, ')
          ..write('destino: $destino, ')
          ..write('ida: $ida, ')
          ..write('volta: $volta, ')
          ..write('anotacoes: $anotacoes, ')
          ..write('conferidaEm: $conferidaEm, ')
          ..write('lembrarDepois: $lembrarDepois')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    destino,
    ida,
    volta,
    anotacoes,
    conferidaEm,
    lembrarDepois,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Viagem &&
          other.id == this.id &&
          other.destino == this.destino &&
          other.ida == this.ida &&
          other.volta == this.volta &&
          other.anotacoes == this.anotacoes &&
          other.conferidaEm == this.conferidaEm &&
          other.lembrarDepois == this.lembrarDepois);
}

class ViagensCompanion extends UpdateCompanion<Viagem> {
  final Value<int> id;
  final Value<String?> destino;
  final Value<DateTime> ida;
  final Value<DateTime> volta;
  final Value<String?> anotacoes;
  final Value<DateTime?> conferidaEm;
  final Value<DateTime?> lembrarDepois;
  const ViagensCompanion({
    this.id = const Value.absent(),
    this.destino = const Value.absent(),
    this.ida = const Value.absent(),
    this.volta = const Value.absent(),
    this.anotacoes = const Value.absent(),
    this.conferidaEm = const Value.absent(),
    this.lembrarDepois = const Value.absent(),
  });
  ViagensCompanion.insert({
    this.id = const Value.absent(),
    this.destino = const Value.absent(),
    required DateTime ida,
    required DateTime volta,
    this.anotacoes = const Value.absent(),
    this.conferidaEm = const Value.absent(),
    this.lembrarDepois = const Value.absent(),
  }) : ida = Value(ida),
       volta = Value(volta);
  static Insertable<Viagem> custom({
    Expression<int>? id,
    Expression<String>? destino,
    Expression<DateTime>? ida,
    Expression<DateTime>? volta,
    Expression<String>? anotacoes,
    Expression<DateTime>? conferidaEm,
    Expression<DateTime>? lembrarDepois,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (destino != null) 'destino': destino,
      if (ida != null) 'ida': ida,
      if (volta != null) 'volta': volta,
      if (anotacoes != null) 'anotacoes': anotacoes,
      if (conferidaEm != null) 'conferida_em': conferidaEm,
      if (lembrarDepois != null) 'lembrar_depois': lembrarDepois,
    });
  }

  ViagensCompanion copyWith({
    Value<int>? id,
    Value<String?>? destino,
    Value<DateTime>? ida,
    Value<DateTime>? volta,
    Value<String?>? anotacoes,
    Value<DateTime?>? conferidaEm,
    Value<DateTime?>? lembrarDepois,
  }) {
    return ViagensCompanion(
      id: id ?? this.id,
      destino: destino ?? this.destino,
      ida: ida ?? this.ida,
      volta: volta ?? this.volta,
      anotacoes: anotacoes ?? this.anotacoes,
      conferidaEm: conferidaEm ?? this.conferidaEm,
      lembrarDepois: lembrarDepois ?? this.lembrarDepois,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (destino.present) {
      map['destino'] = Variable<String>(destino.value);
    }
    if (ida.present) {
      map['ida'] = Variable<DateTime>(ida.value);
    }
    if (volta.present) {
      map['volta'] = Variable<DateTime>(volta.value);
    }
    if (anotacoes.present) {
      map['anotacoes'] = Variable<String>(anotacoes.value);
    }
    if (conferidaEm.present) {
      map['conferida_em'] = Variable<DateTime>(conferidaEm.value);
    }
    if (lembrarDepois.present) {
      map['lembrar_depois'] = Variable<DateTime>(lembrarDepois.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ViagensCompanion(')
          ..write('id: $id, ')
          ..write('destino: $destino, ')
          ..write('ida: $ida, ')
          ..write('volta: $volta, ')
          ..write('anotacoes: $anotacoes, ')
          ..write('conferidaEm: $conferidaEm, ')
          ..write('lembrarDepois: $lembrarDepois')
          ..write(')'))
        .toString();
  }
}

class $MalasTable extends Malas with TableInfo<$MalasTable, Mala> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MalasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _viagemIdMeta = const VerificationMeta(
    'viagemId',
  );
  @override
  late final GeneratedColumn<int> viagemId = GeneratedColumn<int>(
    'viagem_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES viagens (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _remedioIdMeta = const VerificationMeta(
    'remedioId',
  );
  @override
  late final GeneratedColumn<int> remedioId = GeneratedColumn<int>(
    'remedio_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES remedios (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _naMalaMeta = const VerificationMeta('naMala');
  @override
  late final GeneratedColumn<bool> naMala = GeneratedColumn<bool>(
    'na_mala',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("na_mala" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [viagemId, remedioId, naMala];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'malas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Mala> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('viagem_id')) {
      context.handle(
        _viagemIdMeta,
        viagemId.isAcceptableOrUnknown(data['viagem_id']!, _viagemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_viagemIdMeta);
    }
    if (data.containsKey('remedio_id')) {
      context.handle(
        _remedioIdMeta,
        remedioId.isAcceptableOrUnknown(data['remedio_id']!, _remedioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_remedioIdMeta);
    }
    if (data.containsKey('na_mala')) {
      context.handle(
        _naMalaMeta,
        naMala.isAcceptableOrUnknown(data['na_mala']!, _naMalaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {viagemId, remedioId};
  @override
  Mala map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Mala(
      viagemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}viagem_id'],
      )!,
      remedioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remedio_id'],
      )!,
      naMala: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}na_mala'],
      )!,
    );
  }

  @override
  $MalasTable createAlias(String alias) {
    return $MalasTable(attachedDatabase, alias);
  }
}

class Mala extends DataClass implements Insertable<Mala> {
  final int viagemId;
  final int remedioId;
  final bool naMala;
  const Mala({
    required this.viagemId,
    required this.remedioId,
    required this.naMala,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['viagem_id'] = Variable<int>(viagemId);
    map['remedio_id'] = Variable<int>(remedioId);
    map['na_mala'] = Variable<bool>(naMala);
    return map;
  }

  MalasCompanion toCompanion(bool nullToAbsent) {
    return MalasCompanion(
      viagemId: Value(viagemId),
      remedioId: Value(remedioId),
      naMala: Value(naMala),
    );
  }

  factory Mala.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Mala(
      viagemId: serializer.fromJson<int>(json['viagemId']),
      remedioId: serializer.fromJson<int>(json['remedioId']),
      naMala: serializer.fromJson<bool>(json['naMala']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'viagemId': serializer.toJson<int>(viagemId),
      'remedioId': serializer.toJson<int>(remedioId),
      'naMala': serializer.toJson<bool>(naMala),
    };
  }

  Mala copyWith({int? viagemId, int? remedioId, bool? naMala}) => Mala(
    viagemId: viagemId ?? this.viagemId,
    remedioId: remedioId ?? this.remedioId,
    naMala: naMala ?? this.naMala,
  );
  Mala copyWithCompanion(MalasCompanion data) {
    return Mala(
      viagemId: data.viagemId.present ? data.viagemId.value : this.viagemId,
      remedioId: data.remedioId.present ? data.remedioId.value : this.remedioId,
      naMala: data.naMala.present ? data.naMala.value : this.naMala,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Mala(')
          ..write('viagemId: $viagemId, ')
          ..write('remedioId: $remedioId, ')
          ..write('naMala: $naMala')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(viagemId, remedioId, naMala);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Mala &&
          other.viagemId == this.viagemId &&
          other.remedioId == this.remedioId &&
          other.naMala == this.naMala);
}

class MalasCompanion extends UpdateCompanion<Mala> {
  final Value<int> viagemId;
  final Value<int> remedioId;
  final Value<bool> naMala;
  final Value<int> rowid;
  const MalasCompanion({
    this.viagemId = const Value.absent(),
    this.remedioId = const Value.absent(),
    this.naMala = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MalasCompanion.insert({
    required int viagemId,
    required int remedioId,
    this.naMala = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : viagemId = Value(viagemId),
       remedioId = Value(remedioId);
  static Insertable<Mala> custom({
    Expression<int>? viagemId,
    Expression<int>? remedioId,
    Expression<bool>? naMala,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (viagemId != null) 'viagem_id': viagemId,
      if (remedioId != null) 'remedio_id': remedioId,
      if (naMala != null) 'na_mala': naMala,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MalasCompanion copyWith({
    Value<int>? viagemId,
    Value<int>? remedioId,
    Value<bool>? naMala,
    Value<int>? rowid,
  }) {
    return MalasCompanion(
      viagemId: viagemId ?? this.viagemId,
      remedioId: remedioId ?? this.remedioId,
      naMala: naMala ?? this.naMala,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (viagemId.present) {
      map['viagem_id'] = Variable<int>(viagemId.value);
    }
    if (remedioId.present) {
      map['remedio_id'] = Variable<int>(remedioId.value);
    }
    if (naMala.present) {
      map['na_mala'] = Variable<bool>(naMala.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MalasCompanion(')
          ..write('viagemId: $viagemId, ')
          ..write('remedioId: $remedioId, ')
          ..write('naMala: $naMala, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$Banco extends GeneratedDatabase {
  _$Banco(QueryExecutor e) : super(e);
  $BancoManager get managers => $BancoManager(this);
  late final $RemediosTable remedios = $RemediosTable(this);
  late final $ComprasTable compras = $ComprasTable(this);
  late final $HorariosTable horarios = $HorariosTable(this);
  late final $DosesTable doses = $DosesTable(this);
  late final $DosesExtrasTable dosesExtras = $DosesExtrasTable(this);
  late final $AjustesEstoqueTable ajustesEstoque = $AjustesEstoqueTable(this);
  late final $PreferenciasTable preferencias = $PreferenciasTable(this);
  late final $AdiamentosTable adiamentos = $AdiamentosTable(this);
  late final $ViagensTable viagens = $ViagensTable(this);
  late final $MalasTable malas = $MalasTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    remedios,
    compras,
    horarios,
    doses,
    dosesExtras,
    ajustesEstoque,
    preferencias,
    adiamentos,
    viagens,
    malas,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'remedios',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('compras', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'remedios',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('horarios', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'horarios',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('doses', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'remedios',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('doses_extras', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'remedios',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('ajustes_estoque', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'horarios',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('adiamentos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'viagens',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('malas', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'remedios',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('malas', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$RemediosTableCreateCompanionBuilder = RemediosCompanion Function({
  Value<int> id,
  required String nome,
  Value<String?> dosagem,
  Value<String> tipo,
  Value<bool> podePartir,
  Value<int> gotasPorMl,
  Value<bool> seNecessario,
  Value<double> doseSeNecessario,
  Value<int?> intervaloMinHoras,
  Value<int?> maxPorDia,
  Value<String?> codigoBarras,
  Value<String?> fotoPath,
});
typedef $$RemediosTableUpdateCompanionBuilder = RemediosCompanion Function({
  Value<int> id,
  Value<String> nome,
  Value<String?> dosagem,
  Value<String> tipo,
  Value<bool> podePartir,
  Value<int> gotasPorMl,
  Value<bool> seNecessario,
  Value<double> doseSeNecessario,
  Value<int?> intervaloMinHoras,
  Value<int?> maxPorDia,
  Value<String?> codigoBarras,
  Value<String?> fotoPath,
});

final class $$RemediosTableReferences
    extends BaseReferences<_$Banco, $RemediosTable, Remedio> {
  $$RemediosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ComprasTable, List<Compra>> _comprasRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.compras,
    aliasName: 'remedios__id__compras__remedio_id',
  );

  $$ComprasTableProcessedTableManager get comprasRefs {
    final manager = $$ComprasTableTableManager(
      $_db,
      $_db.compras,
    ).filter((f) => f.remedioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_comprasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$HorariosTable, List<Horario>> _horariosRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.horarios,
    aliasName: 'remedios__id__horarios__remedio_id',
  );

  $$HorariosTableProcessedTableManager get horariosRefs {
    final manager = $$HorariosTableTableManager(
      $_db,
      $_db.horarios,
    ).filter((f) => f.remedioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_horariosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DosesExtrasTable, List<DosesExtra>>
  _dosesExtrasRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.dosesExtras,
    aliasName: 'remedios__id__doses_extras__remedio_id',
  );

  $$DosesExtrasTableProcessedTableManager get dosesExtrasRefs {
    final manager = $$DosesExtrasTableTableManager(
      $_db,
      $_db.dosesExtras,
    ).filter((f) => f.remedioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_dosesExtrasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AjustesEstoqueTable, List<AjustesEstoqueData>>
  _ajustesEstoqueRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.ajustesEstoque,
    aliasName: 'remedios__id__ajustes_estoque__remedio_id',
  );

  $$AjustesEstoqueTableProcessedTableManager get ajustesEstoqueRefs {
    final manager = $$AjustesEstoqueTableTableManager(
      $_db,
      $_db.ajustesEstoque,
    ).filter((f) => f.remedioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ajustesEstoqueRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MalasTable, List<Mala>> _malasRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.malas,
    aliasName: 'remedios__id__malas__remedio_id',
  );

  $$MalasTableProcessedTableManager get malasRefs {
    final manager = $$MalasTableTableManager(
      $_db,
      $_db.malas,
    ).filter((f) => f.remedioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_malasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RemediosTableFilterComposer extends Composer<_$Banco, $RemediosTable> {
  $$RemediosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dosagem => $composableBuilder(
    column: $table.dosagem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get podePartir => $composableBuilder(
    column: $table.podePartir,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gotasPorMl => $composableBuilder(
    column: $table.gotasPorMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get seNecessario => $composableBuilder(
    column: $table.seNecessario,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get doseSeNecessario => $composableBuilder(
    column: $table.doseSeNecessario,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervaloMinHoras => $composableBuilder(
    column: $table.intervaloMinHoras,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxPorDia => $composableBuilder(
    column: $table.maxPorDia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get codigoBarras => $composableBuilder(
    column: $table.codigoBarras,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fotoPath => $composableBuilder(
    column: $table.fotoPath,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> comprasRefs(
    Expression<bool> Function($$ComprasTableFilterComposer f) f,
  ) {
    final $$ComprasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.remedioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableFilterComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> horariosRefs(
    Expression<bool> Function($$HorariosTableFilterComposer f) f,
  ) {
    final $$HorariosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.horarios,
      getReferencedColumn: (t) => t.remedioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HorariosTableFilterComposer(
            $db: $db,
            $table: $db.horarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dosesExtrasRefs(
    Expression<bool> Function($$DosesExtrasTableFilterComposer f) f,
  ) {
    final $$DosesExtrasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dosesExtras,
      getReferencedColumn: (t) => t.remedioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DosesExtrasTableFilterComposer(
            $db: $db,
            $table: $db.dosesExtras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ajustesEstoqueRefs(
    Expression<bool> Function($$AjustesEstoqueTableFilterComposer f) f,
  ) {
    final $$AjustesEstoqueTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ajustesEstoque,
      getReferencedColumn: (t) => t.remedioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AjustesEstoqueTableFilterComposer(
            $db: $db,
            $table: $db.ajustesEstoque,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> malasRefs(
    Expression<bool> Function($$MalasTableFilterComposer f) f,
  ) {
    final $$MalasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.malas,
      getReferencedColumn: (t) => t.remedioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MalasTableFilterComposer(
            $db: $db,
            $table: $db.malas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RemediosTableOrderingComposer
    extends Composer<_$Banco, $RemediosTable> {
  $$RemediosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dosagem => $composableBuilder(
    column: $table.dosagem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get podePartir => $composableBuilder(
    column: $table.podePartir,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gotasPorMl => $composableBuilder(
    column: $table.gotasPorMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get seNecessario => $composableBuilder(
    column: $table.seNecessario,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get doseSeNecessario => $composableBuilder(
    column: $table.doseSeNecessario,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervaloMinHoras => $composableBuilder(
    column: $table.intervaloMinHoras,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxPorDia => $composableBuilder(
    column: $table.maxPorDia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get codigoBarras => $composableBuilder(
    column: $table.codigoBarras,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fotoPath => $composableBuilder(
    column: $table.fotoPath,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RemediosTableAnnotationComposer
    extends Composer<_$Banco, $RemediosTable> {
  $$RemediosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get dosagem =>
      $composableBuilder(column: $table.dosagem, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<bool> get podePartir => $composableBuilder(
    column: $table.podePartir,
    builder: (column) => column,
  );

  GeneratedColumn<int> get gotasPorMl => $composableBuilder(
    column: $table.gotasPorMl,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get seNecessario => $composableBuilder(
    column: $table.seNecessario,
    builder: (column) => column,
  );

  GeneratedColumn<double> get doseSeNecessario => $composableBuilder(
    column: $table.doseSeNecessario,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intervaloMinHoras => $composableBuilder(
    column: $table.intervaloMinHoras,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxPorDia =>
      $composableBuilder(column: $table.maxPorDia, builder: (column) => column);

  GeneratedColumn<String> get codigoBarras => $composableBuilder(
    column: $table.codigoBarras,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fotoPath =>
      $composableBuilder(column: $table.fotoPath, builder: (column) => column);

  Expression<T> comprasRefs<T extends Object>(
    Expression<T> Function($$ComprasTableAnnotationComposer a) f,
  ) {
    final $$ComprasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.remedioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableAnnotationComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> horariosRefs<T extends Object>(
    Expression<T> Function($$HorariosTableAnnotationComposer a) f,
  ) {
    final $$HorariosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.horarios,
      getReferencedColumn: (t) => t.remedioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HorariosTableAnnotationComposer(
            $db: $db,
            $table: $db.horarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dosesExtrasRefs<T extends Object>(
    Expression<T> Function($$DosesExtrasTableAnnotationComposer a) f,
  ) {
    final $$DosesExtrasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dosesExtras,
      getReferencedColumn: (t) => t.remedioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DosesExtrasTableAnnotationComposer(
            $db: $db,
            $table: $db.dosesExtras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ajustesEstoqueRefs<T extends Object>(
    Expression<T> Function($$AjustesEstoqueTableAnnotationComposer a) f,
  ) {
    final $$AjustesEstoqueTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ajustesEstoque,
      getReferencedColumn: (t) => t.remedioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AjustesEstoqueTableAnnotationComposer(
            $db: $db,
            $table: $db.ajustesEstoque,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> malasRefs<T extends Object>(
    Expression<T> Function($$MalasTableAnnotationComposer a) f,
  ) {
    final $$MalasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.malas,
      getReferencedColumn: (t) => t.remedioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MalasTableAnnotationComposer(
            $db: $db,
            $table: $db.malas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RemediosTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $RemediosTable,
          Remedio,
          $$RemediosTableFilterComposer,
          $$RemediosTableOrderingComposer,
          $$RemediosTableAnnotationComposer,
          $$RemediosTableCreateCompanionBuilder,
          $$RemediosTableUpdateCompanionBuilder,
          (Remedio, $$RemediosTableReferences),
          Remedio,
          PrefetchHooks Function({
            bool comprasRefs,
            bool horariosRefs,
            bool dosesExtrasRefs,
            bool ajustesEstoqueRefs,
            bool malasRefs,
          })
        > {
  $$RemediosTableTableManager(_$Banco db, $RemediosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemediosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemediosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemediosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String?> dosagem = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<bool> podePartir = const Value.absent(),
                Value<int> gotasPorMl = const Value.absent(),
                Value<bool> seNecessario = const Value.absent(),
                Value<double> doseSeNecessario = const Value.absent(),
                Value<int?> intervaloMinHoras = const Value.absent(),
                Value<int?> maxPorDia = const Value.absent(),
                Value<String?> codigoBarras = const Value.absent(),
                Value<String?> fotoPath = const Value.absent(),
              }) => RemediosCompanion(
                id: id,
                nome: nome,
                dosagem: dosagem,
                tipo: tipo,
                podePartir: podePartir,
                gotasPorMl: gotasPorMl,
                seNecessario: seNecessario,
                doseSeNecessario: doseSeNecessario,
                intervaloMinHoras: intervaloMinHoras,
                maxPorDia: maxPorDia,
                codigoBarras: codigoBarras,
                fotoPath: fotoPath,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                Value<String?> dosagem = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<bool> podePartir = const Value.absent(),
                Value<int> gotasPorMl = const Value.absent(),
                Value<bool> seNecessario = const Value.absent(),
                Value<double> doseSeNecessario = const Value.absent(),
                Value<int?> intervaloMinHoras = const Value.absent(),
                Value<int?> maxPorDia = const Value.absent(),
                Value<String?> codigoBarras = const Value.absent(),
                Value<String?> fotoPath = const Value.absent(),
              }) => RemediosCompanion.insert(
                id: id,
                nome: nome,
                dosagem: dosagem,
                tipo: tipo,
                podePartir: podePartir,
                gotasPorMl: gotasPorMl,
                seNecessario: seNecessario,
                doseSeNecessario: doseSeNecessario,
                intervaloMinHoras: intervaloMinHoras,
                maxPorDia: maxPorDia,
                codigoBarras: codigoBarras,
                fotoPath: fotoPath,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RemediosTable, Remedio>(table),
                  $$RemediosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                comprasRefs = false,
                horariosRefs = false,
                dosesExtrasRefs = false,
                ajustesEstoqueRefs = false,
                malasRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (comprasRefs) db.compras,
                    if (horariosRefs) db.horarios,
                    if (dosesExtrasRefs) db.dosesExtras,
                    if (ajustesEstoqueRefs) db.ajustesEstoque,
                    if (malasRefs) db.malas,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (comprasRefs)
                        await $_getPrefetchedDataByColumns<
                          Remedio,
                          $RemediosTable,
                          Compra,
                          $ComprasTable
                        >(
                          currentTable: table,
                          referencedTable: $$RemediosTableReferences
                              ._comprasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RemediosTableReferences(
                                db,
                                table,
                                p0,
                              ).comprasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'remedio_id',
                          typedResults: items,
                        ),
                      if (horariosRefs)
                        await $_getPrefetchedDataByColumns<
                          Remedio,
                          $RemediosTable,
                          Horario,
                          $HorariosTable
                        >(
                          currentTable: table,
                          referencedTable: $$RemediosTableReferences
                              ._horariosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RemediosTableReferences(
                                db,
                                table,
                                p0,
                              ).horariosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'remedio_id',
                          typedResults: items,
                        ),
                      if (dosesExtrasRefs)
                        await $_getPrefetchedDataByColumns<
                          Remedio,
                          $RemediosTable,
                          DosesExtra,
                          $DosesExtrasTable
                        >(
                          currentTable: table,
                          referencedTable: $$RemediosTableReferences
                              ._dosesExtrasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RemediosTableReferences(
                                db,
                                table,
                                p0,
                              ).dosesExtrasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'remedio_id',
                          typedResults: items,
                        ),
                      if (ajustesEstoqueRefs)
                        await $_getPrefetchedDataByColumns<
                          Remedio,
                          $RemediosTable,
                          AjustesEstoqueData,
                          $AjustesEstoqueTable
                        >(
                          currentTable: table,
                          referencedTable: $$RemediosTableReferences
                              ._ajustesEstoqueRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RemediosTableReferences(
                                db,
                                table,
                                p0,
                              ).ajustesEstoqueRefs,
                          currentColumn: 'id',
                          referencedColumn: 'remedio_id',
                          typedResults: items,
                        ),
                      if (malasRefs)
                        await $_getPrefetchedDataByColumns<
                          Remedio,
                          $RemediosTable,
                          Mala,
                          $MalasTable
                        >(
                          currentTable: table,
                          referencedTable: $$RemediosTableReferences
                              ._malasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RemediosTableReferences(
                                db,
                                table,
                                p0,
                              ).malasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'remedio_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RemediosTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $RemediosTable,
      Remedio,
      $$RemediosTableFilterComposer,
      $$RemediosTableOrderingComposer,
      $$RemediosTableAnnotationComposer,
      $$RemediosTableCreateCompanionBuilder,
      $$RemediosTableUpdateCompanionBuilder,
      (Remedio, $$RemediosTableReferences),
      Remedio,
      PrefetchHooks Function({
        bool comprasRefs,
        bool horariosRefs,
        bool dosesExtrasRefs,
        bool ajustesEstoqueRefs,
        bool malasRefs,
      })
    >;
typedef $$ComprasTableCreateCompanionBuilder = ComprasCompanion Function({
  Value<int> id,
  required int remedioId,
  required double quantidade,
  Value<String> embalagem,
  Value<int> embalagens,
  Value<double?> porEmbalagem,
  Value<int?> valorCentavos,
  required DateTime data,
});
typedef $$ComprasTableUpdateCompanionBuilder = ComprasCompanion Function({
  Value<int> id,
  Value<int> remedioId,
  Value<double> quantidade,
  Value<String> embalagem,
  Value<int> embalagens,
  Value<double?> porEmbalagem,
  Value<int?> valorCentavos,
  Value<DateTime> data,
});

final class $$ComprasTableReferences
    extends BaseReferences<_$Banco, $ComprasTable, Compra> {
  $$ComprasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RemediosTable _remedioIdTable(_$Banco db) =>
      db.remedios.createAlias('compras__remedio_id__remedios__id');

  $$RemediosTableProcessedTableManager get remedioId {
    final $_column = $_itemColumn<int>('remedio_id')!;

    final manager = $$RemediosTableTableManager(
      $_db,
      $_db.remedios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_remedioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ComprasTableFilterComposer extends Composer<_$Banco, $ComprasTable> {
  $$ComprasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get embalagem => $composableBuilder(
    column: $table.embalagem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get embalagens => $composableBuilder(
    column: $table.embalagens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get porEmbalagem => $composableBuilder(
    column: $table.porEmbalagem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valorCentavos => $composableBuilder(
    column: $table.valorCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  $$RemediosTableFilterComposer get remedioId {
    final $$RemediosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.remedioId,
      referencedTable: $db.remedios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemediosTableFilterComposer(
            $db: $db,
            $table: $db.remedios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComprasTableOrderingComposer extends Composer<_$Banco, $ComprasTable> {
  $$ComprasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get embalagem => $composableBuilder(
    column: $table.embalagem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get embalagens => $composableBuilder(
    column: $table.embalagens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get porEmbalagem => $composableBuilder(
    column: $table.porEmbalagem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valorCentavos => $composableBuilder(
    column: $table.valorCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  $$RemediosTableOrderingComposer get remedioId {
    final $$RemediosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.remedioId,
      referencedTable: $db.remedios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemediosTableOrderingComposer(
            $db: $db,
            $table: $db.remedios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComprasTableAnnotationComposer
    extends Composer<_$Banco, $ComprasTable> {
  $$ComprasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => column,
  );

  GeneratedColumn<String> get embalagem =>
      $composableBuilder(column: $table.embalagem, builder: (column) => column);

  GeneratedColumn<int> get embalagens => $composableBuilder(
    column: $table.embalagens,
    builder: (column) => column,
  );

  GeneratedColumn<double> get porEmbalagem => $composableBuilder(
    column: $table.porEmbalagem,
    builder: (column) => column,
  );

  GeneratedColumn<int> get valorCentavos => $composableBuilder(
    column: $table.valorCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  $$RemediosTableAnnotationComposer get remedioId {
    final $$RemediosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.remedioId,
      referencedTable: $db.remedios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemediosTableAnnotationComposer(
            $db: $db,
            $table: $db.remedios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComprasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $ComprasTable,
          Compra,
          $$ComprasTableFilterComposer,
          $$ComprasTableOrderingComposer,
          $$ComprasTableAnnotationComposer,
          $$ComprasTableCreateCompanionBuilder,
          $$ComprasTableUpdateCompanionBuilder,
          (Compra, $$ComprasTableReferences),
          Compra,
          PrefetchHooks Function({bool remedioId})
        > {
  $$ComprasTableTableManager(_$Banco db, $ComprasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ComprasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ComprasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ComprasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> remedioId = const Value.absent(),
                Value<double> quantidade = const Value.absent(),
                Value<String> embalagem = const Value.absent(),
                Value<int> embalagens = const Value.absent(),
                Value<double?> porEmbalagem = const Value.absent(),
                Value<int?> valorCentavos = const Value.absent(),
                Value<DateTime> data = const Value.absent(),
              }) => ComprasCompanion(
                id: id,
                remedioId: remedioId,
                quantidade: quantidade,
                embalagem: embalagem,
                embalagens: embalagens,
                porEmbalagem: porEmbalagem,
                valorCentavos: valorCentavos,
                data: data,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int remedioId,
                required double quantidade,
                Value<String> embalagem = const Value.absent(),
                Value<int> embalagens = const Value.absent(),
                Value<double?> porEmbalagem = const Value.absent(),
                Value<int?> valorCentavos = const Value.absent(),
                required DateTime data,
              }) => ComprasCompanion.insert(
                id: id,
                remedioId: remedioId,
                quantidade: quantidade,
                embalagem: embalagem,
                embalagens: embalagens,
                porEmbalagem: porEmbalagem,
                valorCentavos: valorCentavos,
                data: data,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ComprasTable, Compra>(table),
                  $$ComprasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({remedioId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (remedioId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.remedioId,
                        referencedTable: $$ComprasTableReferences
                            ._remedioIdTable(db),
                        referencedColumn: $$ComprasTableReferences
                            ._remedioIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ComprasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $ComprasTable,
      Compra,
      $$ComprasTableFilterComposer,
      $$ComprasTableOrderingComposer,
      $$ComprasTableAnnotationComposer,
      $$ComprasTableCreateCompanionBuilder,
      $$ComprasTableUpdateCompanionBuilder,
      (Compra, $$ComprasTableReferences),
      Compra,
      PrefetchHooks Function({bool remedioId})
    >;
typedef $$HorariosTableCreateCompanionBuilder = HorariosCompanion Function({
  Value<int> id,
  required int remedioId,
  required int minutoDoDia,
  Value<double> unidadesPorDose,
  Value<int> diasSemanaMascara,
  Value<bool> ativo,
  Value<DateTime> validoDesde,
});
typedef $$HorariosTableUpdateCompanionBuilder = HorariosCompanion Function({
  Value<int> id,
  Value<int> remedioId,
  Value<int> minutoDoDia,
  Value<double> unidadesPorDose,
  Value<int> diasSemanaMascara,
  Value<bool> ativo,
  Value<DateTime> validoDesde,
});

final class $$HorariosTableReferences
    extends BaseReferences<_$Banco, $HorariosTable, Horario> {
  $$HorariosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RemediosTable _remedioIdTable(_$Banco db) =>
      db.remedios.createAlias('horarios__remedio_id__remedios__id');

  $$RemediosTableProcessedTableManager get remedioId {
    final $_column = $_itemColumn<int>('remedio_id')!;

    final manager = $$RemediosTableTableManager(
      $_db,
      $_db.remedios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_remedioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DosesTable, List<Dose>> _dosesRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.doses,
    aliasName: 'horarios__id__doses__horario_id',
  );

  $$DosesTableProcessedTableManager get dosesRefs {
    final manager = $$DosesTableTableManager(
      $_db,
      $_db.doses,
    ).filter((f) => f.horarioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_dosesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AdiamentosTable, List<Adiamento>>
  _adiamentosRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.adiamentos,
    aliasName: 'horarios__id__adiamentos__horario_id',
  );

  $$AdiamentosTableProcessedTableManager get adiamentosRefs {
    final manager = $$AdiamentosTableTableManager(
      $_db,
      $_db.adiamentos,
    ).filter((f) => f.horarioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_adiamentosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$HorariosTableFilterComposer extends Composer<_$Banco, $HorariosTable> {
  $$HorariosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutoDoDia => $composableBuilder(
    column: $table.minutoDoDia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get unidadesPorDose => $composableBuilder(
    column: $table.unidadesPorDose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diasSemanaMascara => $composableBuilder(
    column: $table.diasSemanaMascara,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get validoDesde => $composableBuilder(
    column: $table.validoDesde,
    builder: (column) => ColumnFilters(column),
  );

  $$RemediosTableFilterComposer get remedioId {
    final $$RemediosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.remedioId,
      referencedTable: $db.remedios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemediosTableFilterComposer(
            $db: $db,
            $table: $db.remedios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> dosesRefs(
    Expression<bool> Function($$DosesTableFilterComposer f) f,
  ) {
    final $$DosesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doses,
      getReferencedColumn: (t) => t.horarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DosesTableFilterComposer(
            $db: $db,
            $table: $db.doses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> adiamentosRefs(
    Expression<bool> Function($$AdiamentosTableFilterComposer f) f,
  ) {
    final $$AdiamentosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.adiamentos,
      getReferencedColumn: (t) => t.horarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AdiamentosTableFilterComposer(
            $db: $db,
            $table: $db.adiamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HorariosTableOrderingComposer
    extends Composer<_$Banco, $HorariosTable> {
  $$HorariosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutoDoDia => $composableBuilder(
    column: $table.minutoDoDia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get unidadesPorDose => $composableBuilder(
    column: $table.unidadesPorDose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diasSemanaMascara => $composableBuilder(
    column: $table.diasSemanaMascara,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get validoDesde => $composableBuilder(
    column: $table.validoDesde,
    builder: (column) => ColumnOrderings(column),
  );

  $$RemediosTableOrderingComposer get remedioId {
    final $$RemediosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.remedioId,
      referencedTable: $db.remedios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemediosTableOrderingComposer(
            $db: $db,
            $table: $db.remedios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HorariosTableAnnotationComposer
    extends Composer<_$Banco, $HorariosTable> {
  $$HorariosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get minutoDoDia => $composableBuilder(
    column: $table.minutoDoDia,
    builder: (column) => column,
  );

  GeneratedColumn<double> get unidadesPorDose => $composableBuilder(
    column: $table.unidadesPorDose,
    builder: (column) => column,
  );

  GeneratedColumn<int> get diasSemanaMascara => $composableBuilder(
    column: $table.diasSemanaMascara,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get ativo =>
      $composableBuilder(column: $table.ativo, builder: (column) => column);

  GeneratedColumn<DateTime> get validoDesde => $composableBuilder(
    column: $table.validoDesde,
    builder: (column) => column,
  );

  $$RemediosTableAnnotationComposer get remedioId {
    final $$RemediosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.remedioId,
      referencedTable: $db.remedios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemediosTableAnnotationComposer(
            $db: $db,
            $table: $db.remedios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> dosesRefs<T extends Object>(
    Expression<T> Function($$DosesTableAnnotationComposer a) f,
  ) {
    final $$DosesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doses,
      getReferencedColumn: (t) => t.horarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DosesTableAnnotationComposer(
            $db: $db,
            $table: $db.doses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> adiamentosRefs<T extends Object>(
    Expression<T> Function($$AdiamentosTableAnnotationComposer a) f,
  ) {
    final $$AdiamentosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.adiamentos,
      getReferencedColumn: (t) => t.horarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AdiamentosTableAnnotationComposer(
            $db: $db,
            $table: $db.adiamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HorariosTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $HorariosTable,
          Horario,
          $$HorariosTableFilterComposer,
          $$HorariosTableOrderingComposer,
          $$HorariosTableAnnotationComposer,
          $$HorariosTableCreateCompanionBuilder,
          $$HorariosTableUpdateCompanionBuilder,
          (Horario, $$HorariosTableReferences),
          Horario,
          PrefetchHooks Function({
            bool remedioId,
            bool dosesRefs,
            bool adiamentosRefs,
          })
        > {
  $$HorariosTableTableManager(_$Banco db, $HorariosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HorariosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HorariosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HorariosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> remedioId = const Value.absent(),
                Value<int> minutoDoDia = const Value.absent(),
                Value<double> unidadesPorDose = const Value.absent(),
                Value<int> diasSemanaMascara = const Value.absent(),
                Value<bool> ativo = const Value.absent(),
                Value<DateTime> validoDesde = const Value.absent(),
              }) => HorariosCompanion(
                id: id,
                remedioId: remedioId,
                minutoDoDia: minutoDoDia,
                unidadesPorDose: unidadesPorDose,
                diasSemanaMascara: diasSemanaMascara,
                ativo: ativo,
                validoDesde: validoDesde,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int remedioId,
                required int minutoDoDia,
                Value<double> unidadesPorDose = const Value.absent(),
                Value<int> diasSemanaMascara = const Value.absent(),
                Value<bool> ativo = const Value.absent(),
                Value<DateTime> validoDesde = const Value.absent(),
              }) => HorariosCompanion.insert(
                id: id,
                remedioId: remedioId,
                minutoDoDia: minutoDoDia,
                unidadesPorDose: unidadesPorDose,
                diasSemanaMascara: diasSemanaMascara,
                ativo: ativo,
                validoDesde: validoDesde,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HorariosTable, Horario>(table),
                  $$HorariosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({remedioId = false, dosesRefs = false, adiamentosRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (dosesRefs) db.doses,
                    if (adiamentosRefs) db.adiamentos,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (remedioId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.remedioId,
                            referencedTable: $$HorariosTableReferences
                                ._remedioIdTable(db),
                            referencedColumn: $$HorariosTableReferences
                                ._remedioIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (dosesRefs)
                        await $_getPrefetchedDataByColumns<
                          Horario,
                          $HorariosTable,
                          Dose,
                          $DosesTable
                        >(
                          currentTable: table,
                          referencedTable: $$HorariosTableReferences
                              ._dosesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$HorariosTableReferences(
                                db,
                                table,
                                p0,
                              ).dosesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'horario_id',
                          typedResults: items,
                        ),
                      if (adiamentosRefs)
                        await $_getPrefetchedDataByColumns<
                          Horario,
                          $HorariosTable,
                          Adiamento,
                          $AdiamentosTable
                        >(
                          currentTable: table,
                          referencedTable: $$HorariosTableReferences
                              ._adiamentosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$HorariosTableReferences(
                                db,
                                table,
                                p0,
                              ).adiamentosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'horario_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$HorariosTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $HorariosTable,
      Horario,
      $$HorariosTableFilterComposer,
      $$HorariosTableOrderingComposer,
      $$HorariosTableAnnotationComposer,
      $$HorariosTableCreateCompanionBuilder,
      $$HorariosTableUpdateCompanionBuilder,
      (Horario, $$HorariosTableReferences),
      Horario,
      PrefetchHooks Function({
        bool remedioId,
        bool dosesRefs,
        bool adiamentosRefs,
      })
    >;
typedef $$DosesTableCreateCompanionBuilder = DosesCompanion Function({
  Value<int> id,
  required int horarioId,
  required DateTime previstaPara,
  Value<DateTime?> tomadaEm,
  Value<bool> pulada,
  Value<double> unidades,
});
typedef $$DosesTableUpdateCompanionBuilder = DosesCompanion Function({
  Value<int> id,
  Value<int> horarioId,
  Value<DateTime> previstaPara,
  Value<DateTime?> tomadaEm,
  Value<bool> pulada,
  Value<double> unidades,
});

final class $$DosesTableReferences
    extends BaseReferences<_$Banco, $DosesTable, Dose> {
  $$DosesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $HorariosTable _horarioIdTable(_$Banco db) =>
      db.horarios.createAlias('doses__horario_id__horarios__id');

  $$HorariosTableProcessedTableManager get horarioId {
    final $_column = $_itemColumn<int>('horario_id')!;

    final manager = $$HorariosTableTableManager(
      $_db,
      $_db.horarios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_horarioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DosesTableFilterComposer extends Composer<_$Banco, $DosesTable> {
  $$DosesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get previstaPara => $composableBuilder(
    column: $table.previstaPara,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tomadaEm => $composableBuilder(
    column: $table.tomadaEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pulada => $composableBuilder(
    column: $table.pulada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get unidades => $composableBuilder(
    column: $table.unidades,
    builder: (column) => ColumnFilters(column),
  );

  $$HorariosTableFilterComposer get horarioId {
    final $$HorariosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.horarioId,
      referencedTable: $db.horarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HorariosTableFilterComposer(
            $db: $db,
            $table: $db.horarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DosesTableOrderingComposer extends Composer<_$Banco, $DosesTable> {
  $$DosesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get previstaPara => $composableBuilder(
    column: $table.previstaPara,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tomadaEm => $composableBuilder(
    column: $table.tomadaEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pulada => $composableBuilder(
    column: $table.pulada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get unidades => $composableBuilder(
    column: $table.unidades,
    builder: (column) => ColumnOrderings(column),
  );

  $$HorariosTableOrderingComposer get horarioId {
    final $$HorariosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.horarioId,
      referencedTable: $db.horarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HorariosTableOrderingComposer(
            $db: $db,
            $table: $db.horarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DosesTableAnnotationComposer extends Composer<_$Banco, $DosesTable> {
  $$DosesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get previstaPara => $composableBuilder(
    column: $table.previstaPara,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get tomadaEm =>
      $composableBuilder(column: $table.tomadaEm, builder: (column) => column);

  GeneratedColumn<bool> get pulada =>
      $composableBuilder(column: $table.pulada, builder: (column) => column);

  GeneratedColumn<double> get unidades =>
      $composableBuilder(column: $table.unidades, builder: (column) => column);

  $$HorariosTableAnnotationComposer get horarioId {
    final $$HorariosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.horarioId,
      referencedTable: $db.horarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HorariosTableAnnotationComposer(
            $db: $db,
            $table: $db.horarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DosesTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $DosesTable,
          Dose,
          $$DosesTableFilterComposer,
          $$DosesTableOrderingComposer,
          $$DosesTableAnnotationComposer,
          $$DosesTableCreateCompanionBuilder,
          $$DosesTableUpdateCompanionBuilder,
          (Dose, $$DosesTableReferences),
          Dose,
          PrefetchHooks Function({bool horarioId})
        > {
  $$DosesTableTableManager(_$Banco db, $DosesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DosesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DosesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DosesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> horarioId = const Value.absent(),
                Value<DateTime> previstaPara = const Value.absent(),
                Value<DateTime?> tomadaEm = const Value.absent(),
                Value<bool> pulada = const Value.absent(),
                Value<double> unidades = const Value.absent(),
              }) => DosesCompanion(
                id: id,
                horarioId: horarioId,
                previstaPara: previstaPara,
                tomadaEm: tomadaEm,
                pulada: pulada,
                unidades: unidades,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int horarioId,
                required DateTime previstaPara,
                Value<DateTime?> tomadaEm = const Value.absent(),
                Value<bool> pulada = const Value.absent(),
                Value<double> unidades = const Value.absent(),
              }) => DosesCompanion.insert(
                id: id,
                horarioId: horarioId,
                previstaPara: previstaPara,
                tomadaEm: tomadaEm,
                pulada: pulada,
                unidades: unidades,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DosesTable, Dose>(table),
                  $$DosesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({horarioId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (horarioId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.horarioId,
                        referencedTable: $$DosesTableReferences._horarioIdTable(
                          db,
                        ),
                        referencedColumn: $$DosesTableReferences
                            ._horarioIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DosesTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $DosesTable,
      Dose,
      $$DosesTableFilterComposer,
      $$DosesTableOrderingComposer,
      $$DosesTableAnnotationComposer,
      $$DosesTableCreateCompanionBuilder,
      $$DosesTableUpdateCompanionBuilder,
      (Dose, $$DosesTableReferences),
      Dose,
      PrefetchHooks Function({bool horarioId})
    >;
typedef $$DosesExtrasTableCreateCompanionBuilder =
    DosesExtrasCompanion Function({
      Value<int> id,
      required int remedioId,
      required double quantidade,
      required DateTime tomadaEm,
      Value<String?> motivo,
    });
typedef $$DosesExtrasTableUpdateCompanionBuilder =
    DosesExtrasCompanion Function({
      Value<int> id,
      Value<int> remedioId,
      Value<double> quantidade,
      Value<DateTime> tomadaEm,
      Value<String?> motivo,
    });

final class $$DosesExtrasTableReferences
    extends BaseReferences<_$Banco, $DosesExtrasTable, DosesExtra> {
  $$DosesExtrasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RemediosTable _remedioIdTable(_$Banco db) =>
      db.remedios.createAlias('doses_extras__remedio_id__remedios__id');

  $$RemediosTableProcessedTableManager get remedioId {
    final $_column = $_itemColumn<int>('remedio_id')!;

    final manager = $$RemediosTableTableManager(
      $_db,
      $_db.remedios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_remedioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DosesExtrasTableFilterComposer
    extends Composer<_$Banco, $DosesExtrasTable> {
  $$DosesExtrasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tomadaEm => $composableBuilder(
    column: $table.tomadaEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get motivo => $composableBuilder(
    column: $table.motivo,
    builder: (column) => ColumnFilters(column),
  );

  $$RemediosTableFilterComposer get remedioId {
    final $$RemediosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.remedioId,
      referencedTable: $db.remedios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemediosTableFilterComposer(
            $db: $db,
            $table: $db.remedios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DosesExtrasTableOrderingComposer
    extends Composer<_$Banco, $DosesExtrasTable> {
  $$DosesExtrasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tomadaEm => $composableBuilder(
    column: $table.tomadaEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motivo => $composableBuilder(
    column: $table.motivo,
    builder: (column) => ColumnOrderings(column),
  );

  $$RemediosTableOrderingComposer get remedioId {
    final $$RemediosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.remedioId,
      referencedTable: $db.remedios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemediosTableOrderingComposer(
            $db: $db,
            $table: $db.remedios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DosesExtrasTableAnnotationComposer
    extends Composer<_$Banco, $DosesExtrasTable> {
  $$DosesExtrasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get tomadaEm =>
      $composableBuilder(column: $table.tomadaEm, builder: (column) => column);

  GeneratedColumn<String> get motivo =>
      $composableBuilder(column: $table.motivo, builder: (column) => column);

  $$RemediosTableAnnotationComposer get remedioId {
    final $$RemediosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.remedioId,
      referencedTable: $db.remedios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemediosTableAnnotationComposer(
            $db: $db,
            $table: $db.remedios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DosesExtrasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $DosesExtrasTable,
          DosesExtra,
          $$DosesExtrasTableFilterComposer,
          $$DosesExtrasTableOrderingComposer,
          $$DosesExtrasTableAnnotationComposer,
          $$DosesExtrasTableCreateCompanionBuilder,
          $$DosesExtrasTableUpdateCompanionBuilder,
          (DosesExtra, $$DosesExtrasTableReferences),
          DosesExtra,
          PrefetchHooks Function({bool remedioId})
        > {
  $$DosesExtrasTableTableManager(_$Banco db, $DosesExtrasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DosesExtrasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DosesExtrasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DosesExtrasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> remedioId = const Value.absent(),
                Value<double> quantidade = const Value.absent(),
                Value<DateTime> tomadaEm = const Value.absent(),
                Value<String?> motivo = const Value.absent(),
              }) => DosesExtrasCompanion(
                id: id,
                remedioId: remedioId,
                quantidade: quantidade,
                tomadaEm: tomadaEm,
                motivo: motivo,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int remedioId,
                required double quantidade,
                required DateTime tomadaEm,
                Value<String?> motivo = const Value.absent(),
              }) => DosesExtrasCompanion.insert(
                id: id,
                remedioId: remedioId,
                quantidade: quantidade,
                tomadaEm: tomadaEm,
                motivo: motivo,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DosesExtrasTable, DosesExtra>(table),
                  $$DosesExtrasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({remedioId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (remedioId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.remedioId,
                        referencedTable: $$DosesExtrasTableReferences
                            ._remedioIdTable(db),
                        referencedColumn: $$DosesExtrasTableReferences
                            ._remedioIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DosesExtrasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $DosesExtrasTable,
      DosesExtra,
      $$DosesExtrasTableFilterComposer,
      $$DosesExtrasTableOrderingComposer,
      $$DosesExtrasTableAnnotationComposer,
      $$DosesExtrasTableCreateCompanionBuilder,
      $$DosesExtrasTableUpdateCompanionBuilder,
      (DosesExtra, $$DosesExtrasTableReferences),
      DosesExtra,
      PrefetchHooks Function({bool remedioId})
    >;
typedef $$AjustesEstoqueTableCreateCompanionBuilder =
    AjustesEstoqueCompanion Function({
      Value<int> id,
      required int remedioId,
      required double diferenca,
      required DateTime data,
    });
typedef $$AjustesEstoqueTableUpdateCompanionBuilder =
    AjustesEstoqueCompanion Function({
      Value<int> id,
      Value<int> remedioId,
      Value<double> diferenca,
      Value<DateTime> data,
    });

final class $$AjustesEstoqueTableReferences
    extends BaseReferences<_$Banco, $AjustesEstoqueTable, AjustesEstoqueData> {
  $$AjustesEstoqueTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RemediosTable _remedioIdTable(_$Banco db) =>
      db.remedios.createAlias('ajustes_estoque__remedio_id__remedios__id');

  $$RemediosTableProcessedTableManager get remedioId {
    final $_column = $_itemColumn<int>('remedio_id')!;

    final manager = $$RemediosTableTableManager(
      $_db,
      $_db.remedios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_remedioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AjustesEstoqueTableFilterComposer
    extends Composer<_$Banco, $AjustesEstoqueTable> {
  $$AjustesEstoqueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get diferenca => $composableBuilder(
    column: $table.diferenca,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  $$RemediosTableFilterComposer get remedioId {
    final $$RemediosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.remedioId,
      referencedTable: $db.remedios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemediosTableFilterComposer(
            $db: $db,
            $table: $db.remedios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AjustesEstoqueTableOrderingComposer
    extends Composer<_$Banco, $AjustesEstoqueTable> {
  $$AjustesEstoqueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get diferenca => $composableBuilder(
    column: $table.diferenca,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  $$RemediosTableOrderingComposer get remedioId {
    final $$RemediosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.remedioId,
      referencedTable: $db.remedios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemediosTableOrderingComposer(
            $db: $db,
            $table: $db.remedios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AjustesEstoqueTableAnnotationComposer
    extends Composer<_$Banco, $AjustesEstoqueTable> {
  $$AjustesEstoqueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get diferenca =>
      $composableBuilder(column: $table.diferenca, builder: (column) => column);

  GeneratedColumn<DateTime> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  $$RemediosTableAnnotationComposer get remedioId {
    final $$RemediosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.remedioId,
      referencedTable: $db.remedios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemediosTableAnnotationComposer(
            $db: $db,
            $table: $db.remedios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AjustesEstoqueTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $AjustesEstoqueTable,
          AjustesEstoqueData,
          $$AjustesEstoqueTableFilterComposer,
          $$AjustesEstoqueTableOrderingComposer,
          $$AjustesEstoqueTableAnnotationComposer,
          $$AjustesEstoqueTableCreateCompanionBuilder,
          $$AjustesEstoqueTableUpdateCompanionBuilder,
          (AjustesEstoqueData, $$AjustesEstoqueTableReferences),
          AjustesEstoqueData,
          PrefetchHooks Function({bool remedioId})
        > {
  $$AjustesEstoqueTableTableManager(_$Banco db, $AjustesEstoqueTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AjustesEstoqueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AjustesEstoqueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AjustesEstoqueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> remedioId = const Value.absent(),
                Value<double> diferenca = const Value.absent(),
                Value<DateTime> data = const Value.absent(),
              }) => AjustesEstoqueCompanion(
                id: id,
                remedioId: remedioId,
                diferenca: diferenca,
                data: data,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int remedioId,
                required double diferenca,
                required DateTime data,
              }) => AjustesEstoqueCompanion.insert(
                id: id,
                remedioId: remedioId,
                diferenca: diferenca,
                data: data,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AjustesEstoqueTable, AjustesEstoqueData>(table),
                  $$AjustesEstoqueTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({remedioId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (remedioId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.remedioId,
                        referencedTable: $$AjustesEstoqueTableReferences
                            ._remedioIdTable(db),
                        referencedColumn: $$AjustesEstoqueTableReferences
                            ._remedioIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AjustesEstoqueTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $AjustesEstoqueTable,
      AjustesEstoqueData,
      $$AjustesEstoqueTableFilterComposer,
      $$AjustesEstoqueTableOrderingComposer,
      $$AjustesEstoqueTableAnnotationComposer,
      $$AjustesEstoqueTableCreateCompanionBuilder,
      $$AjustesEstoqueTableUpdateCompanionBuilder,
      (AjustesEstoqueData, $$AjustesEstoqueTableReferences),
      AjustesEstoqueData,
      PrefetchHooks Function({bool remedioId})
    >;
typedef $$PreferenciasTableCreateCompanionBuilder =
    PreferenciasCompanion Function({
      Value<int> id,
      Value<int> diasAvisoRecompra,
      Value<bool> notificarDoses,
      Value<bool> alertaSobreApps,
      Value<DateTime?> ultimoBackup,
    });
typedef $$PreferenciasTableUpdateCompanionBuilder =
    PreferenciasCompanion Function({
      Value<int> id,
      Value<int> diasAvisoRecompra,
      Value<bool> notificarDoses,
      Value<bool> alertaSobreApps,
      Value<DateTime?> ultimoBackup,
    });

class $$PreferenciasTableFilterComposer
    extends Composer<_$Banco, $PreferenciasTable> {
  $$PreferenciasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diasAvisoRecompra => $composableBuilder(
    column: $table.diasAvisoRecompra,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificarDoses => $composableBuilder(
    column: $table.notificarDoses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get alertaSobreApps => $composableBuilder(
    column: $table.alertaSobreApps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get ultimoBackup => $composableBuilder(
    column: $table.ultimoBackup,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PreferenciasTableOrderingComposer
    extends Composer<_$Banco, $PreferenciasTable> {
  $$PreferenciasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diasAvisoRecompra => $composableBuilder(
    column: $table.diasAvisoRecompra,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificarDoses => $composableBuilder(
    column: $table.notificarDoses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get alertaSobreApps => $composableBuilder(
    column: $table.alertaSobreApps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ultimoBackup => $composableBuilder(
    column: $table.ultimoBackup,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PreferenciasTableAnnotationComposer
    extends Composer<_$Banco, $PreferenciasTable> {
  $$PreferenciasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get diasAvisoRecompra => $composableBuilder(
    column: $table.diasAvisoRecompra,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificarDoses => $composableBuilder(
    column: $table.notificarDoses,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get alertaSobreApps => $composableBuilder(
    column: $table.alertaSobreApps,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get ultimoBackup => $composableBuilder(
    column: $table.ultimoBackup,
    builder: (column) => column,
  );
}

class $$PreferenciasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $PreferenciasTable,
          Preferencia,
          $$PreferenciasTableFilterComposer,
          $$PreferenciasTableOrderingComposer,
          $$PreferenciasTableAnnotationComposer,
          $$PreferenciasTableCreateCompanionBuilder,
          $$PreferenciasTableUpdateCompanionBuilder,
          (
            Preferencia,
            BaseReferences<_$Banco, $PreferenciasTable, Preferencia>,
          ),
          Preferencia,
          PrefetchHooks Function()
        > {
  $$PreferenciasTableTableManager(_$Banco db, $PreferenciasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PreferenciasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PreferenciasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PreferenciasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> diasAvisoRecompra = const Value.absent(),
                Value<bool> notificarDoses = const Value.absent(),
                Value<bool> alertaSobreApps = const Value.absent(),
                Value<DateTime?> ultimoBackup = const Value.absent(),
              }) => PreferenciasCompanion(
                id: id,
                diasAvisoRecompra: diasAvisoRecompra,
                notificarDoses: notificarDoses,
                alertaSobreApps: alertaSobreApps,
                ultimoBackup: ultimoBackup,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> diasAvisoRecompra = const Value.absent(),
                Value<bool> notificarDoses = const Value.absent(),
                Value<bool> alertaSobreApps = const Value.absent(),
                Value<DateTime?> ultimoBackup = const Value.absent(),
              }) => PreferenciasCompanion.insert(
                id: id,
                diasAvisoRecompra: diasAvisoRecompra,
                notificarDoses: notificarDoses,
                alertaSobreApps: alertaSobreApps,
                ultimoBackup: ultimoBackup,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PreferenciasTable, Preferencia>(table),
                  BaseReferences<_$Banco, $PreferenciasTable, Preferencia>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PreferenciasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $PreferenciasTable,
      Preferencia,
      $$PreferenciasTableFilterComposer,
      $$PreferenciasTableOrderingComposer,
      $$PreferenciasTableAnnotationComposer,
      $$PreferenciasTableCreateCompanionBuilder,
      $$PreferenciasTableUpdateCompanionBuilder,
      (Preferencia, BaseReferences<_$Banco, $PreferenciasTable, Preferencia>),
      Preferencia,
      PrefetchHooks Function()
    >;
typedef $$AdiamentosTableCreateCompanionBuilder = AdiamentosCompanion Function({
  Value<int> id,
  required int horarioId,
  required DateTime previstaPara,
  required int vezes,
  required DateTime ate,
});
typedef $$AdiamentosTableUpdateCompanionBuilder = AdiamentosCompanion Function({
  Value<int> id,
  Value<int> horarioId,
  Value<DateTime> previstaPara,
  Value<int> vezes,
  Value<DateTime> ate,
});

final class $$AdiamentosTableReferences
    extends BaseReferences<_$Banco, $AdiamentosTable, Adiamento> {
  $$AdiamentosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $HorariosTable _horarioIdTable(_$Banco db) =>
      db.horarios.createAlias('adiamentos__horario_id__horarios__id');

  $$HorariosTableProcessedTableManager get horarioId {
    final $_column = $_itemColumn<int>('horario_id')!;

    final manager = $$HorariosTableTableManager(
      $_db,
      $_db.horarios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_horarioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AdiamentosTableFilterComposer
    extends Composer<_$Banco, $AdiamentosTable> {
  $$AdiamentosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get previstaPara => $composableBuilder(
    column: $table.previstaPara,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get vezes => $composableBuilder(
    column: $table.vezes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get ate => $composableBuilder(
    column: $table.ate,
    builder: (column) => ColumnFilters(column),
  );

  $$HorariosTableFilterComposer get horarioId {
    final $$HorariosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.horarioId,
      referencedTable: $db.horarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HorariosTableFilterComposer(
            $db: $db,
            $table: $db.horarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AdiamentosTableOrderingComposer
    extends Composer<_$Banco, $AdiamentosTable> {
  $$AdiamentosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get previstaPara => $composableBuilder(
    column: $table.previstaPara,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get vezes => $composableBuilder(
    column: $table.vezes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ate => $composableBuilder(
    column: $table.ate,
    builder: (column) => ColumnOrderings(column),
  );

  $$HorariosTableOrderingComposer get horarioId {
    final $$HorariosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.horarioId,
      referencedTable: $db.horarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HorariosTableOrderingComposer(
            $db: $db,
            $table: $db.horarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AdiamentosTableAnnotationComposer
    extends Composer<_$Banco, $AdiamentosTable> {
  $$AdiamentosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get previstaPara => $composableBuilder(
    column: $table.previstaPara,
    builder: (column) => column,
  );

  GeneratedColumn<int> get vezes =>
      $composableBuilder(column: $table.vezes, builder: (column) => column);

  GeneratedColumn<DateTime> get ate =>
      $composableBuilder(column: $table.ate, builder: (column) => column);

  $$HorariosTableAnnotationComposer get horarioId {
    final $$HorariosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.horarioId,
      referencedTable: $db.horarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HorariosTableAnnotationComposer(
            $db: $db,
            $table: $db.horarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AdiamentosTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $AdiamentosTable,
          Adiamento,
          $$AdiamentosTableFilterComposer,
          $$AdiamentosTableOrderingComposer,
          $$AdiamentosTableAnnotationComposer,
          $$AdiamentosTableCreateCompanionBuilder,
          $$AdiamentosTableUpdateCompanionBuilder,
          (Adiamento, $$AdiamentosTableReferences),
          Adiamento,
          PrefetchHooks Function({bool horarioId})
        > {
  $$AdiamentosTableTableManager(_$Banco db, $AdiamentosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AdiamentosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AdiamentosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AdiamentosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> horarioId = const Value.absent(),
                Value<DateTime> previstaPara = const Value.absent(),
                Value<int> vezes = const Value.absent(),
                Value<DateTime> ate = const Value.absent(),
              }) => AdiamentosCompanion(
                id: id,
                horarioId: horarioId,
                previstaPara: previstaPara,
                vezes: vezes,
                ate: ate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int horarioId,
                required DateTime previstaPara,
                required int vezes,
                required DateTime ate,
              }) => AdiamentosCompanion.insert(
                id: id,
                horarioId: horarioId,
                previstaPara: previstaPara,
                vezes: vezes,
                ate: ate,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AdiamentosTable, Adiamento>(table),
                  $$AdiamentosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({horarioId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (horarioId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.horarioId,
                        referencedTable: $$AdiamentosTableReferences
                            ._horarioIdTable(db),
                        referencedColumn: $$AdiamentosTableReferences
                            ._horarioIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AdiamentosTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $AdiamentosTable,
      Adiamento,
      $$AdiamentosTableFilterComposer,
      $$AdiamentosTableOrderingComposer,
      $$AdiamentosTableAnnotationComposer,
      $$AdiamentosTableCreateCompanionBuilder,
      $$AdiamentosTableUpdateCompanionBuilder,
      (Adiamento, $$AdiamentosTableReferences),
      Adiamento,
      PrefetchHooks Function({bool horarioId})
    >;
typedef $$ViagensTableCreateCompanionBuilder = ViagensCompanion Function({
  Value<int> id,
  Value<String?> destino,
  required DateTime ida,
  required DateTime volta,
  Value<String?> anotacoes,
  Value<DateTime?> conferidaEm,
  Value<DateTime?> lembrarDepois,
});
typedef $$ViagensTableUpdateCompanionBuilder = ViagensCompanion Function({
  Value<int> id,
  Value<String?> destino,
  Value<DateTime> ida,
  Value<DateTime> volta,
  Value<String?> anotacoes,
  Value<DateTime?> conferidaEm,
  Value<DateTime?> lembrarDepois,
});

final class $$ViagensTableReferences
    extends BaseReferences<_$Banco, $ViagensTable, Viagem> {
  $$ViagensTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MalasTable, List<Mala>> _malasRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.malas,
    aliasName: 'viagens__id__malas__viagem_id',
  );

  $$MalasTableProcessedTableManager get malasRefs {
    final manager = $$MalasTableTableManager(
      $_db,
      $_db.malas,
    ).filter((f) => f.viagemId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_malasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ViagensTableFilterComposer extends Composer<_$Banco, $ViagensTable> {
  $$ViagensTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get destino => $composableBuilder(
    column: $table.destino,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get ida => $composableBuilder(
    column: $table.ida,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get volta => $composableBuilder(
    column: $table.volta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anotacoes => $composableBuilder(
    column: $table.anotacoes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get conferidaEm => $composableBuilder(
    column: $table.conferidaEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lembrarDepois => $composableBuilder(
    column: $table.lembrarDepois,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> malasRefs(
    Expression<bool> Function($$MalasTableFilterComposer f) f,
  ) {
    final $$MalasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.malas,
      getReferencedColumn: (t) => t.viagemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MalasTableFilterComposer(
            $db: $db,
            $table: $db.malas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ViagensTableOrderingComposer extends Composer<_$Banco, $ViagensTable> {
  $$ViagensTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get destino => $composableBuilder(
    column: $table.destino,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ida => $composableBuilder(
    column: $table.ida,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get volta => $composableBuilder(
    column: $table.volta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anotacoes => $composableBuilder(
    column: $table.anotacoes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get conferidaEm => $composableBuilder(
    column: $table.conferidaEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lembrarDepois => $composableBuilder(
    column: $table.lembrarDepois,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ViagensTableAnnotationComposer
    extends Composer<_$Banco, $ViagensTable> {
  $$ViagensTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get destino =>
      $composableBuilder(column: $table.destino, builder: (column) => column);

  GeneratedColumn<DateTime> get ida =>
      $composableBuilder(column: $table.ida, builder: (column) => column);

  GeneratedColumn<DateTime> get volta =>
      $composableBuilder(column: $table.volta, builder: (column) => column);

  GeneratedColumn<String> get anotacoes =>
      $composableBuilder(column: $table.anotacoes, builder: (column) => column);

  GeneratedColumn<DateTime> get conferidaEm => $composableBuilder(
    column: $table.conferidaEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lembrarDepois => $composableBuilder(
    column: $table.lembrarDepois,
    builder: (column) => column,
  );

  Expression<T> malasRefs<T extends Object>(
    Expression<T> Function($$MalasTableAnnotationComposer a) f,
  ) {
    final $$MalasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.malas,
      getReferencedColumn: (t) => t.viagemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MalasTableAnnotationComposer(
            $db: $db,
            $table: $db.malas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ViagensTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $ViagensTable,
          Viagem,
          $$ViagensTableFilterComposer,
          $$ViagensTableOrderingComposer,
          $$ViagensTableAnnotationComposer,
          $$ViagensTableCreateCompanionBuilder,
          $$ViagensTableUpdateCompanionBuilder,
          (Viagem, $$ViagensTableReferences),
          Viagem,
          PrefetchHooks Function({bool malasRefs})
        > {
  $$ViagensTableTableManager(_$Banco db, $ViagensTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ViagensTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ViagensTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ViagensTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> destino = const Value.absent(),
                Value<DateTime> ida = const Value.absent(),
                Value<DateTime> volta = const Value.absent(),
                Value<String?> anotacoes = const Value.absent(),
                Value<DateTime?> conferidaEm = const Value.absent(),
                Value<DateTime?> lembrarDepois = const Value.absent(),
              }) => ViagensCompanion(
                id: id,
                destino: destino,
                ida: ida,
                volta: volta,
                anotacoes: anotacoes,
                conferidaEm: conferidaEm,
                lembrarDepois: lembrarDepois,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> destino = const Value.absent(),
                required DateTime ida,
                required DateTime volta,
                Value<String?> anotacoes = const Value.absent(),
                Value<DateTime?> conferidaEm = const Value.absent(),
                Value<DateTime?> lembrarDepois = const Value.absent(),
              }) => ViagensCompanion.insert(
                id: id,
                destino: destino,
                ida: ida,
                volta: volta,
                anotacoes: anotacoes,
                conferidaEm: conferidaEm,
                lembrarDepois: lembrarDepois,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ViagensTable, Viagem>(table),
                  $$ViagensTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({malasRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (malasRefs) db.malas],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (malasRefs)
                    await $_getPrefetchedDataByColumns<
                      Viagem,
                      $ViagensTable,
                      Mala,
                      $MalasTable
                    >(
                      currentTable: table,
                      referencedTable: $$ViagensTableReferences._malasRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$ViagensTableReferences(db, table, p0).malasRefs,
                      currentColumn: 'id',
                      referencedColumn: 'viagem_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ViagensTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $ViagensTable,
      Viagem,
      $$ViagensTableFilterComposer,
      $$ViagensTableOrderingComposer,
      $$ViagensTableAnnotationComposer,
      $$ViagensTableCreateCompanionBuilder,
      $$ViagensTableUpdateCompanionBuilder,
      (Viagem, $$ViagensTableReferences),
      Viagem,
      PrefetchHooks Function({bool malasRefs})
    >;
typedef $$MalasTableCreateCompanionBuilder = MalasCompanion Function({
  required int viagemId,
  required int remedioId,
  Value<bool> naMala,
  Value<int> rowid,
});
typedef $$MalasTableUpdateCompanionBuilder = MalasCompanion Function({
  Value<int> viagemId,
  Value<int> remedioId,
  Value<bool> naMala,
  Value<int> rowid,
});

final class $$MalasTableReferences
    extends BaseReferences<_$Banco, $MalasTable, Mala> {
  $$MalasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ViagensTable _viagemIdTable(_$Banco db) =>
      db.viagens.createAlias('malas__viagem_id__viagens__id');

  $$ViagensTableProcessedTableManager get viagemId {
    final $_column = $_itemColumn<int>('viagem_id')!;

    final manager = $$ViagensTableTableManager(
      $_db,
      $_db.viagens,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_viagemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RemediosTable _remedioIdTable(_$Banco db) =>
      db.remedios.createAlias('malas__remedio_id__remedios__id');

  $$RemediosTableProcessedTableManager get remedioId {
    final $_column = $_itemColumn<int>('remedio_id')!;

    final manager = $$RemediosTableTableManager(
      $_db,
      $_db.remedios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_remedioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MalasTableFilterComposer extends Composer<_$Banco, $MalasTable> {
  $$MalasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get naMala => $composableBuilder(
    column: $table.naMala,
    builder: (column) => ColumnFilters(column),
  );

  $$ViagensTableFilterComposer get viagemId {
    final $$ViagensTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.viagemId,
      referencedTable: $db.viagens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ViagensTableFilterComposer(
            $db: $db,
            $table: $db.viagens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RemediosTableFilterComposer get remedioId {
    final $$RemediosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.remedioId,
      referencedTable: $db.remedios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemediosTableFilterComposer(
            $db: $db,
            $table: $db.remedios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MalasTableOrderingComposer extends Composer<_$Banco, $MalasTable> {
  $$MalasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get naMala => $composableBuilder(
    column: $table.naMala,
    builder: (column) => ColumnOrderings(column),
  );

  $$ViagensTableOrderingComposer get viagemId {
    final $$ViagensTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.viagemId,
      referencedTable: $db.viagens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ViagensTableOrderingComposer(
            $db: $db,
            $table: $db.viagens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RemediosTableOrderingComposer get remedioId {
    final $$RemediosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.remedioId,
      referencedTable: $db.remedios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemediosTableOrderingComposer(
            $db: $db,
            $table: $db.remedios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MalasTableAnnotationComposer extends Composer<_$Banco, $MalasTable> {
  $$MalasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get naMala =>
      $composableBuilder(column: $table.naMala, builder: (column) => column);

  $$ViagensTableAnnotationComposer get viagemId {
    final $$ViagensTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.viagemId,
      referencedTable: $db.viagens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ViagensTableAnnotationComposer(
            $db: $db,
            $table: $db.viagens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RemediosTableAnnotationComposer get remedioId {
    final $$RemediosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.remedioId,
      referencedTable: $db.remedios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemediosTableAnnotationComposer(
            $db: $db,
            $table: $db.remedios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MalasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $MalasTable,
          Mala,
          $$MalasTableFilterComposer,
          $$MalasTableOrderingComposer,
          $$MalasTableAnnotationComposer,
          $$MalasTableCreateCompanionBuilder,
          $$MalasTableUpdateCompanionBuilder,
          (Mala, $$MalasTableReferences),
          Mala,
          PrefetchHooks Function({bool viagemId, bool remedioId})
        > {
  $$MalasTableTableManager(_$Banco db, $MalasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MalasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MalasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MalasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> viagemId = const Value.absent(),
                Value<int> remedioId = const Value.absent(),
                Value<bool> naMala = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MalasCompanion(
                viagemId: viagemId,
                remedioId: remedioId,
                naMala: naMala,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int viagemId,
                required int remedioId,
                Value<bool> naMala = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MalasCompanion.insert(
                viagemId: viagemId,
                remedioId: remedioId,
                naMala: naMala,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MalasTable, Mala>(table),
                  $$MalasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({viagemId = false, remedioId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (viagemId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.viagemId,
                        referencedTable: $$MalasTableReferences._viagemIdTable(
                          db,
                        ),
                        referencedColumn: $$MalasTableReferences
                            ._viagemIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (remedioId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.remedioId,
                        referencedTable: $$MalasTableReferences._remedioIdTable(
                          db,
                        ),
                        referencedColumn: $$MalasTableReferences
                            ._remedioIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MalasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $MalasTable,
      Mala,
      $$MalasTableFilterComposer,
      $$MalasTableOrderingComposer,
      $$MalasTableAnnotationComposer,
      $$MalasTableCreateCompanionBuilder,
      $$MalasTableUpdateCompanionBuilder,
      (Mala, $$MalasTableReferences),
      Mala,
      PrefetchHooks Function({bool viagemId, bool remedioId})
    >;

class $BancoManager {
  final _$Banco _db;
  $BancoManager(this._db);
  $$RemediosTableTableManager get remedios =>
      $$RemediosTableTableManager(_db, _db.remedios);
  $$ComprasTableTableManager get compras =>
      $$ComprasTableTableManager(_db, _db.compras);
  $$HorariosTableTableManager get horarios =>
      $$HorariosTableTableManager(_db, _db.horarios);
  $$DosesTableTableManager get doses =>
      $$DosesTableTableManager(_db, _db.doses);
  $$DosesExtrasTableTableManager get dosesExtras =>
      $$DosesExtrasTableTableManager(_db, _db.dosesExtras);
  $$AjustesEstoqueTableTableManager get ajustesEstoque =>
      $$AjustesEstoqueTableTableManager(_db, _db.ajustesEstoque);
  $$PreferenciasTableTableManager get preferencias =>
      $$PreferenciasTableTableManager(_db, _db.preferencias);
  $$AdiamentosTableTableManager get adiamentos =>
      $$AdiamentosTableTableManager(_db, _db.adiamentos);
  $$ViagensTableTableManager get viagens =>
      $$ViagensTableTableManager(_db, _db.viagens);
  $$MalasTableTableManager get malas =>
      $$MalasTableTableManager(_db, _db.malas);
}
