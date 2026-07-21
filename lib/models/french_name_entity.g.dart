// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'french_name_entity.dart';

// **************************************************************************
// _IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, invalid_use_of_protected_member, lines_longer_than_80_chars, constant_identifier_names, avoid_js_rounded_ints, no_leading_underscores_for_local_identifiers, require_trailing_commas, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_in_if_null_operators, library_private_types_in_public_api, prefer_const_constructors
// ignore_for_file: type=lint

extension GetFrenchNameEntityCollection on Isar {
  IsarCollection<int, FrenchNameEntity> get frenchNameEntitys =>
      this.collection();
}

final FrenchNameEntitySchema = IsarGeneratedSchema(
  schema: IsarSchema(
    name: 'FrenchNameEntity',
    idName: 'id',
    embedded: false,
    properties: [
      IsarPropertySchema(name: 'stationId', type: IsarType.string),
      IsarPropertySchema(name: 'name', type: IsarType.string),
      IsarPropertySchema(name: 'brand', type: IsarType.string),
    ],
    indexes: [
      IsarIndexSchema(
        name: 'stationId',
        properties: ["stationId"],
        unique: true,
        hash: false,
      ),
    ],
  ),
  converter: IsarObjectConverter<int, FrenchNameEntity>(
    serialize: serializeFrenchNameEntity,
    deserialize: deserializeFrenchNameEntity,
    deserializeProperty: deserializeFrenchNameEntityProp,
  ),
  getEmbeddedSchemas: () => [],
);

@isarProtected
int serializeFrenchNameEntity(IsarWriter writer, FrenchNameEntity object) {
  IsarCore.writeString(writer, 1, object.stationId);
  IsarCore.writeString(writer, 2, object.name);
  IsarCore.writeString(writer, 3, object.brand);
  return object.id;
}

@isarProtected
FrenchNameEntity deserializeFrenchNameEntity(IsarReader reader) {
  final object = FrenchNameEntity();
  object.id = IsarCore.readId(reader);
  object.stationId = IsarCore.readString(reader, 1) ?? '';
  object.name = IsarCore.readString(reader, 2) ?? '';
  object.brand = IsarCore.readString(reader, 3) ?? '';
  return object;
}

@isarProtected
dynamic deserializeFrenchNameEntityProp(IsarReader reader, int property) {
  switch (property) {
    case 0:
      return IsarCore.readId(reader);
    case 1:
      return IsarCore.readString(reader, 1) ?? '';
    case 2:
      return IsarCore.readString(reader, 2) ?? '';
    case 3:
      return IsarCore.readString(reader, 3) ?? '';
    default:
      throw ArgumentError('Unknown property: $property');
  }
}

sealed class _FrenchNameEntityUpdate {
  bool call({required int id, String? stationId, String? name, String? brand});
}

class _FrenchNameEntityUpdateImpl implements _FrenchNameEntityUpdate {
  const _FrenchNameEntityUpdateImpl(this.collection);

  final IsarCollection<int, FrenchNameEntity> collection;

  @override
  bool call({
    required int id,
    Object? stationId = ignore,
    Object? name = ignore,
    Object? brand = ignore,
  }) {
    return collection.updateProperties(
          [id],
          {
            if (stationId != ignore) 1: stationId as String?,
            if (name != ignore) 2: name as String?,
            if (brand != ignore) 3: brand as String?,
          },
        ) >
        0;
  }
}

sealed class _FrenchNameEntityUpdateAll {
  int call({
    required List<int> id,
    String? stationId,
    String? name,
    String? brand,
  });
}

class _FrenchNameEntityUpdateAllImpl implements _FrenchNameEntityUpdateAll {
  const _FrenchNameEntityUpdateAllImpl(this.collection);

  final IsarCollection<int, FrenchNameEntity> collection;

  @override
  int call({
    required List<int> id,
    Object? stationId = ignore,
    Object? name = ignore,
    Object? brand = ignore,
  }) {
    return collection.updateProperties(id, {
      if (stationId != ignore) 1: stationId as String?,
      if (name != ignore) 2: name as String?,
      if (brand != ignore) 3: brand as String?,
    });
  }
}

extension FrenchNameEntityUpdate on IsarCollection<int, FrenchNameEntity> {
  _FrenchNameEntityUpdate get update => _FrenchNameEntityUpdateImpl(this);

