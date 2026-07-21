// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_cache_entity.dart';

// **************************************************************************
// _IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, invalid_use_of_protected_member, lines_longer_than_80_chars, constant_identifier_names, avoid_js_rounded_ints, no_leading_underscores_for_local_identifiers, require_trailing_commas, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_in_if_null_operators, library_private_types_in_public_api, prefer_const_constructors
// ignore_for_file: type=lint

extension GetHistoryCacheEntityCollection on Isar {
  IsarCollection<int, HistoryCacheEntity> get historyCacheEntitys =>
      this.collection();
}

final HistoryCacheEntitySchema = IsarGeneratedSchema(
  schema: IsarSchema(
    name: 'HistoryCacheEntity',
    idName: 'id',
    embedded: false,
    properties: [
      IsarPropertySchema(name: 'cacheKey', type: IsarType.string),
      IsarPropertySchema(name: 'stationId', type: IsarType.string),
      IsarPropertySchema(name: 'interval', type: IsarType.string),
      IsarPropertySchema(name: 'cachedAt', type: IsarType.dateTime),
    ],
    indexes: [
      IsarIndexSchema(
        name: 'cacheKey',
        properties: ["cacheKey"],
        unique: true,
        hash: false,
      ),
    ],
  ),
  converter: IsarObjectConverter<int, HistoryCacheEntity>(
    serialize: serializeHistoryCacheEntity,
    deserialize: deserializeHistoryCacheEntity,
    deserializeProperty: deserializeHistoryCacheEntityProp,
  ),
  getEmbeddedSchemas: () => [],
);

@isarProtected
int serializeHistoryCacheEntity(IsarWriter writer, HistoryCacheEntity object) {
  IsarCore.writeString(writer, 1, object.cacheKey);
  IsarCore.writeString(writer, 2, object.stationId);
  IsarCore.writeString(writer, 3, object.interval);
  IsarCore.writeLong(writer, 4, object.cachedAt.toUtc().microsecondsSinceEpoch);
  return object.id;
}

@isarProtected
HistoryCacheEntity deserializeHistoryCacheEntity(IsarReader reader) {
  final object = HistoryCacheEntity();
  object.id = IsarCore.readId(reader);
  object.cacheKey = IsarCore.readString(reader, 1) ?? '';
  object.stationId = IsarCore.readString(reader, 2) ?? '';
  object.interval = IsarCore.readString(reader, 3) ?? '';
  {
    final value = IsarCore.readLong(reader, 4);
    if (value == -9223372036854775808) {
      object.cachedAt = DateTime.fromMillisecondsSinceEpoch(
        0,
        isUtc: true,
      ).toLocal();
    } else {
      object.cachedAt = DateTime.fromMicrosecondsSinceEpoch(
        value,
        isUtc: true,
      ).toLocal();
    }
  }
  return object;
}

@isarProtected
dynamic deserializeHistoryCacheEntityProp(IsarReader reader, int property) {
  switch (property) {
    case 0:
      return IsarCore.readId(reader);
    case 1:
      return IsarCore.readString(reader, 1) ?? '';
    case 2:
      return IsarCore.readString(reader, 2) ?? '';
    case 3:
      return IsarCore.readString(reader, 3) ?? '';
    case 4:
      {
        final value = IsarCore.readLong(reader, 4);
        if (value == -9223372036854775808) {
          return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true).toLocal();
        } else {
          return DateTime.fromMicrosecondsSinceEpoch(
            value,
            isUtc: true,
          ).toLocal();
        }
      }
    default:
      throw ArgumentError('Unknown property: $property');
  }
}

sealed class _HistoryCacheEntityUpdate {
  bool call({
    required int id,
    String? cacheKey,
    String? stationId,
    String? interval,
    DateTime? cachedAt,
  });
}

class _HistoryCacheEntityUpdateImpl implements _HistoryCacheEntityUpdate {
  const _HistoryCacheEntityUpdateImpl(this.collection);

  final IsarCollection<int, HistoryCacheEntity> collection;

  @override
  bool call({
    required int id,
    Object? cacheKey = ignore,
    Object? stationId = ignore,
    Object? interval = ignore,
    Object? cachedAt = ignore,
  }) {
    return collection.updateProperties(
          [id],
          {
            if (cacheKey != ignore) 1: cacheKey as String?,
            if (stationId != ignore) 2: stationId as String?,
            if (interval != ignore) 3: interval as String?,
            if (cachedAt != ignore) 4: cachedAt as DateTime?,
          },
        ) >
        0;
  }
}

