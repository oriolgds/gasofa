// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'historical_price_record.dart';

// **************************************************************************
// _IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, invalid_use_of_protected_member, lines_longer_than_80_chars, constant_identifier_names, avoid_js_rounded_ints, no_leading_underscores_for_local_identifiers, require_trailing_commas, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_in_if_null_operators, library_private_types_in_public_api, prefer_const_constructors
// ignore_for_file: type=lint

extension GetHistoricalPriceRecordCollection on Isar {
  IsarCollection<int, HistoricalPriceRecord> get historicalPriceRecords =>
      this.collection();
}

final HistoricalPriceRecordSchema = IsarGeneratedSchema(
  schema: IsarSchema(
    name: 'HistoricalPriceRecord',
    idName: 'id',
    embedded: false,
    properties: [
      IsarPropertySchema(name: 'stationId', type: IsarType.string),
      IsarPropertySchema(name: 'interval', type: IsarType.string),
      IsarPropertySchema(name: 'date', type: IsarType.dateTime),
      IsarPropertySchema(name: 'g95', type: IsarType.double),
      IsarPropertySchema(name: 'g98', type: IsarType.double),
      IsarPropertySchema(name: 'diesel', type: IsarType.double),
      IsarPropertySchema(name: 'dieselB', type: IsarType.double),
      IsarPropertySchema(name: 'dieselPremium', type: IsarType.double),
      IsarPropertySchema(name: 'glp', type: IsarType.double),
      IsarPropertySchema(name: 'gnc', type: IsarType.double),
      IsarPropertySchema(name: 'gasoilCalefaccio', type: IsarType.double),
    ],
    indexes: [
      IsarIndexSchema(
        name: 'stationId_interval',
        properties: ["stationId", "interval"],
        unique: false,
        hash: true,
      ),
    ],
  ),
  converter: IsarObjectConverter<int, HistoricalPriceRecord>(
    serialize: serializeHistoricalPriceRecord,
    deserialize: deserializeHistoricalPriceRecord,
    deserializeProperty: deserializeHistoricalPriceRecordProp,
  ),
  getEmbeddedSchemas: () => [],
);

@isarProtected
int serializeHistoricalPriceRecord(
  IsarWriter writer,
  HistoricalPriceRecord object,
) {
  IsarCore.writeString(writer, 1, object.stationId);
  IsarCore.writeString(writer, 2, object.interval);
  IsarCore.writeLong(writer, 3, object.date.toUtc().microsecondsSinceEpoch);
  IsarCore.writeDouble(writer, 4, object.g95 ?? double.nan);
  IsarCore.writeDouble(writer, 5, object.g98 ?? double.nan);
  IsarCore.writeDouble(writer, 6, object.diesel ?? double.nan);
  IsarCore.writeDouble(writer, 7, object.dieselB ?? double.nan);
  IsarCore.writeDouble(writer, 8, object.dieselPremium ?? double.nan);
  IsarCore.writeDouble(writer, 9, object.glp ?? double.nan);
  IsarCore.writeDouble(writer, 10, object.gnc ?? double.nan);
  IsarCore.writeDouble(writer, 11, object.gasoilCalefaccio ?? double.nan);
  return object.id;
}

@isarProtected
HistoricalPriceRecord deserializeHistoricalPriceRecord(IsarReader reader) {
  final object = HistoricalPriceRecord();
  object.id = IsarCore.readId(reader);
  object.stationId = IsarCore.readString(reader, 1) ?? '';
  object.interval = IsarCore.readString(reader, 2) ?? '';
  {
    final value = IsarCore.readLong(reader, 3);
    if (value == -9223372036854775808) {
      object.date = DateTime.fromMillisecondsSinceEpoch(
        0,
        isUtc: true,
      ).toLocal();
    } else {
      object.date = DateTime.fromMicrosecondsSinceEpoch(
        value,
        isUtc: true,
      ).toLocal();
    }
  }
  {
    final value = IsarCore.readDouble(reader, 4);
    if (value.isNaN) {
      object.g95 = null;
    } else {
      object.g95 = value;
    }
  }
  {
    final value = IsarCore.readDouble(reader, 5);
    if (value.isNaN) {
      object.g98 = null;
    } else {
      object.g98 = value;
    }
  }
  {
    final value = IsarCore.readDouble(reader, 6);
    if (value.isNaN) {
      object.diesel = null;
    } else {
      object.diesel = value;
    }
  }
  {
    final value = IsarCore.readDouble(reader, 7);
    if (value.isNaN) {
      object.dieselB = null;
    } else {
      object.dieselB = value;
    }
  }
  {
    final value = IsarCore.readDouble(reader, 8);
    if (value.isNaN) {
      object.dieselPremium = null;
    } else {
      object.dieselPremium = value;
    }
  }
  {
    final value = IsarCore.readDouble(reader, 9);
    if (value.isNaN) {
      object.glp = null;
    } else {
      object.glp = value;
    }
  }
  {
    final value = IsarCore.readDouble(reader, 10);
    if (value.isNaN) {
      object.gnc = null;
    } else {
      object.gnc = value;
    }
  }
  {
    final value = IsarCore.readDouble(reader, 11);
    if (value.isNaN) {
      object.gasoilCalefaccio = null;
    } else {
      object.gasoilCalefaccio = value;
    }
  }
  return object;
}