  _FrenchNameEntityUpdateAll get updateAll =>
      _FrenchNameEntityUpdateAllImpl(this);
}

sealed class _FrenchNameEntityQueryUpdate {
  int call({String? stationId, String? name, String? brand});
}

class _FrenchNameEntityQueryUpdateImpl implements _FrenchNameEntityQueryUpdate {
  const _FrenchNameEntityQueryUpdateImpl(this.query, {this.limit});

  final IsarQuery<FrenchNameEntity> query;
  final int? limit;

  @override
  int call({
    Object? stationId = ignore,
    Object? name = ignore,
    Object? brand = ignore,
  }) {
    return query.updateProperties(limit: limit, {
      if (stationId != ignore) 1: stationId as String?,
      if (name != ignore) 2: name as String?,
      if (brand != ignore) 3: brand as String?,
    });
  }
}

extension FrenchNameEntityQueryUpdate on IsarQuery<FrenchNameEntity> {
  _FrenchNameEntityQueryUpdate get updateFirst =>
      _FrenchNameEntityQueryUpdateImpl(this, limit: 1);

  _FrenchNameEntityQueryUpdate get updateAll =>
      _FrenchNameEntityQueryUpdateImpl(this);
}

class _FrenchNameEntityQueryBuilderUpdateImpl
    implements _FrenchNameEntityQueryUpdate {
  const _FrenchNameEntityQueryBuilderUpdateImpl(this.query, {this.limit});

  final QueryBuilder<FrenchNameEntity, FrenchNameEntity, QOperations> query;
  final int? limit;

  @override
  int call({
    Object? stationId = ignore,
    Object? name = ignore,
    Object? brand = ignore,
  }) {
    final q = query.build();
    try {
      return q.updateProperties(limit: limit, {
        if (stationId != ignore) 1: stationId as String?,
        if (name != ignore) 2: name as String?,
        if (brand != ignore) 3: brand as String?,
      });
    } finally {
      q.close();
    }
  }
}

extension FrenchNameEntityQueryBuilderUpdate
    on QueryBuilder<FrenchNameEntity, FrenchNameEntity, QOperations> {
  _FrenchNameEntityQueryUpdate get updateFirst =>
      _FrenchNameEntityQueryBuilderUpdateImpl(this, limit: 1);

  _FrenchNameEntityQueryUpdate get updateAll =>
      _FrenchNameEntityQueryBuilderUpdateImpl(this);
}

extension FrenchNameEntityQueryFilter
    on QueryBuilder<FrenchNameEntity, FrenchNameEntity, QFilterCondition> {
  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  idEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  idGreaterThan(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  idGreaterThanOrEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  idLessThan(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(LessCondition(property: 0, value: value));
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  idLessThanOrEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  idBetween(int lower, int upper) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(property: 0, lower: lower, upper: upper),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  stationIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 1, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  stationIdLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 1, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  stationIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 1, value: ''),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  stationIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 1, value: ''),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  nameEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 2, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  nameGreaterThan(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  nameGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  nameLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 2, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  nameLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  nameBetween(String lower, String upper, {bool caseSensitive = true}) {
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  nameStartsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  nameEndsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  nameContains(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  nameMatches(String pattern, {bool caseSensitive = true}) {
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 2, value: ''),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 2, value: ''),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  brandEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 3, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  brandGreaterThan(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  brandGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  brandLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 3, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  brandLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  brandBetween(String lower, String upper, {bool caseSensitive = true}) {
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  brandStartsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  brandEndsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  brandContains(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  brandMatches(String pattern, {bool caseSensitive = true}) {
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  brandIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 3, value: ''),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  brandIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 3, value: ''),
      );
    });
  }
}

extension FrenchNameEntityQueryObject
    on QueryBuilder<FrenchNameEntity, FrenchNameEntity, QFilterCondition> {}

