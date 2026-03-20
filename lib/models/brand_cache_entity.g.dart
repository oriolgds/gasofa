// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_cache_entity.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetBrandCacheEntityCollection on Isar {
  IsarCollection<BrandCacheEntity> get brandCacheEntitys => this.collection();
}

const BrandCacheEntitySchema = CollectionSchema(
  name: r'BrandCacheEntity',
  id: -2877015858943070946,
  properties: {
    r'cachedAtMs': PropertySchema(
      id: 0,
      name: r'cachedAtMs',
      type: IsarType.long,
    ),
    r'rawJson': PropertySchema(
      id: 1,
      name: r'rawJson',
      type: IsarType.string,
    )
  },
  estimateSize: _brandCacheEntityEstimateSize,
  serialize: _brandCacheEntitySerialize,
  deserialize: _brandCacheEntityDeserialize,
  deserializeProp: _brandCacheEntityDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _brandCacheEntityGetId,
  getLinks: _brandCacheEntityGetLinks,
  attach: _brandCacheEntityAttach,
  version: '3.1.0+1',
);

int _brandCacheEntityEstimateSize(
  BrandCacheEntity object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.rawJson.length * 3;
  return bytesCount;
}

void _brandCacheEntitySerialize(
  BrandCacheEntity object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.cachedAtMs);
  writer.writeString(offsets[1], object.rawJson);
}

BrandCacheEntity _brandCacheEntityDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = BrandCacheEntity();
  object.cachedAtMs = reader.readLong(offsets[0]);
  object.id = id;
  object.rawJson = reader.readString(offsets[1]);
  return object;
}

P _brandCacheEntityDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _brandCacheEntityGetId(BrandCacheEntity object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _brandCacheEntityGetLinks(BrandCacheEntity object) {
  return [];
}

void _brandCacheEntityAttach(
    IsarCollection<dynamic> col, Id id, BrandCacheEntity object) {
  object.id = id;
}

extension BrandCacheEntityQueryWhereSort
    on QueryBuilder<BrandCacheEntity, BrandCacheEntity, QWhere> {
  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension BrandCacheEntityQueryWhere
    on QueryBuilder<BrandCacheEntity, BrandCacheEntity, QWhereClause> {
  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterWhereClause>
      idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension BrandCacheEntityQueryFilter
    on QueryBuilder<BrandCacheEntity, BrandCacheEntity, QFilterCondition> {
  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterFilterCondition>
      cachedAtMsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cachedAtMs',
        value: value,
      ));
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterFilterCondition>
      cachedAtMsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'cachedAtMs',
        value: value,
      ));
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterFilterCondition>
      cachedAtMsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'cachedAtMs',
        value: value,
      ));
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterFilterCondition>
      cachedAtMsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'cachedAtMs',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterFilterCondition>
      idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterFilterCondition>
      idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterFilterCondition>
      idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterFilterCondition>
      rawJsonEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'rawJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterFilterCondition>
      rawJsonGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'rawJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterFilterCondition>
      rawJsonLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'rawJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterFilterCondition>
      rawJsonBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'rawJson',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterFilterCondition>
      rawJsonStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'rawJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterFilterCondition>
      rawJsonEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'rawJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterFilterCondition>
      rawJsonContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'rawJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterFilterCondition>
      rawJsonMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'rawJson',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterFilterCondition>
      rawJsonIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'rawJson',
        value: '',
      ));
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterFilterCondition>
      rawJsonIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'rawJson',
        value: '',
      ));
    });
  }
}

extension BrandCacheEntityQueryObject
    on QueryBuilder<BrandCacheEntity, BrandCacheEntity, QFilterCondition> {}

extension BrandCacheEntityQueryLinks
    on QueryBuilder<BrandCacheEntity, BrandCacheEntity, QFilterCondition> {}

extension BrandCacheEntityQuerySortBy
    on QueryBuilder<BrandCacheEntity, BrandCacheEntity, QSortBy> {
  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterSortBy>
      sortByCachedAtMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cachedAtMs', Sort.asc);
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterSortBy>
      sortByCachedAtMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cachedAtMs', Sort.desc);
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterSortBy>
      sortByRawJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rawJson', Sort.asc);
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterSortBy>
      sortByRawJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rawJson', Sort.desc);
    });
  }
}

extension BrandCacheEntityQuerySortThenBy
    on QueryBuilder<BrandCacheEntity, BrandCacheEntity, QSortThenBy> {
  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterSortBy>
      thenByCachedAtMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cachedAtMs', Sort.asc);
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterSortBy>
      thenByCachedAtMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cachedAtMs', Sort.desc);
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterSortBy>
      thenByRawJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rawJson', Sort.asc);
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QAfterSortBy>
      thenByRawJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rawJson', Sort.desc);
    });
  }
}

extension BrandCacheEntityQueryWhereDistinct
    on QueryBuilder<BrandCacheEntity, BrandCacheEntity, QDistinct> {
  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QDistinct>
      distinctByCachedAtMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cachedAtMs');
    });
  }

  QueryBuilder<BrandCacheEntity, BrandCacheEntity, QDistinct> distinctByRawJson(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rawJson', caseSensitive: caseSensitive);
    });
  }
}

extension BrandCacheEntityQueryProperty
    on QueryBuilder<BrandCacheEntity, BrandCacheEntity, QQueryProperty> {
  QueryBuilder<BrandCacheEntity, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<BrandCacheEntity, int, QQueryOperations> cachedAtMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cachedAtMs');
    });
  }

  QueryBuilder<BrandCacheEntity, String, QQueryOperations> rawJsonProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rawJson');
    });
  }
}