@isarProtected
dynamic deserializeHistoricalPriceRecordProp(IsarReader reader, int property) {
  switch (property) {
    case 0:
      return IsarCore.readId(reader);
    case 1:
      return IsarCore.readString(reader, 1) ?? '';
    case 2:
      return IsarCore.readString(reader, 2) ?? '';
    case 3:
      {
        final value = IsarCore.readLong(reader, 3);
        if (value == -9223372036854775808) {
          return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true).toLocal();
        } else {
          return DateTime.fromMicrosecondsSinceEpoch(
            value,
            isUtc: true,
          ).toLocal();
        }
      }
    case 4:
      {
        final value = IsarCore.readDouble(reader, 4);
        if (value.isNaN) {
          return null;
        } else {
          return value;
        }
      }
    case 5:
      {
        final value = IsarCore.readDouble(reader, 5);
        if (value.isNaN) {
          return null;
        } else {
          return value;
        }
      }
    case 6:
      {
        final value = IsarCore.readDouble(reader, 6);
        if (value.isNaN) {
          return null;
        } else {
          return value;
        }
      }
    case 7:
      {
        final value = IsarCore.readDouble(reader, 7);
        if (value.isNaN) {
          return null;
        } else {
          return value;
        }
      }
    case 8:
      {
        final value = IsarCore.readDouble(reader, 8);
        if (value.isNaN) {
          return null;
        } else {
          return value;
        }
      }
    case 9:
      {
        final value = IsarCore.readDouble(reader, 9);
        if (value.isNaN) {
          return null;
        } else {
          return value;
        }
      }
    case 10:
      {
        final value = IsarCore.readDouble(reader, 10);
        if (value.isNaN) {
          return null;
        } else {
          return value;
        }
      }
    case 11:
      {
        final value = IsarCore.readDouble(reader, 11);
        if (value.isNaN) {
          return null;
        } else {
          return value;
        }
      }
    default:
      throw ArgumentError('Unknown property: $property');
  }
}

sealed class _HistoricalPriceRecordUpdate {
  bool call({
    required int id,
    String? stationId,
    String? interval,
    DateTime? date,
    double? g95,
    double? g98,
    double? diesel,
    double? dieselB,
    double? dieselPremium,
    double? glp,
    double? gnc,
    double? gasoilCalefaccio,
  });
}

class _HistoricalPriceRecordUpdateImpl implements _HistoricalPriceRecordUpdate {
  const _HistoricalPriceRecordUpdateImpl(this.collection);

  final IsarCollection<int, HistoricalPriceRecord> collection;

  @override
  bool call({
    required int id,
    Object? stationId = ignore,
    Object? interval = ignore,
    Object? date = ignore,
    Object? g95 = ignore,
    Object? g98 = ignore,
    Object? diesel = ignore,
    Object? dieselB = ignore,
    Object? dieselPremium = ignore,
    Object? glp = ignore,
    Object? gnc = ignore,
    Object? gasoilCalefaccio = ignore,
  }) {
    return collection.updateProperties(
          [id],
          {
            if (stationId != ignore) 1: stationId as String?,
            if (interval != ignore) 2: interval as String?,
            if (date != ignore) 3: date as DateTime?,
            if (g95 != ignore) 4: g95 as double?,
            if (g98 != ignore) 5: g98 as double?,
            if (diesel != ignore) 6: diesel as double?,
            if (dieselB != ignore) 7: dieselB as double?,
            if (dieselPremium != ignore) 8: dieselPremium as double?,
            if (glp != ignore) 9: glp as double?,
            if (gnc != ignore) 10: gnc as double?,
            if (gasoilCalefaccio != ignore) 11: gasoilCalefaccio as double?,
          },
        ) >
        0;
  }
}