extension FrenchNameEntityQuerySortBy
    on QueryBuilder<FrenchNameEntity, FrenchNameEntity, QSortBy> {
  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy> sortById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy>
  sortByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy>
  sortByStationId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy>
  sortByStationIdDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy> sortByName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy>
  sortByNameDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy> sortByBrand({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy>
  sortByBrandDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }
}

extension FrenchNameEntityQuerySortThenBy
    on QueryBuilder<FrenchNameEntity, FrenchNameEntity, QSortThenBy> {
  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy>
  thenByStationId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy>
  thenByStationIdDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy> thenByName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy>
  thenByNameDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy> thenByBrand({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy>
  thenByBrandDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }
}

extension FrenchNameEntityQueryWhereDistinct
    on QueryBuilder<FrenchNameEntity, FrenchNameEntity, QDistinct> {
  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterDistinct>
  distinctByStationId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterDistinct>
  distinctByName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(2, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterDistinct>
  distinctByBrand({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(3, caseSensitive: caseSensitive);
    });
  }
}

extension FrenchNameEntityQueryProperty1
    on QueryBuilder<FrenchNameEntity, FrenchNameEntity, QProperty> {
  QueryBuilder<FrenchNameEntity, int, QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<FrenchNameEntity, String, QAfterProperty> stationIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<FrenchNameEntity, String, QAfterProperty> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<FrenchNameEntity, String, QAfterProperty> brandProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }
}

extension FrenchNameEntityQueryProperty2<R>
    on QueryBuilder<FrenchNameEntity, R, QAfterProperty> {
  QueryBuilder<FrenchNameEntity, (R, int), QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<FrenchNameEntity, (R, String), QAfterProperty>
  stationIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<FrenchNameEntity, (R, String), QAfterProperty> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<FrenchNameEntity, (R, String), QAfterProperty> brandProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }
}