sealed class _HistoryCacheEntityUpdateAll {
  int call({
    required List<int> id,
    String? cacheKey,
    String? stationId,
    String? interval,
    DateTime? cachedAt,
  });
}

class _HistoryCacheEntityUpdateAllImpl implements _HistoryCacheEntityUpdateAll {
  const _HistoryCacheEntityUpdateAllImpl(this.collection);

  final IsarCollection<int, HistoryCacheEntity> collection;

  @override
  int call({
    required List<int> id,
    Object? cacheKey = ignore,
    Object? stationId = ignore,
    Object? interval = ignore,
    Object? cachedAt = ignore,
  }) {
    return collection.updateProperties(id, {
      if (cacheKey != ignore) 1: cacheKey as String?,
      if (stationId != ignore) 2: stationId as String?,
      if (interval != ignore) 3: interval as String?,
      if (cachedAt != ignore) 4: cachedAt as DateTime?,
    });
  }
}

extension HistoryCacheEntityUpdate on IsarCollection<int, HistoryCacheEntity> {
  _HistoryCacheEntityUpdate get update => _HistoryCacheEntityUpdateImpl(this);

  _HistoryCacheEntityUpdateAll get updateAll =>
      _HistoryCacheEntityUpdateAllImpl(this);
}

sealed class _HistoryCacheEntityQueryUpdate {
  int call({
    String? cacheKey,
    String? stationId,
    String? interval,
    DateTime? cachedAt,
  });
}

class _HistoryCacheEntityQueryUpdateImpl
    implements _HistoryCacheEntityQueryUpdate {
  const _HistoryCacheEntityQueryUpdateImpl(this.query, {this.limit});

  final IsarQuery<HistoryCacheEntity> query;
  final int? limit;

  @override
  int call({
    Object? cacheKey = ignore,
    Object? stationId = ignore,
    Object? interval = ignore,
    Object? cachedAt = ignore,
  }) {
    return query.updateProperties(limit: limit, {
      if (cacheKey != ignore) 1: cacheKey as String?,
      if (stationId != ignore) 2: stationId as String?,
      if (interval != ignore) 3: interval as String?,
      if (cachedAt != ignore) 4: cachedAt as DateTime?,
    });
  }
}

extension HistoryCacheEntityQueryUpdate on IsarQuery<HistoryCacheEntity> {
  _HistoryCacheEntityQueryUpdate get updateFirst =>
      _HistoryCacheEntityQueryUpdateImpl(this, limit: 1);

  _HistoryCacheEntityQueryUpdate get updateAll =>
      _HistoryCacheEntityQueryUpdateImpl(this);
}

class _HistoryCacheEntityQueryBuilderUpdateImpl
    implements _HistoryCacheEntityQueryUpdate {
  const _HistoryCacheEntityQueryBuilderUpdateImpl(this.query, {this.limit});

  final QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QOperations> query;
  final int? limit;

  @override
  int call({
    Object? cacheKey = ignore,
    Object? stationId = ignore,
    Object? interval = ignore,
    Object? cachedAt = ignore,
  }) {
    final q = query.build();
    try {
      return q.updateProperties(limit: limit, {
        if (cacheKey != ignore) 1: cacheKey as String?,
        if (stationId != ignore) 2: stationId as String?,
        if (interval != ignore) 3: interval as String?,
        if (cachedAt != ignore) 4: cachedAt as DateTime?,
      });
    } finally {
      q.close();
    }
  }
}

extension HistoryCacheEntityQueryBuilderUpdate
    on QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QOperations> {
  _HistoryCacheEntityQueryUpdate get updateFirst =>
      _HistoryCacheEntityQueryBuilderUpdateImpl(this, limit: 1);

  _HistoryCacheEntityQueryUpdate get updateAll =>
      _HistoryCacheEntityQueryBuilderUpdateImpl(this);
}