sealed class _HistoricalPriceRecordUpdateAll {
  int call({
    required List<int> id,
    String? stationId,
    String? interval,
    DateTime? date,
    double? g95,
    double? g98,
    double? diesel,
    double? dieselB,
    double? dieselPremium,
    double? glp,
    double? gnc,
    double? gasoilCalefaccio,
  });
}

class _HistoricalPriceRecordUpdateAllImpl
    implements _HistoricalPriceRecordUpdateAll {
  const _HistoricalPriceRecordUpdateAllImpl(this.collection);

  final IsarCollection<int, HistoricalPriceRecord> collection;

  @override
  int call({
    required List<int> id,
    Object? stationId = ignore,
    Object? interval = ignore,
    Object? date = ignore,
    Object? g95 = ignore,
    Object? g98 = ignore,
    Object? diesel = ignore,
    Object? dieselB = ignore,
    Object? dieselPremium = ignore,
    Object? glp = ignore,
    Object? gnc = ignore,
    Object? gasoilCalefaccio = ignore,
  }) {
    return collection.updateProperties(id, {
      if (stationId != ignore) 1: stationId as String?,
      if (interval != ignore) 2: interval as String?,
      if (date != ignore) 3: date as DateTime?,
      if (g95 != ignore) 4: g95 as double?,
      if (g98 != ignore) 5: g98 as double?,
      if (diesel != ignore) 6: diesel as double?,
      if (dieselB != ignore) 7: dieselB as double?,
      if (dieselPremium != ignore) 8: dieselPremium as double?,
      if (glp != ignore) 9: glp as double?,
      if (gnc != ignore) 10: gnc as double?,
      if (gasoilCalefaccio != ignore) 11: gasoilCalefaccio as double?,
    });
  }
}

extension HistoricalPriceRecordUpdate
    on IsarCollection<int, HistoricalPriceRecord> {
  _HistoricalPriceRecordUpdate get update =>
      _HistoricalPriceRecordUpdateImpl(this);

  _HistoricalPriceRecordUpdateAll get updateAll =>
      _HistoricalPriceRecordUpdateAllImpl(this);
}

sealed class _HistoricalPriceRecordQueryUpdate {
  int call({
    String? stationId,
    String? interval,
    DateTime? date,
    double? g95,
    double? g98,
    double? diesel,
    double? dieselB,
    double? dieselPremium,
    double? glp,
    double? gnc,
    double? gasoilCalefaccio,
  });
}

class _HistoricalPriceRecordQueryUpdateImpl
    implements _HistoricalPriceRecordQueryUpdate {
  const _HistoricalPriceRecordQueryUpdateImpl(this.query, {this.limit});

  final IsarQuery<HistoricalPriceRecord> query;
  final int? limit;

  @override
  int call({
    Object? stationId = ignore,
    Object? interval = ignore,
    Object? date = ignore,
    Object? g95 = ignore,
    Object? g98 = ignore,
    Object? diesel = ignore,
    Object? dieselB = ignore,
    Object? dieselPremium = ignore,
    Object? glp = ignore,
    Object? gnc = ignore,
    Object? gasoilCalefaccio = ignore,
  }) {
    return query.updateProperties(limit: limit, {
      if (stationId != ignore) 1: stationId as String?,
      if (interval != ignore) 2: interval as String?,
      if (date != ignore) 3: date as DateTime?,
      if (g95 != ignore) 4: g95 as double?,
      if (g98 != ignore) 5: g98 as double?,
      if (diesel != ignore) 6: diesel as double?,
      if (dieselB != ignore) 7: dieselB as double?,
      if (dieselPremium != ignore) 8: dieselPremium as double?,
      if (glp != ignore) 9: glp as double?,
      if (gnc != ignore) 10: gnc as double?,
      if (gasoilCalefaccio != ignore) 11: gasoilCalefaccio as double?,
    });
  }
}

extension HistoricalPriceRecordQueryUpdate on IsarQuery<HistoricalPriceRecord> {
  _HistoricalPriceRecordQueryUpdate get updateFirst =>
      _HistoricalPriceRecordQueryUpdateImpl(this, limit: 1);

  _HistoricalPriceRecordQueryUpdate get updateAll =>
      _HistoricalPriceRecordQueryUpdateImpl(this);
}