extension FrenchNameEntityQueryProperty3<R1, R2>
    on QueryBuilder<FrenchNameEntity, (R1, R2), QAfterProperty> {
  QueryBuilder<FrenchNameEntity, (R1, R2, int), QOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<FrenchNameEntity, (R1, R2, String), QOperations>
  stationIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<FrenchNameEntity, (R1, R2, String), QOperations> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<FrenchNameEntity, (R1, R2, String), QOperations>
  brandProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, invalid_use_of_protected_member, lines_longer_than_80_chars, constant_identifier_names, avoid_js_rounded_ints, no_leading_underscores_for_local_identifiers, require_trailing_commas, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_in_if_null_operators, library_private_types_in_public_api, prefer_const_constructors
// ignore_for_file: type=lint

extension GetFrenchNameMetadataEntityCollection on Isar {
  IsarCollection<int, FrenchNameMetadataEntity> get frenchNameMetadataEntitys =>
      this.collection();
}

final FrenchNameMetadataEntitySchema = IsarGeneratedSchema(
  schema: IsarSchema(
    name: 'FrenchNameMetadataEntity',
    idName: 'id',
    embedded: false,
    properties: [
      IsarPropertySchema(name: 'lastUpdated', type: IsarType.dateTime),
    ],
    indexes: [],
  ),
  converter: IsarObjectConverter<int, FrenchNameMetadataEntity>(
    serialize: serializeFrenchNameMetadataEntity,
    deserialize: deserializeFrenchNameMetadataEntity,
    deserializeProperty: deserializeFrenchNameMetadataEntityProp,
  ),
  getEmbeddedSchemas: () => [],
);

@isarProtected
int serializeFrenchNameMetadataEntity(
  IsarWriter writer,
  FrenchNameMetadataEntity object,
) {
  IsarCore.writeLong(
    writer,
    1,
    object.lastUpdated.toUtc().microsecondsSinceEpoch,
  );
  return object.id;
}

@isarProtected
FrenchNameMetadataEntity deserializeFrenchNameMetadataEntity(
  IsarReader reader,
) {
  final object = FrenchNameMetadataEntity();
  object.id = IsarCore.readId(reader);
  {
    final value = IsarCore.readLong(reader, 1);
    if (value == -9223372036854775808) {
      object.lastUpdated = DateTime.fromMillisecondsSinceEpoch(
        0,
        isUtc: true,
      ).toLocal();
    } else {
      object.lastUpdated = DateTime.fromMicrosecondsSinceEpoch(
        value,
        isUtc: true,
      ).toLocal();
    }
  }
  return object;
}

@isarProtected
dynamic deserializeFrenchNameMetadataEntityProp(
  IsarReader reader,
  int property,
) {
  switch (property) {
    case 0:
      return IsarCore.readId(reader);
    case 1:
      {
        final value = IsarCore.readLong(reader, 1);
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

sealed class _FrenchNameMetadataEntityUpdate {
  bool call({required int id, DateTime? lastUpdated});
}

class _FrenchNameMetadataEntityUpdateImpl
    implements _FrenchNameMetadataEntityUpdate {
  const _FrenchNameMetadataEntityUpdateImpl(this.collection);

  final IsarCollection<int, FrenchNameMetadataEntity> collection;

  @override
  bool call({required int id, Object? lastUpdated = ignore}) {
    return collection.updateProperties(
          [id],
          {if (lastUpdated != ignore) 1: lastUpdated as DateTime?},
        ) >
        0;
  }
}

sealed class _FrenchNameMetadataEntityUpdateAll {
  int call({required List<int> id, DateTime? lastUpdated});
}

class _FrenchNameMetadataEntityUpdateAllImpl
    implements _FrenchNameMetadataEntityUpdateAll {
  const _FrenchNameMetadataEntityUpdateAllImpl(this.collection);

  final IsarCollection<int, FrenchNameMetadataEntity> collection;

  @override
  int call({required List<int> id, Object? lastUpdated = ignore}) {
    return collection.updateProperties(id, {
      if (lastUpdated != ignore) 1: lastUpdated as DateTime?,
    });
  }
}

extension FrenchNameMetadataEntityUpdate
    on IsarCollection<int, FrenchNameMetadataEntity> {
  _FrenchNameMetadataEntityUpdate get update =>
      _FrenchNameMetadataEntityUpdateImpl(this);

  _FrenchNameMetadataEntityUpdateAll get updateAll =>
      _FrenchNameMetadataEntityUpdateAllImpl(this);
}

sealed class _FrenchNameMetadataEntityQueryUpdate {
  int call({DateTime? lastUpdated});
}

class _FrenchNameMetadataEntityQueryUpdateImpl
    implements _FrenchNameMetadataEntityQueryUpdate {
  const _FrenchNameMetadataEntityQueryUpdateImpl(this.query, {this.limit});

  final IsarQuery<FrenchNameMetadataEntity> query;
  final int? limit;

  @override
  int call({Object? lastUpdated = ignore}) {
    return query.updateProperties(limit: limit, {
      if (lastUpdated != ignore) 1: lastUpdated as DateTime?,
    });
  }
}

extension FrenchNameMetadataEntityQueryUpdate
    on IsarQuery<FrenchNameMetadataEntity> {
  _FrenchNameMetadataEntityQueryUpdate get updateFirst =>
      _FrenchNameMetadataEntityQueryUpdateImpl(this, limit: 1);

  _FrenchNameMetadataEntityQueryUpdate get updateAll =>
      _FrenchNameMetadataEntityQueryUpdateImpl(this);
}

class _FrenchNameMetadataEntityQueryBuilderUpdateImpl
    implements _FrenchNameMetadataEntityQueryUpdate {
  const _FrenchNameMetadataEntityQueryBuilderUpdateImpl(
    this.query, {
    this.limit,
  });

  final QueryBuilder<
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
    QOperations
  >
  query;
  final int? limit;

  @override
  int call({Object? lastUpdated = ignore}) {
    final q = query.build();
    try {
      return q.updateProperties(limit: limit, {
        if (lastUpdated != ignore) 1: lastUpdated as DateTime?,
      });
    } finally {
      q.close();
    }
  }
}

extension FrenchNameMetadataEntityQueryBuilderUpdate
    on
        QueryBuilder<
          FrenchNameMetadataEntity,
          FrenchNameMetadataEntity,
          QOperations
        > {
  _FrenchNameMetadataEntityQueryUpdate get updateFirst =>
      _FrenchNameMetadataEntityQueryBuilderUpdateImpl(this, limit: 1);

  _FrenchNameMetadataEntityQueryUpdate get updateAll =>
      _FrenchNameMetadataEntityQueryBuilderUpdateImpl(this);
}

extension FrenchNameMetadataEntityQueryFilter
    on
        QueryBuilder<
          FrenchNameMetadataEntity,
          FrenchNameMetadataEntity,
          QFilterCondition
        > {
  QueryBuilder<
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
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
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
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
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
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
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
    QAfterFilterCondition
  >
  idLessThan(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(LessCondition(property: 0, value: value));
    });
  }

  QueryBuilder<
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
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
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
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
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
    QAfterFilterCondition
  >
  lastUpdatedEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 1, value: value),
      );
    });
  }

  QueryBuilder<
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
    QAfterFilterCondition
  >
  lastUpdatedGreaterThan(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 1, value: value),
      );
    });
  }

  QueryBuilder<
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
    QAfterFilterCondition
  >
  lastUpdatedGreaterThanOrEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 1, value: value),
      );
    });
  }

  QueryBuilder<
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
    QAfterFilterCondition
  >
  lastUpdatedLessThan(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(LessCondition(property: 1, value: value));
    });
  }

  QueryBuilder<
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
    QAfterFilterCondition
  >
  lastUpdatedLessThanOrEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 1, value: value),
      );
    });
  }

  QueryBuilder<
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
    QAfterFilterCondition
  >
  lastUpdatedBetween(DateTime lower, DateTime upper) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(property: 1, lower: lower, upper: upper),
      );
    });
  }
}