extension HistoryCacheEntityQueryFilter
    on QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QFilterCondition> {
  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  idEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  idGreaterThan(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  idGreaterThanOrEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  idLessThan(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(LessCondition(property: 0, value: value));
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  idLessThanOrEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  idBetween(int lower, int upper) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(property: 0, lower: lower, upper: upper),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  cacheKeyEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 1, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  cacheKeyGreaterThan(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  cacheKeyGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  cacheKeyLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 1, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  cacheKeyLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  cacheKeyBetween(String lower, String upper, {bool caseSensitive = true}) {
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

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  cacheKeyStartsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  cacheKeyEndsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  cacheKeyContains(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  cacheKeyMatches(String pattern, {bool caseSensitive = true}) {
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

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  cacheKeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 1, value: ''),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  cacheKeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 1, value: ''),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  stationIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 2, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  stationIdGreaterThan(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  stationIdGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  stationIdLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 2, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  stationIdLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  stationIdBetween(String lower, String upper, {bool caseSensitive = true}) {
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

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  stationIdStartsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  stationIdEndsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  stationIdContains(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  stationIdMatches(String pattern, {bool caseSensitive = true}) {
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

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  stationIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 2, value: ''),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  stationIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 2, value: ''),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  intervalEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 3, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  intervalGreaterThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  intervalGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  intervalLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 3, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  intervalLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  intervalBetween(String lower, String upper, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 3,
          lower: lower,
          upper: upper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  intervalStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        StartsWithCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  intervalEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EndsWithCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  intervalContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        ContainsCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  intervalMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        MatchesCondition(
          property: 3,
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  intervalIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 3, value: ''),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  intervalIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 3, value: ''),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  cachedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 4, value: value),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  cachedAtGreaterThan(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 4, value: value),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  cachedAtGreaterThanOrEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 4, value: value),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  cachedAtLessThan(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(LessCondition(property: 4, value: value));
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  cachedAtLessThanOrEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 4, value: value),
      );
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterFilterCondition>
  cachedAtBetween(DateTime lower, DateTime upper) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(property: 4, lower: lower, upper: upper),
      );
    });
  }
}

extension HistoryCacheEntityQueryObject
    on QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QFilterCondition> {}

extension HistoryCacheEntityQuerySortBy
    on QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QSortBy> {
  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterSortBy>
  sortById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterSortBy>
  sortByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterSortBy>
  sortByCacheKey({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterSortBy>
  sortByCacheKeyDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterSortBy>
  sortByStationId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterSortBy>
  sortByStationIdDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterSortBy>
  sortByInterval({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterSortBy>
  sortByIntervalDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterSortBy>
  sortByCachedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterSortBy>
  sortByCachedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4, sort: Sort.desc);
    });
  }
}

extension HistoryCacheEntityQuerySortThenBy
    on QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QSortThenBy> {
  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterSortBy>
  thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterSortBy>
  thenByCacheKey({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterSortBy>
  thenByCacheKeyDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterSortBy>
  thenByStationId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterSortBy>
  thenByStationIdDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterSortBy>
  thenByInterval({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterSortBy>
  thenByIntervalDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterSortBy>
  thenByCachedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterSortBy>
  thenByCachedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4, sort: Sort.desc);
    });
  }
}

extension HistoryCacheEntityQueryWhereDistinct
    on QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QDistinct> {
  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterDistinct>
  distinctByCacheKey({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterDistinct>
  distinctByStationId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(2, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterDistinct>
  distinctByInterval({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(3, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QAfterDistinct>
  distinctByCachedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(4);
    });
  }
}

extension HistoryCacheEntityQueryProperty1
    on QueryBuilder<HistoryCacheEntity, HistoryCacheEntity, QProperty> {
  QueryBuilder<HistoryCacheEntity, int, QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<HistoryCacheEntity, String, QAfterProperty> cacheKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<HistoryCacheEntity, String, QAfterProperty> stationIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<HistoryCacheEntity, String, QAfterProperty> intervalProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<HistoryCacheEntity, DateTime, QAfterProperty>
  cachedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }
}

extension HistoryCacheEntityQueryProperty2<R>
    on QueryBuilder<HistoryCacheEntity, R, QAfterProperty> {
  QueryBuilder<HistoryCacheEntity, (R, int), QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<HistoryCacheEntity, (R, String), QAfterProperty>
  cacheKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<HistoryCacheEntity, (R, String), QAfterProperty>
  stationIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<HistoryCacheEntity, (R, String), QAfterProperty>
  intervalProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<HistoryCacheEntity, (R, DateTime), QAfterProperty>
  cachedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }
}

extension HistoryCacheEntityQueryProperty3<R1, R2>
    on QueryBuilder<HistoryCacheEntity, (R1, R2), QAfterProperty> {
  QueryBuilder<HistoryCacheEntity, (R1, R2, int), QOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<HistoryCacheEntity, (R1, R2, String), QOperations>
  cacheKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<HistoryCacheEntity, (R1, R2, String), QOperations>
  stationIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<HistoryCacheEntity, (R1, R2, String), QOperations>
  intervalProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<HistoryCacheEntity, (R1, R2, DateTime), QOperations>
  cachedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }
}