class _HistoricalPriceRecordQueryBuilderUpdateImpl
    implements _HistoricalPriceRecordQueryUpdate {
  const _HistoricalPriceRecordQueryBuilderUpdateImpl(this.query, {this.limit});

  final QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QOperations>
  query;
  final int? limit;

  @override
  int call({
    Object? stationId = ignore,
    Object? interval = ignore,
    Object? date = ignore,
    Object? g95 = ignore,
    Object? g98 = ignore,
    Object? diesel = ignore,
    Object? dieselB = ignore,
    Object? dieselPremium = ignore,
    Object? glp = ignore,
    Object? gnc = ignore,
    Object? gasoilCalefaccio = ignore,
  }) {
    final q = query.build();
    try {
      return q.updateProperties(limit: limit, {
        if (stationId != ignore) 1: stationId as String?,
        if (interval != ignore) 2: interval as String?,
        if (date != ignore) 3: date as DateTime?,
        if (g95 != ignore) 4: g95 as double?,
        if (g98 != ignore) 5: g98 as double?,
        if (diesel != ignore) 6: diesel as double?,
        if (dieselB != ignore) 7: dieselB as double?,
        if (dieselPremium != ignore) 8: dieselPremium as double?,
        if (glp != ignore) 9: glp as double?,
        if (gnc != ignore) 10: gnc as double?,
        if (gasoilCalefaccio != ignore) 11: gasoilCalefaccio as double?,
      });
    } finally {
      q.close();
    }
  }
}

extension HistoricalPriceRecordQueryBuilderUpdate
    on QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QOperations> {
  _HistoricalPriceRecordQueryUpdate get updateFirst =>
      _HistoricalPriceRecordQueryBuilderUpdateImpl(this, limit: 1);

  _HistoricalPriceRecordQueryUpdate get updateAll =>
      _HistoricalPriceRecordQueryBuilderUpdateImpl(this);
}