extension FrenchNameMetadataEntityQueryObject
    on
        QueryBuilder<
          FrenchNameMetadataEntity,
          FrenchNameMetadataEntity,
          QFilterCondition
        > {}

extension FrenchNameMetadataEntityQuerySortBy
    on
        QueryBuilder<
          FrenchNameMetadataEntity,
          FrenchNameMetadataEntity,
          QSortBy
        > {
  QueryBuilder<FrenchNameMetadataEntity, FrenchNameMetadataEntity, QAfterSortBy>
  sortById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<FrenchNameMetadataEntity, FrenchNameMetadataEntity, QAfterSortBy>
  sortByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<FrenchNameMetadataEntity, FrenchNameMetadataEntity, QAfterSortBy>
  sortByLastUpdated() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1);
    });
  }

  QueryBuilder<FrenchNameMetadataEntity, FrenchNameMetadataEntity, QAfterSortBy>
  sortByLastUpdatedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, sort: Sort.desc);
    });
  }
}

extension FrenchNameMetadataEntityQuerySortThenBy
    on
        QueryBuilder<
          FrenchNameMetadataEntity,
          FrenchNameMetadataEntity,
          QSortThenBy
        > {
  QueryBuilder<FrenchNameMetadataEntity, FrenchNameMetadataEntity, QAfterSortBy>
  thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<FrenchNameMetadataEntity, FrenchNameMetadataEntity, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<FrenchNameMetadataEntity, FrenchNameMetadataEntity, QAfterSortBy>
  thenByLastUpdated() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1);
    });
  }

  QueryBuilder<FrenchNameMetadataEntity, FrenchNameMetadataEntity, QAfterSortBy>
  thenByLastUpdatedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, sort: Sort.desc);
    });
  }
}

extension FrenchNameMetadataEntityQueryWhereDistinct
    on
        QueryBuilder<
          FrenchNameMetadataEntity,
          FrenchNameMetadataEntity,
          QDistinct
        > {
  QueryBuilder<
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
    QAfterDistinct
  >
  distinctByLastUpdated() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(1);
    });
  }
}

extension FrenchNameMetadataEntityQueryProperty1
    on
        QueryBuilder<
          FrenchNameMetadataEntity,
          FrenchNameMetadataEntity,
          QProperty
        > {
  QueryBuilder<FrenchNameMetadataEntity, int, QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<FrenchNameMetadataEntity, DateTime, QAfterProperty>
  lastUpdatedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }
}

extension FrenchNameMetadataEntityQueryProperty2<R>
    on QueryBuilder<FrenchNameMetadataEntity, R, QAfterProperty> {
  QueryBuilder<FrenchNameMetadataEntity, (R, int), QAfterProperty>
  idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<FrenchNameMetadataEntity, (R, DateTime), QAfterProperty>
  lastUpdatedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }
}

extension FrenchNameMetadataEntityQueryProperty3<R1, R2>
    on QueryBuilder<FrenchNameMetadataEntity, (R1, R2), QAfterProperty> {
  QueryBuilder<FrenchNameMetadataEntity, (R1, R2, int), QOperations>
  idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<FrenchNameMetadataEntity, (R1, R2, DateTime), QOperations>
  lastUpdatedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }
}
