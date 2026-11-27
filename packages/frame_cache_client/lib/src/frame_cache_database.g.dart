// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'frame_cache_database.dart';

// ignore_for_file: type=lint
class $CachedShowsTable extends CachedShows
    with TableInfo<$CachedShowsTable, CachedShow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedShowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seriesIdMeta = const VerificationMeta(
    'seriesId',
  );
  @override
  late final GeneratedColumn<String> seriesId = GeneratedColumn<String>(
    'series_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localeMeta = const VerificationMeta('locale');
  @override
  late final GeneratedColumn<String> locale = GeneratedColumn<String>(
    'locale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    seriesId,
    locale,
    payloadJson,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_shows';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedShow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('series_id')) {
      context.handle(
        _seriesIdMeta,
        seriesId.isAcceptableOrUnknown(data['series_id']!, _seriesIdMeta),
      );
    } else if (isInserting) {
      context.missing(_seriesIdMeta);
    }
    if (data.containsKey('locale')) {
      context.handle(
        _localeMeta,
        locale.isAcceptableOrUnknown(data['locale']!, _localeMeta),
      );
    } else if (isInserting) {
      context.missing(_localeMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seriesId};
  @override
  CachedShow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedShow(
      seriesId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}series_id'],
      )!,
      locale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $CachedShowsTable createAlias(String alias) {
    return $CachedShowsTable(attachedDatabase, alias);
  }
}

class CachedShow extends DataClass implements Insertable<CachedShow> {
  /// Unique TMDB series ID (e.g. `'1396'`).
  final String seriesId;

  /// Language code / locale of the cached payload (e.g. `'en-US'`).
  final String locale;

  /// Raw JSON string representing the show details payload.
  final String payloadJson;