extension HistoricalPriceRecordQueryFilter
    on
        QueryBuilder<
          HistoricalPriceRecord,
          HistoricalPriceRecord,
          QFilterCondition
        > {
  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  idEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  idGreaterThan(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  idGreaterThanOrEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  idLessThan(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(LessCondition(property: 0, value: value));
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  idLessThanOrEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  idBetween(int lower, int upper) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(property: 0, lower: lower, upper: upper),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  stationIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 1, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  stationIdGreaterThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  stationIdGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  stationIdLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 1, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  stationIdLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  stationIdBetween(String lower, String upper, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 1,
          lower: lower,
          upper: upper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  stationIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        StartsWithCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  stationIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EndsWithCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  stationIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        ContainsCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  stationIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        MatchesCondition(
          property: 1,
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  stationIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 1, value: ''),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  stationIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 1, value: ''),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  intervalEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 2, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  intervalGreaterThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  intervalGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  intervalLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 2, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  intervalLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  intervalBetween(String lower, String upper, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 2,
          lower: lower,
          upper: upper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  intervalStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        StartsWithCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  intervalEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EndsWithCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  intervalContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        ContainsCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  intervalMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        MatchesCondition(
          property: 2,
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  intervalIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 2, value: ''),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  intervalIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 2, value: ''),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dateEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 3, value: value),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dateGreaterThan(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 3, value: value),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dateGreaterThanOrEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 3, value: value),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dateLessThan(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(LessCondition(property: 3, value: value));
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dateLessThanOrEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 3, value: value),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dateBetween(DateTime lower, DateTime upper) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(property: 3, lower: lower, upper: upper),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  g95IsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const IsNullCondition(property: 4));
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  g95IsNotNull() {
    return QueryBuilder.apply(not(), (query) {
      return query.addFilterCondition(const IsNullCondition(property: 4));
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  g95EqualTo(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 4, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  g95GreaterThan(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 4, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  g95GreaterThanOrEqualTo(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 4, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  g95LessThan(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 4, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  g95LessThanOrEqualTo(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 4, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  g95Between(double? lower, double? upper, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 4,
          lower: lower,
          upper: upper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  g98IsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const IsNullCondition(property: 5));
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  g98IsNotNull() {
    return QueryBuilder.apply(not(), (query) {
      return query.addFilterCondition(const IsNullCondition(property: 5));
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  g98EqualTo(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 5, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  g98GreaterThan(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 5, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  g98GreaterThanOrEqualTo(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 5, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  g98LessThan(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 5, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  g98LessThanOrEqualTo(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 5, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  g98Between(double? lower, double? upper, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 5,
          lower: lower,
          upper: upper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const IsNullCondition(property: 6));
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselIsNotNull() {
    return QueryBuilder.apply(not(), (query) {
      return query.addFilterCondition(const IsNullCondition(property: 6));
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselEqualTo(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 6, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselGreaterThan(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 6, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselGreaterThanOrEqualTo(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 6, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselLessThan(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 6, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselLessThanOrEqualTo(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 6, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselBetween(
    double? lower,
    double? upper, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 6,
          lower: lower,
          upper: upper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselBIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const IsNullCondition(property: 7));
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselBIsNotNull() {
    return QueryBuilder.apply(not(), (query) {
      return query.addFilterCondition(const IsNullCondition(property: 7));
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselBEqualTo(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 7, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselBGreaterThan(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 7, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselBGreaterThanOrEqualTo(
    double? value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 7, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselBLessThan(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 7, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselBLessThanOrEqualTo(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 7, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselBBetween(
    double? lower,
    double? upper, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 7,
          lower: lower,
          upper: upper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselPremiumIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const IsNullCondition(property: 8));
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselPremiumIsNotNull() {
    return QueryBuilder.apply(not(), (query) {
      return query.addFilterCondition(const IsNullCondition(property: 8));
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselPremiumEqualTo(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 8, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselPremiumGreaterThan(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 8, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselPremiumGreaterThanOrEqualTo(
    double? value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 8, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselPremiumLessThan(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 8, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselPremiumLessThanOrEqualTo(
    double? value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 8, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselPremiumBetween(
    double? lower,
    double? upper, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 8,
          lower: lower,
          upper: upper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  glpIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const IsNullCondition(property: 9));
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  glpIsNotNull() {
    return QueryBuilder.apply(not(), (query) {
      return query.addFilterCondition(const IsNullCondition(property: 9));
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  glpEqualTo(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 9, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  glpGreaterThan(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 9, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  glpGreaterThanOrEqualTo(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 9, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  glpLessThan(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 9, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  glpLessThanOrEqualTo(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 9, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  glpBetween(double? lower, double? upper, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 9,
          lower: lower,
          upper: upper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  gncIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const IsNullCondition(property: 10));
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  gncIsNotNull() {
    return QueryBuilder.apply(not(), (query) {
      return query.addFilterCondition(const IsNullCondition(property: 10));
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  gncEqualTo(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 10, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  gncGreaterThan(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 10, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  gncGreaterThanOrEqualTo(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 10, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  gncLessThan(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 10, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  gncLessThanOrEqualTo(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 10, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  gncBetween(double? lower, double? upper, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 10,
          lower: lower,
          upper: upper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  gasoilCalefaccioIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const IsNullCondition(property: 11));
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  gasoilCalefaccioIsNotNull() {
    return QueryBuilder.apply(not(), (query) {
      return query.addFilterCondition(const IsNullCondition(property: 11));
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  gasoilCalefaccioEqualTo(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 11, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  gasoilCalefaccioGreaterThan(
    double? value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 11, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  gasoilCalefaccioGreaterThanOrEqualTo(
    double? value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 11, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  gasoilCalefaccioLessThan(double? value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 11, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  gasoilCalefaccioLessThanOrEqualTo(
    double? value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 11, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  gasoilCalefaccioBetween(
    double? lower,
    double? upper, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 11,
          lower: lower,
          upper: upper,

          epsilon: epsilon,
        ),
      );
    });
  }
}

extension HistoricalPriceRecordQueryObject
    on
        QueryBuilder<
          HistoricalPriceRecord,
          HistoricalPriceRecord,
          QFilterCondition
        > {}

extension HistoricalPriceRecordQuerySortBy
    on QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QSortBy> {
  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByStationId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByStationIdDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByInterval({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByIntervalDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, sort: Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByG95() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByG95Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4, sort: Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByG98() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(5);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByG98Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(5, sort: Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByDiesel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(6);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByDieselDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(6, sort: Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByDieselB() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(7);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByDieselBDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(7, sort: Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByDieselPremium() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(8);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByDieselPremiumDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(8, sort: Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByGlp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(9);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByGlpDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(9, sort: Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByGnc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(10);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByGncDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(10, sort: Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByGasoilCalefaccio() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(11);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByGasoilCalefaccioDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(11, sort: Sort.desc);
    });
  }
}

extension HistoricalPriceRecordQuerySortThenBy
    on QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QSortThenBy> {
  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByStationId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByStationIdDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByInterval({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByIntervalDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, sort: Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByG95() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByG95Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4, sort: Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByG98() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(5);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByG98Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(5, sort: Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByDiesel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(6);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByDieselDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(6, sort: Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByDieselB() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(7);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByDieselBDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(7, sort: Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByDieselPremium() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(8);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByDieselPremiumDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(8, sort: Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByGlp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(9);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByGlpDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(9, sort: Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByGnc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(10);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByGncDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(10, sort: Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByGasoilCalefaccio() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(11);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByGasoilCalefaccioDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(11, sort: Sort.desc);
    });
  }
}

extension HistoricalPriceRecordQueryWhereDistinct
    on QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QDistinct> {
  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterDistinct>
  distinctByStationId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterDistinct>
  distinctByInterval({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(2, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterDistinct>
  distinctByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(3);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterDistinct>
  distinctByG95() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(4);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterDistinct>
  distinctByG98() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(5);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterDistinct>
  distinctByDiesel() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(6);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterDistinct>
  distinctByDieselB() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(7);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterDistinct>
  distinctByDieselPremium() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(8);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterDistinct>
  distinctByGlp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(9);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterDistinct>
  distinctByGnc() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(10);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterDistinct>
  distinctByGasoilCalefaccio() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(11);
    });
  }
}

extension HistoricalPriceRecordQueryProperty1
    on QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QProperty> {
  QueryBuilder<HistoricalPriceRecord, int, QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<HistoricalPriceRecord, String, QAfterProperty>
  stationIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<HistoricalPriceRecord, String, QAfterProperty>
  intervalProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<HistoricalPriceRecord, DateTime, QAfterProperty> dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<HistoricalPriceRecord, double?, QAfterProperty> g95Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }

  QueryBuilder<HistoricalPriceRecord, double?, QAfterProperty> g98Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(5);
    });
  }

  QueryBuilder<HistoricalPriceRecord, double?, QAfterProperty>
  dieselProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(6);
    });
  }

  QueryBuilder<HistoricalPriceRecord, double?, QAfterProperty>
  dieselBProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(7);
    });
  }

  QueryBuilder<HistoricalPriceRecord, double?, QAfterProperty>
  dieselPremiumProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(8);
    });
  }

  QueryBuilder<HistoricalPriceRecord, double?, QAfterProperty> glpProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(9);
    });
  }

  QueryBuilder<HistoricalPriceRecord, double?, QAfterProperty> gncProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(10);
    });
  }

  QueryBuilder<HistoricalPriceRecord, double?, QAfterProperty>
  gasoilCalefaccioProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(11);
    });
  }
}

extension HistoricalPriceRecordQueryProperty2<R>
    on QueryBuilder<HistoricalPriceRecord, R, QAfterProperty> {
  QueryBuilder<HistoricalPriceRecord, (R, int), QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R, String), QAfterProperty>
  stationIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R, String), QAfterProperty>
  intervalProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R, DateTime), QAfterProperty>
  dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R, double?), QAfterProperty>
  g95Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R, double?), QAfterProperty>
  g98Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(5);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R, double?), QAfterProperty>
  dieselProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(6);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R, double?), QAfterProperty>
  dieselBProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(7);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R, double?), QAfterProperty>
  dieselPremiumProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(8);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R, double?), QAfterProperty>
  glpProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(9);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R, double?), QAfterProperty>
  gncProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(10);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R, double?), QAfterProperty>
  gasoilCalefaccioProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(11);
    });
  }
}

extension HistoricalPriceRecordQueryProperty3<R1, R2>
    on QueryBuilder<HistoricalPriceRecord, (R1, R2), QAfterProperty> {
  QueryBuilder<HistoricalPriceRecord, (R1, R2, int), QOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R1, R2, String), QOperations>
  stationIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R1, R2, String), QOperations>
  intervalProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R1, R2, DateTime), QOperations>
  dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R1, R2, double?), QOperations>
  g95Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R1, R2, double?), QOperations>
  g98Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(5);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R1, R2, double?), QOperations>
  dieselProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(6);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R1, R2, double?), QOperations>
  dieselBProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(7);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R1, R2, double?), QOperations>
  dieselPremiumProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(8);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R1, R2, double?), QOperations>
  glpProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(9);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R1, R2, double?), QOperations>
  gncProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(10);
    });
  }

  QueryBuilder<HistoricalPriceRecord, (R1, R2, double?), QOperations>
  gasoilCalefaccioProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(11);
    });
  }
}