  /// Timestamp when this entry was written or refreshed.
  final DateTime cachedAt;
  const CachedShow({
    required this.seriesId,
    required this.locale,
    required this.payloadJson,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['series_id'] = Variable<String>(seriesId);
    map['locale'] = Variable<String>(locale);
    map['payload_json'] = Variable<String>(payloadJson);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedShowsCompanion toCompanion(bool nullToAbsent) {
    return CachedShowsCompanion(
      seriesId: Value(seriesId),
      locale: Value(locale),
      payloadJson: Value(payloadJson),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedShow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedShow(
      seriesId: serializer.fromJson<String>(json['seriesId']),
      locale: serializer.fromJson<String>(json['locale']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seriesId': serializer.toJson<String>(seriesId),
      'locale': serializer.toJson<String>(locale),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedShow copyWith({
    String? seriesId,
    String? locale,
    String? payloadJson,
    DateTime? cachedAt,
  }) => CachedShow(
    seriesId: seriesId ?? this.seriesId,
    locale: locale ?? this.locale,
    payloadJson: payloadJson ?? this.payloadJson,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  CachedShow copyWithCompanion(CachedShowsCompanion data) {
    return CachedShow(
      seriesId: data.seriesId.present ? data.seriesId.value : this.seriesId,
      locale: data.locale.present ? data.locale.value : this.locale,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedShow(')
          ..write('seriesId: $seriesId, ')
          ..write('locale: $locale, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seriesId, locale, payloadJson, cachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedShow &&
          other.seriesId == this.seriesId &&
          other.locale == this.locale &&
          other.payloadJson == this.payloadJson &&
          other.cachedAt == this.cachedAt);
}

class CachedShowsCompanion extends UpdateCompanion<CachedShow> {
  final Value<String> seriesId;
  final Value<String> locale;
  final Value<String> payloadJson;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const CachedShowsCompanion({
    this.seriesId = const Value.absent(),
    this.locale = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedShowsCompanion.insert({
    required String seriesId,
    required String locale,
    required String payloadJson,
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  }) : seriesId = Value(seriesId),
       locale = Value(locale),
       payloadJson = Value(payloadJson),
       cachedAt = Value(cachedAt);
  static Insertable<CachedShow> custom({
    Expression<String>? seriesId,
    Expression<String>? locale,
    Expression<String>? payloadJson,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (seriesId != null) 'series_id': seriesId,
      if (locale != null) 'locale': locale,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedShowsCompanion copyWith({
    Value<String>? seriesId,
    Value<String>? locale,
    Value<String>? payloadJson,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return CachedShowsCompanion(
      seriesId: seriesId ?? this.seriesId,
      locale: locale ?? this.locale,
      payloadJson: payloadJson ?? this.payloadJson,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seriesId.present) {
      map['series_id'] = Variable<String>(seriesId.value);
    }
    if (locale.present) {
      map['locale'] = Variable<String>(locale.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedShowsCompanion(')
          ..write('seriesId: $seriesId, ')
          ..write('locale: $locale, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedSeasonsTable extends CachedSeasons
    with TableInfo<$CachedSeasonsTable, CachedSeason> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedSeasonsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cacheKeyMeta = const VerificationMeta(
    'cacheKey',
  );
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
    'cache_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seriesIdMeta = const VerificationMeta(
    'seriesId',
  );
  @override
  late final GeneratedColumn<String> seriesId = GeneratedColumn<String>(
    'series_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seasonNumberMeta = const VerificationMeta(
    'seasonNumber',
  );
  @override
  late final GeneratedColumn<int> seasonNumber = GeneratedColumn<int>(
    'season_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    cacheKey,
    seriesId,
    seasonNumber,
    payloadJson,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_seasons';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedSeason> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cache_key')) {
      context.handle(
        _cacheKeyMeta,
        cacheKey.isAcceptableOrUnknown(data['cache_key']!, _cacheKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
    }
    if (data.containsKey('series_id')) {
      context.handle(
        _seriesIdMeta,
        seriesId.isAcceptableOrUnknown(data['series_id']!, _seriesIdMeta),
      );
    } else if (isInserting) {
      context.missing(_seriesIdMeta);
    }
    if (data.containsKey('season_number')) {
      context.handle(
        _seasonNumberMeta,
        seasonNumber.isAcceptableOrUnknown(
          data['season_number']!,
          _seasonNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_seasonNumberMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cacheKey};
  @override
  CachedSeason map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedSeason(
      cacheKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cache_key'],
      )!,
      seriesId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}series_id'],
      )!,
      seasonNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}season_number'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $CachedSeasonsTable createAlias(String alias) {
    return $CachedSeasonsTable(attachedDatabase, alias);
  }
}

class CachedSeason extends DataClass implements Insertable<CachedSeason> {
  /// Unique cache key formatted as `'${seriesId}_S${seasonNumber}_$locale'`.
  final String cacheKey;

  /// TMDB series ID (e.g. `'1396'`).
  final String seriesId;

  /// Season number (e.g. `1`, `0` for Specials).
  final int seasonNumber;

  /// Raw JSON string representing the season details payload.
  final String payloadJson;

  /// Timestamp when this entry was written or refreshed.
  final DateTime cachedAt;
  const CachedSeason({
    required this.cacheKey,
    required this.seriesId,
    required this.seasonNumber,
    required this.payloadJson,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cache_key'] = Variable<String>(cacheKey);
    map['series_id'] = Variable<String>(seriesId);
    map['season_number'] = Variable<int>(seasonNumber);
    map['payload_json'] = Variable<String>(payloadJson);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedSeasonsCompanion toCompanion(bool nullToAbsent) {
    return CachedSeasonsCompanion(
      cacheKey: Value(cacheKey),
      seriesId: Value(seriesId),
      seasonNumber: Value(seasonNumber),
      payloadJson: Value(payloadJson),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedSeason.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedSeason(
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      seriesId: serializer.fromJson<String>(json['seriesId']),
      seasonNumber: serializer.fromJson<int>(json['seasonNumber']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cacheKey': serializer.toJson<String>(cacheKey),
      'seriesId': serializer.toJson<String>(seriesId),
      'seasonNumber': serializer.toJson<int>(seasonNumber),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedSeason copyWith({
    String? cacheKey,
    String? seriesId,
    int? seasonNumber,
    String? payloadJson,
    DateTime? cachedAt,
  }) => CachedSeason(
    cacheKey: cacheKey ?? this.cacheKey,
    seriesId: seriesId ?? this.seriesId,
    seasonNumber: seasonNumber ?? this.seasonNumber,
    payloadJson: payloadJson ?? this.payloadJson,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  CachedSeason copyWithCompanion(CachedSeasonsCompanion data) {
    return CachedSeason(
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      seriesId: data.seriesId.present ? data.seriesId.value : this.seriesId,
      seasonNumber: data.seasonNumber.present
          ? data.seasonNumber.value
          : this.seasonNumber,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedSeason(')
          ..write('cacheKey: $cacheKey, ')
          ..write('seriesId: $seriesId, ')
          ..write('seasonNumber: $seasonNumber, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(cacheKey, seriesId, seasonNumber, payloadJson, cachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedSeason &&
          other.cacheKey == this.cacheKey &&
          other.seriesId == this.seriesId &&
          other.seasonNumber == this.seasonNumber &&
          other.payloadJson == this.payloadJson &&
          other.cachedAt == this.cachedAt);
}

class CachedSeasonsCompanion extends UpdateCompanion<CachedSeason> {
  final Value<String> cacheKey;
  final Value<String> seriesId;
  final Value<int> seasonNumber;
  final Value<String> payloadJson;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const CachedSeasonsCompanion({
    this.cacheKey = const Value.absent(),
    this.seriesId = const Value.absent(),
    this.seasonNumber = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedSeasonsCompanion.insert({
    required String cacheKey,
    required String seriesId,
    required int seasonNumber,
    required String payloadJson,
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  }) : cacheKey = Value(cacheKey),
       seriesId = Value(seriesId),
       seasonNumber = Value(seasonNumber),
       payloadJson = Value(payloadJson),
       cachedAt = Value(cachedAt);
  static Insertable<CachedSeason> custom({
    Expression<String>? cacheKey,
    Expression<String>? seriesId,
    Expression<int>? seasonNumber,
    Expression<String>? payloadJson,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cacheKey != null) 'cache_key': cacheKey,
      if (seriesId != null) 'series_id': seriesId,
      if (seasonNumber != null) 'season_number': seasonNumber,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedSeasonsCompanion copyWith({
    Value<String>? cacheKey,
    Value<String>? seriesId,
    Value<int>? seasonNumber,
    Value<String>? payloadJson,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return CachedSeasonsCompanion(
      cacheKey: cacheKey ?? this.cacheKey,
      seriesId: seriesId ?? this.seriesId,
      seasonNumber: seasonNumber ?? this.seasonNumber,
      payloadJson: payloadJson ?? this.payloadJson,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cacheKey.present) {
      map['cache_key'] = Variable<String>(cacheKey.value);
    }
    if (seriesId.present) {
      map['series_id'] = Variable<String>(seriesId.value);
    }
    if (seasonNumber.present) {
      map['season_number'] = Variable<int>(seasonNumber.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedSeasonsCompanion(')
          ..write('cacheKey: $cacheKey, ')
          ..write('seriesId: $seriesId, ')
          ..write('seasonNumber: $seasonNumber, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedAnimeEnrichmentsTable extends CachedAnimeEnrichments
    with TableInfo<$CachedAnimeEnrichmentsTable, CachedAnimeEnrichment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedAnimeEnrichmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seriesIdMeta = const VerificationMeta(
    'seriesId',
  );
  @override
  late final GeneratedColumn<String> seriesId = GeneratedColumn<String>(
    'series_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [seriesId, payloadJson, cachedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_anime_enrichments';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedAnimeEnrichment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('series_id')) {
      context.handle(
        _seriesIdMeta,
        seriesId.isAcceptableOrUnknown(data['series_id']!, _seriesIdMeta),
      );
    } else if (isInserting) {
      context.missing(_seriesIdMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seriesId};
  @override
  CachedAnimeEnrichment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedAnimeEnrichment(
      seriesId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}series_id'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $CachedAnimeEnrichmentsTable createAlias(String alias) {
    return $CachedAnimeEnrichmentsTable(attachedDatabase, alias);
  }
}

class CachedAnimeEnrichment extends DataClass
    implements Insertable<CachedAnimeEnrichment> {
  /// Unique TMDB series ID.
  final String seriesId;

  /// Raw JSON string representing AniList enrichment payload.
  final String payloadJson;

  /// Timestamp when this entry was written or refreshed.
  final DateTime cachedAt;
  const CachedAnimeEnrichment({
    required this.seriesId,
    required this.payloadJson,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['series_id'] = Variable<String>(seriesId);
    map['payload_json'] = Variable<String>(payloadJson);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedAnimeEnrichmentsCompanion toCompanion(bool nullToAbsent) {
    return CachedAnimeEnrichmentsCompanion(
      seriesId: Value(seriesId),
      payloadJson: Value(payloadJson),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedAnimeEnrichment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedAnimeEnrichment(
      seriesId: serializer.fromJson<String>(json['seriesId']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seriesId': serializer.toJson<String>(seriesId),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedAnimeEnrichment copyWith({
    String? seriesId,
    String? payloadJson,
    DateTime? cachedAt,
  }) => CachedAnimeEnrichment(
    seriesId: seriesId ?? this.seriesId,
    payloadJson: payloadJson ?? this.payloadJson,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  CachedAnimeEnrichment copyWithCompanion(
    CachedAnimeEnrichmentsCompanion data,
  ) {
    return CachedAnimeEnrichment(
      seriesId: data.seriesId.present ? data.seriesId.value : this.seriesId,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedAnimeEnrichment(')
          ..write('seriesId: $seriesId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seriesId, payloadJson, cachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedAnimeEnrichment &&
          other.seriesId == this.seriesId &&
          other.payloadJson == this.payloadJson &&
          other.cachedAt == this.cachedAt);
}

class CachedAnimeEnrichmentsCompanion
    extends UpdateCompanion<CachedAnimeEnrichment> {
  final Value<String> seriesId;
  final Value<String> payloadJson;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const CachedAnimeEnrichmentsCompanion({
    this.seriesId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedAnimeEnrichmentsCompanion.insert({
    required String seriesId,
    required String payloadJson,
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  }) : seriesId = Value(seriesId),
       payloadJson = Value(payloadJson),
       cachedAt = Value(cachedAt);
  static Insertable<CachedAnimeEnrichment> custom({
    Expression<String>? seriesId,
    Expression<String>? payloadJson,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (seriesId != null) 'series_id': seriesId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedAnimeEnrichmentsCompanion copyWith({
    Value<String>? seriesId,
    Value<String>? payloadJson,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return CachedAnimeEnrichmentsCompanion(
      seriesId: seriesId ?? this.seriesId,
      payloadJson: payloadJson ?? this.payloadJson,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seriesId.present) {
      map['series_id'] = Variable<String>(seriesId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedAnimeEnrichmentsCompanion(')
          ..write('seriesId: $seriesId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedAccountsTable extends SavedAccounts
    with TableInfo<$SavedAccountsTable, SavedAccountEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedAccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoUrlMeta = const VerificationMeta(
    'photoUrl',
  );
  @override
  late final GeneratedColumn<String> photoUrl = GeneratedColumn<String>(
    'photo_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _providerIdMeta = const VerificationMeta(
    'providerId',
  );
  @override
  late final GeneratedColumn<String> providerId = GeneratedColumn<String>(
    'provider_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSignedInAtMeta = const VerificationMeta(
    'lastSignedInAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSignedInAt =
      GeneratedColumn<DateTime>(
        'last_signed_in_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    uid,
    email,
    displayName,
    photoUrl,
    providerId,
    lastSignedInAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedAccountEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('photo_url')) {
      context.handle(
        _photoUrlMeta,
        photoUrl.isAcceptableOrUnknown(data['photo_url']!, _photoUrlMeta),
      );
    }
    if (data.containsKey('provider_id')) {
      context.handle(
        _providerIdMeta,
        providerId.isAcceptableOrUnknown(data['provider_id']!, _providerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_providerIdMeta);
    }
    if (data.containsKey('last_signed_in_at')) {
      context.handle(
        _lastSignedInAtMeta,
        lastSignedInAt.isAcceptableOrUnknown(
          data['last_signed_in_at']!,
          _lastSignedInAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSignedInAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uid};
  @override
  SavedAccountEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedAccountEntry(
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      photoUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_url'],
      ),
      providerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_id'],
      )!,
      lastSignedInAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_signed_in_at'],
      )!,
    );
  }

  @override
  $SavedAccountsTable createAlias(String alias) {
    return $SavedAccountsTable(attachedDatabase, alias);
  }
}

class SavedAccountEntry extends DataClass
    implements Insertable<SavedAccountEntry> {
  /// Unique Firebase Auth user ID.
  final String uid;

  /// User's email address.
  final String email;

  /// User's display name.
  final String? displayName;

  /// URL pointing to the user's avatar.
  final String? photoUrl;

  /// Firebase Auth provider ID (e.g. `'password'`, `'google.com'`).
  final String providerId;

  /// Timestamp of the last successful sign-in on this device.
  final DateTime lastSignedInAt;
  const SavedAccountEntry({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    required this.providerId,
    required this.lastSignedInAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uid'] = Variable<String>(uid);
    map['email'] = Variable<String>(email);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    if (!nullToAbsent || photoUrl != null) {
      map['photo_url'] = Variable<String>(photoUrl);
    }
    map['provider_id'] = Variable<String>(providerId);
    map['last_signed_in_at'] = Variable<DateTime>(lastSignedInAt);
    return map;
  }

  SavedAccountsCompanion toCompanion(bool nullToAbsent) {
    return SavedAccountsCompanion(
      uid: Value(uid),
      email: Value(email),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      photoUrl: photoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(photoUrl),
      providerId: Value(providerId),
      lastSignedInAt: Value(lastSignedInAt),
    );
  }

  factory SavedAccountEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedAccountEntry(
      uid: serializer.fromJson<String>(json['uid']),
      email: serializer.fromJson<String>(json['email']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      photoUrl: serializer.fromJson<String?>(json['photoUrl']),
      providerId: serializer.fromJson<String>(json['providerId']),
      lastSignedInAt: serializer.fromJson<DateTime>(json['lastSignedInAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uid': serializer.toJson<String>(uid),
      'email': serializer.toJson<String>(email),
      'displayName': serializer.toJson<String?>(displayName),
      'photoUrl': serializer.toJson<String?>(photoUrl),
      'providerId': serializer.toJson<String>(providerId),
      'lastSignedInAt': serializer.toJson<DateTime>(lastSignedInAt),
    };
  }

  SavedAccountEntry copyWith({
    String? uid,
    String? email,
    Value<String?> displayName = const Value.absent(),
    Value<String?> photoUrl = const Value.absent(),
    String? providerId,
    DateTime? lastSignedInAt,
  }) => SavedAccountEntry(
    uid: uid ?? this.uid,
    email: email ?? this.email,
    displayName: displayName.present ? displayName.value : this.displayName,
    photoUrl: photoUrl.present ? photoUrl.value : this.photoUrl,
    providerId: providerId ?? this.providerId,
    lastSignedInAt: lastSignedInAt ?? this.lastSignedInAt,
  );
  SavedAccountEntry copyWithCompanion(SavedAccountsCompanion data) {
    return SavedAccountEntry(
      uid: data.uid.present ? data.uid.value : this.uid,
      email: data.email.present ? data.email.value : this.email,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      photoUrl: data.photoUrl.present ? data.photoUrl.value : this.photoUrl,
      providerId: data.providerId.present
          ? data.providerId.value
          : this.providerId,
      lastSignedInAt: data.lastSignedInAt.present
          ? data.lastSignedInAt.value
          : this.lastSignedInAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedAccountEntry(')
          ..write('uid: $uid, ')
          ..write('email: $email, ')
          ..write('displayName: $displayName, ')
          ..write('photoUrl: $photoUrl, ')
          ..write('providerId: $providerId, ')
          ..write('lastSignedInAt: $lastSignedInAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uid,
    email,
    displayName,
    photoUrl,
    providerId,
    lastSignedInAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedAccountEntry &&
          other.uid == this.uid &&
          other.email == this.email &&
          other.displayName == this.displayName &&
          other.photoUrl == this.photoUrl &&
          other.providerId == this.providerId &&
          other.lastSignedInAt == this.lastSignedInAt);
}

class SavedAccountsCompanion extends UpdateCompanion<SavedAccountEntry> {
  final Value<String> uid;
  final Value<String> email;
  final Value<String?> displayName;
  final Value<String?> photoUrl;
  final Value<String> providerId;
  final Value<DateTime> lastSignedInAt;
  final Value<int> rowid;
  const SavedAccountsCompanion({
    this.uid = const Value.absent(),
    this.email = const Value.absent(),
    this.displayName = const Value.absent(),
    this.photoUrl = const Value.absent(),
    this.providerId = const Value.absent(),
    this.lastSignedInAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedAccountsCompanion.insert({
    required String uid,
    required String email,
    this.displayName = const Value.absent(),
    this.photoUrl = const Value.absent(),
    required String providerId,
    required DateTime lastSignedInAt,
    this.rowid = const Value.absent(),
  }) : uid = Value(uid),
       email = Value(email),
       providerId = Value(providerId),
       lastSignedInAt = Value(lastSignedInAt);
  static Insertable<SavedAccountEntry> custom({
    Expression<String>? uid,
    Expression<String>? email,
    Expression<String>? displayName,
    Expression<String>? photoUrl,
    Expression<String>? providerId,
    Expression<DateTime>? lastSignedInAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uid != null) 'uid': uid,
      if (email != null) 'email': email,
      if (displayName != null) 'display_name': displayName,
      if (photoUrl != null) 'photo_url': photoUrl,
      if (providerId != null) 'provider_id': providerId,
      if (lastSignedInAt != null) 'last_signed_in_at': lastSignedInAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedAccountsCompanion copyWith({
    Value<String>? uid,
    Value<String>? email,
    Value<String?>? displayName,
    Value<String?>? photoUrl,
    Value<String>? providerId,
    Value<DateTime>? lastSignedInAt,
    Value<int>? rowid,
  }) {
    return SavedAccountsCompanion(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      providerId: providerId ?? this.providerId,
      lastSignedInAt: lastSignedInAt ?? this.lastSignedInAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (photoUrl.present) {
      map['photo_url'] = Variable<String>(photoUrl.value);
    }
    if (providerId.present) {
      map['provider_id'] = Variable<String>(providerId.value);
    }
    if (lastSignedInAt.present) {
      map['last_signed_in_at'] = Variable<DateTime>(lastSignedInAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedAccountsCompanion(')
          ..write('uid: $uid, ')
          ..write('email: $email, ')
          ..write('displayName: $displayName, ')
          ..write('photoUrl: $photoUrl, ')
          ..write('providerId: $providerId, ')
          ..write('lastSignedInAt: $lastSignedInAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$FrameCacheDatabase extends GeneratedDatabase {
  _$FrameCacheDatabase(QueryExecutor e) : super(e);
  $FrameCacheDatabaseManager get managers => $FrameCacheDatabaseManager(this);
  late final $CachedShowsTable cachedShows = $CachedShowsTable(this);
  late final $CachedSeasonsTable cachedSeasons = $CachedSeasonsTable(this);
  late final $CachedAnimeEnrichmentsTable cachedAnimeEnrichments =
      $CachedAnimeEnrichmentsTable(this);
  late final $SavedAccountsTable savedAccounts = $SavedAccountsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cachedShows,
    cachedSeasons,
    cachedAnimeEnrichments,
    savedAccounts,
  ];
}

typedef $$CachedShowsTableCreateCompanionBuilder =
    CachedShowsCompanion Function({
      required String seriesId,
      required String locale,
      required String payloadJson,
      required DateTime cachedAt,
      Value<int> rowid,
    });
typedef $$CachedShowsTableUpdateCompanionBuilder =
    CachedShowsCompanion Function({
      Value<String> seriesId,
      Value<String> locale,
      Value<String> payloadJson,
      Value<DateTime> cachedAt,
      Value<int> rowid,
    });

class $$CachedShowsTableFilterComposer
    extends Composer<_$FrameCacheDatabase, $CachedShowsTable> {
  $$CachedShowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get seriesId => $composableBuilder(
    column: $table.seriesId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedShowsTableOrderingComposer
    extends Composer<_$FrameCacheDatabase, $CachedShowsTable> {
  $$CachedShowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get seriesId => $composableBuilder(
    column: $table.seriesId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedShowsTableAnnotationComposer
    extends Composer<_$FrameCacheDatabase, $CachedShowsTable> {
  $$CachedShowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get seriesId =>
      $composableBuilder(column: $table.seriesId, builder: (column) => column);

  GeneratedColumn<String> get locale =>
      $composableBuilder(column: $table.locale, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedShowsTableTableManager
    extends
        RootTableManager<
          _$FrameCacheDatabase,
          $CachedShowsTable,
          CachedShow,
          $$CachedShowsTableFilterComposer,
          $$CachedShowsTableOrderingComposer,
          $$CachedShowsTableAnnotationComposer,
          $$CachedShowsTableCreateCompanionBuilder,
          $$CachedShowsTableUpdateCompanionBuilder,
          (
            CachedShow,
            BaseReferences<_$FrameCacheDatabase, $CachedShowsTable, CachedShow>,
          ),
          CachedShow,
          PrefetchHooks Function()
        > {
  $$CachedShowsTableTableManager(
    _$FrameCacheDatabase db,
    $CachedShowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedShowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedShowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedShowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> seriesId = const Value.absent(),
                Value<String> locale = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedShowsCompanion(
                seriesId: seriesId,
                locale: locale,
                payloadJson: payloadJson,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String seriesId,
                required String locale,
                required String payloadJson,
                required DateTime cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedShowsCompanion.insert(
                seriesId: seriesId,
                locale: locale,
                payloadJson: payloadJson,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedShowsTable, CachedShow>(table),
                  BaseReferences<
                    _$FrameCacheDatabase,
                    $CachedShowsTable,
                    CachedShow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedShowsTableProcessedTableManager =
    ProcessedTableManager<
      _$FrameCacheDatabase,
      $CachedShowsTable,
      CachedShow,
      $$CachedShowsTableFilterComposer,
      $$CachedShowsTableOrderingComposer,
      $$CachedShowsTableAnnotationComposer,
      $$CachedShowsTableCreateCompanionBuilder,
      $$CachedShowsTableUpdateCompanionBuilder,
      (
        CachedShow,
        BaseReferences<_$FrameCacheDatabase, $CachedShowsTable, CachedShow>,
      ),
      CachedShow,
      PrefetchHooks Function()
    >;
typedef $$CachedSeasonsTableCreateCompanionBuilder =
    CachedSeasonsCompanion Function({
      required String cacheKey,
      required String seriesId,
      required int seasonNumber,
      required String payloadJson,
      required DateTime cachedAt,
      Value<int> rowid,
    });
typedef $$CachedSeasonsTableUpdateCompanionBuilder =
    CachedSeasonsCompanion Function({
      Value<String> cacheKey,
      Value<String> seriesId,
      Value<int> seasonNumber,
      Value<String> payloadJson,
      Value<DateTime> cachedAt,
      Value<int> rowid,
    });

class $$CachedSeasonsTableFilterComposer
    extends Composer<_$FrameCacheDatabase, $CachedSeasonsTable> {
  $$CachedSeasonsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get seriesId => $composableBuilder(
    column: $table.seriesId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seasonNumber => $composableBuilder(
    column: $table.seasonNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedSeasonsTableOrderingComposer
    extends Composer<_$FrameCacheDatabase, $CachedSeasonsTable> {
  $$CachedSeasonsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seriesId => $composableBuilder(
    column: $table.seriesId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seasonNumber => $composableBuilder(
    column: $table.seasonNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedSeasonsTableAnnotationComposer
    extends Composer<_$FrameCacheDatabase, $CachedSeasonsTable> {
  $$CachedSeasonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<String> get seriesId =>
      $composableBuilder(column: $table.seriesId, builder: (column) => column);

  GeneratedColumn<int> get seasonNumber => $composableBuilder(
    column: $table.seasonNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedSeasonsTableTableManager
    extends
        RootTableManager<
          _$FrameCacheDatabase,
          $CachedSeasonsTable,
          CachedSeason,
          $$CachedSeasonsTableFilterComposer,
          $$CachedSeasonsTableOrderingComposer,
          $$CachedSeasonsTableAnnotationComposer,
          $$CachedSeasonsTableCreateCompanionBuilder,
          $$CachedSeasonsTableUpdateCompanionBuilder,
          (
            CachedSeason,
            BaseReferences<
              _$FrameCacheDatabase,
              $CachedSeasonsTable,
              CachedSeason
            >,
          ),
          CachedSeason,
          PrefetchHooks Function()
        > {
  $$CachedSeasonsTableTableManager(
    _$FrameCacheDatabase db,
    $CachedSeasonsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedSeasonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedSeasonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedSeasonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cacheKey = const Value.absent(),
                Value<String> seriesId = const Value.absent(),
                Value<int> seasonNumber = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedSeasonsCompanion(
                cacheKey: cacheKey,
                seriesId: seriesId,
                seasonNumber: seasonNumber,
                payloadJson: payloadJson,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cacheKey,
                required String seriesId,
                required int seasonNumber,
                required String payloadJson,
                required DateTime cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedSeasonsCompanion.insert(
                cacheKey: cacheKey,
                seriesId: seriesId,
                seasonNumber: seasonNumber,
                payloadJson: payloadJson,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedSeasonsTable, CachedSeason>(table),
                  BaseReferences<
                    _$FrameCacheDatabase,
                    $CachedSeasonsTable,
                    CachedSeason
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedSeasonsTableProcessedTableManager =
    ProcessedTableManager<
      _$FrameCacheDatabase,
      $CachedSeasonsTable,
      CachedSeason,
      $$CachedSeasonsTableFilterComposer,
      $$CachedSeasonsTableOrderingComposer,
      $$CachedSeasonsTableAnnotationComposer,
      $$CachedSeasonsTableCreateCompanionBuilder,
      $$CachedSeasonsTableUpdateCompanionBuilder,
      (
        CachedSeason,
        BaseReferences<_$FrameCacheDatabase, $CachedSeasonsTable, CachedSeason>,
      ),
      CachedSeason,
      PrefetchHooks Function()
    >;
typedef $$CachedAnimeEnrichmentsTableCreateCompanionBuilder =
    CachedAnimeEnrichmentsCompanion Function({
      required String seriesId,
      required String payloadJson,
      required DateTime cachedAt,
      Value<int> rowid,
    });
typedef $$CachedAnimeEnrichmentsTableUpdateCompanionBuilder =
    CachedAnimeEnrichmentsCompanion Function({
      Value<String> seriesId,
      Value<String> payloadJson,
      Value<DateTime> cachedAt,
      Value<int> rowid,
    });

class $$CachedAnimeEnrichmentsTableFilterComposer
    extends Composer<_$FrameCacheDatabase, $CachedAnimeEnrichmentsTable> {
  $$CachedAnimeEnrichmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get seriesId => $composableBuilder(
    column: $table.seriesId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedAnimeEnrichmentsTableOrderingComposer
    extends Composer<_$FrameCacheDatabase, $CachedAnimeEnrichmentsTable> {
  $$CachedAnimeEnrichmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get seriesId => $composableBuilder(
    column: $table.seriesId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedAnimeEnrichmentsTableAnnotationComposer
    extends Composer<_$FrameCacheDatabase, $CachedAnimeEnrichmentsTable> {
  $$CachedAnimeEnrichmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get seriesId =>
      $composableBuilder(column: $table.seriesId, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedAnimeEnrichmentsTableTableManager
    extends
        RootTableManager<
          _$FrameCacheDatabase,
          $CachedAnimeEnrichmentsTable,
          CachedAnimeEnrichment,
          $$CachedAnimeEnrichmentsTableFilterComposer,
          $$CachedAnimeEnrichmentsTableOrderingComposer,
          $$CachedAnimeEnrichmentsTableAnnotationComposer,
          $$CachedAnimeEnrichmentsTableCreateCompanionBuilder,
          $$CachedAnimeEnrichmentsTableUpdateCompanionBuilder,
          (
            CachedAnimeEnrichment,
            BaseReferences<
              _$FrameCacheDatabase,
              $CachedAnimeEnrichmentsTable,
              CachedAnimeEnrichment
            >,
          ),
          CachedAnimeEnrichment,
          PrefetchHooks Function()
        > {
  $$CachedAnimeEnrichmentsTableTableManager(
    _$FrameCacheDatabase db,
    $CachedAnimeEnrichmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedAnimeEnrichmentsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CachedAnimeEnrichmentsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedAnimeEnrichmentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> seriesId = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedAnimeEnrichmentsCompanion(
                seriesId: seriesId,
                payloadJson: payloadJson,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String seriesId,
                required String payloadJson,
                required DateTime cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedAnimeEnrichmentsCompanion.insert(
                seriesId: seriesId,
                payloadJson: payloadJson,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $CachedAnimeEnrichmentsTable,
                    CachedAnimeEnrichment
                  >(table),
                  BaseReferences<
                    _$FrameCacheDatabase,
                    $CachedAnimeEnrichmentsTable,
                    CachedAnimeEnrichment
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedAnimeEnrichmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$FrameCacheDatabase,
      $CachedAnimeEnrichmentsTable,
      CachedAnimeEnrichment,
      $$CachedAnimeEnrichmentsTableFilterComposer,
      $$CachedAnimeEnrichmentsTableOrderingComposer,
      $$CachedAnimeEnrichmentsTableAnnotationComposer,
      $$CachedAnimeEnrichmentsTableCreateCompanionBuilder,
      $$CachedAnimeEnrichmentsTableUpdateCompanionBuilder,
      (
        CachedAnimeEnrichment,
        BaseReferences<
          _$FrameCacheDatabase,
          $CachedAnimeEnrichmentsTable,
          CachedAnimeEnrichment
        >,
      ),
      CachedAnimeEnrichment,
      PrefetchHooks Function()
    >;
typedef $$SavedAccountsTableCreateCompanionBuilder =
    SavedAccountsCompanion Function({
      required String uid,
      required String email,
      Value<String?> displayName,
      Value<String?> photoUrl,
      required String providerId,
      required DateTime lastSignedInAt,
      Value<int> rowid,
    });
typedef $$SavedAccountsTableUpdateCompanionBuilder =
    SavedAccountsCompanion Function({
      Value<String> uid,
      Value<String> email,
      Value<String?> displayName,
      Value<String?> photoUrl,
      Value<String> providerId,
      Value<DateTime> lastSignedInAt,
      Value<int> rowid,
    });

class $$SavedAccountsTableFilterComposer
    extends Composer<_$FrameCacheDatabase, $SavedAccountsTable> {
  $$SavedAccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoUrl => $composableBuilder(
    column: $table.photoUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSignedInAt => $composableBuilder(
    column: $table.lastSignedInAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedAccountsTableOrderingComposer
    extends Composer<_$FrameCacheDatabase, $SavedAccountsTable> {
  $$SavedAccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoUrl => $composableBuilder(
    column: $table.photoUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSignedInAt => $composableBuilder(
    column: $table.lastSignedInAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedAccountsTableAnnotationComposer
    extends Composer<_$FrameCacheDatabase, $SavedAccountsTable> {
  $$SavedAccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoUrl =>
      $composableBuilder(column: $table.photoUrl, builder: (column) => column);

  GeneratedColumn<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSignedInAt => $composableBuilder(
    column: $table.lastSignedInAt,
    builder: (column) => column,
  );
}

class $$SavedAccountsTableTableManager
    extends
        RootTableManager<
          _$FrameCacheDatabase,
          $SavedAccountsTable,
          SavedAccountEntry,
          $$SavedAccountsTableFilterComposer,
          $$SavedAccountsTableOrderingComposer,
          $$SavedAccountsTableAnnotationComposer,
          $$SavedAccountsTableCreateCompanionBuilder,
          $$SavedAccountsTableUpdateCompanionBuilder,
          (
            SavedAccountEntry,
            BaseReferences<
              _$FrameCacheDatabase,
              $SavedAccountsTable,
              SavedAccountEntry
            >,
          ),
          SavedAccountEntry,
          PrefetchHooks Function()
        > {
  $$SavedAccountsTableTableManager(
    _$FrameCacheDatabase db,
    $SavedAccountsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedAccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedAccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedAccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uid = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String?> photoUrl = const Value.absent(),
                Value<String> providerId = const Value.absent(),
                Value<DateTime> lastSignedInAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedAccountsCompanion(
                uid: uid,
                email: email,
                displayName: displayName,
                photoUrl: photoUrl,
                providerId: providerId,
                lastSignedInAt: lastSignedInAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uid,
                required String email,
                Value<String?> displayName = const Value.absent(),
                Value<String?> photoUrl = const Value.absent(),
                required String providerId,
                required DateTime lastSignedInAt,
                Value<int> rowid = const Value.absent(),
              }) => SavedAccountsCompanion.insert(
                uid: uid,
                email: email,
                displayName: displayName,
                photoUrl: photoUrl,
                providerId: providerId,
                lastSignedInAt: lastSignedInAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedAccountsTable, SavedAccountEntry>(table),
                  BaseReferences<
                    _$FrameCacheDatabase,
                    $SavedAccountsTable,
                    SavedAccountEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedAccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$FrameCacheDatabase,
      $SavedAccountsTable,
      SavedAccountEntry,
      $$SavedAccountsTableFilterComposer,
      $$SavedAccountsTableOrderingComposer,
      $$SavedAccountsTableAnnotationComposer,
      $$SavedAccountsTableCreateCompanionBuilder,
      $$SavedAccountsTableUpdateCompanionBuilder,
      (
        SavedAccountEntry,
        BaseReferences<
          _$FrameCacheDatabase,
          $SavedAccountsTable,
          SavedAccountEntry
        >,
      ),
      SavedAccountEntry,
      PrefetchHooks Function()
    >;

class $FrameCacheDatabaseManager {
  final _$FrameCacheDatabase _db;
  $FrameCacheDatabaseManager(this._db);
  $$CachedShowsTableTableManager get cachedShows =>
      $$CachedShowsTableTableManager(_db, _db.cachedShows);
  $$CachedSeasonsTableTableManager get cachedSeasons =>
      $$CachedSeasonsTableTableManager(_db, _db.cachedSeasons);
  $$CachedAnimeEnrichmentsTableTableManager get cachedAnimeEnrichments =>
      $$CachedAnimeEnrichmentsTableTableManager(
        _db,
        _db.cachedAnimeEnrichments,
      );
  $$SavedAccountsTableTableManager get savedAccounts =>
      $$SavedAccountsTableTableManager(_db, _db.savedAccounts);
}
