// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'french_name_entity.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetFrenchNameEntityCollection on Isar {
  IsarCollection<FrenchNameEntity> get frenchNameEntitys => this.collection();
}

const FrenchNameEntitySchema = CollectionSchema(
  name: r'FrenchNameEntity',
  id: 4397669491714987385,
  properties: {
    r'brand': PropertySchema(id: 0, name: r'brand', type: IsarType.string),
    r'name': PropertySchema(id: 1, name: r'name', type: IsarType.string),
    r'stationId': PropertySchema(
      id: 2,
      name: r'stationId',
      type: IsarType.string,
    ),
  },

  estimateSize: _frenchNameEntityEstimateSize,
  serialize: _frenchNameEntitySerialize,
  deserialize: _frenchNameEntityDeserialize,
  deserializeProp: _frenchNameEntityDeserializeProp,
  idName: r'id',
  indexes: {
    r'stationId': IndexSchema(
      id: 4702835299779894007,
      name: r'stationId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'stationId',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _frenchNameEntityGetId,
  getLinks: _frenchNameEntityGetLinks,
  attach: _frenchNameEntityAttach,
  version: '3.3.2',
);

int _frenchNameEntityEstimateSize(
  FrenchNameEntity object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.brand.length * 3;
  bytesCount += 3 + object.name.length * 3;
  bytesCount += 3 + object.stationId.length * 3;
  return bytesCount;
}

void _frenchNameEntitySerialize(
  FrenchNameEntity object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.brand);
  writer.writeString(offsets[1], object.name);
  writer.writeString(offsets[2], object.stationId);
}

FrenchNameEntity _frenchNameEntityDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = FrenchNameEntity();
  object.brand = reader.readString(offsets[0]);
  object.id = id;
  object.name = reader.readString(offsets[1]);
  object.stationId = reader.readString(offsets[2]);
  return object;
}

P _frenchNameEntityDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _frenchNameEntityGetId(FrenchNameEntity object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _frenchNameEntityGetLinks(FrenchNameEntity object) {
  return [];
}

void _frenchNameEntityAttach(
  IsarCollection<dynamic> col,
  Id id,
  FrenchNameEntity object,
) {
  object.id = id;
}

extension FrenchNameEntityByIndex on IsarCollection<FrenchNameEntity> {
  Future<FrenchNameEntity?> getByStationId(String stationId) {
    return getByIndex(r'stationId', [stationId]);
  }

  FrenchNameEntity? getByStationIdSync(String stationId) {
    return getByIndexSync(r'stationId', [stationId]);
  }

  Future<bool> deleteByStationId(String stationId) {
    return deleteByIndex(r'stationId', [stationId]);
  }

  bool deleteByStationIdSync(String stationId) {
    return deleteByIndexSync(r'stationId', [stationId]);
  }

  Future<List<FrenchNameEntity?>> getAllByStationId(
    List<String> stationIdValues,
  ) {
    final values = stationIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'stationId', values);
  }

  List<FrenchNameEntity?> getAllByStationIdSync(List<String> stationIdValues) {
    final values = stationIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'stationId', values);
  }

  Future<int> deleteAllByStationId(List<String> stationIdValues) {
    final values = stationIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'stationId', values);
  }

  int deleteAllByStationIdSync(List<String> stationIdValues) {
    final values = stationIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'stationId', values);
  }

  Future<Id> putByStationId(FrenchNameEntity object) {
    return putByIndex(r'stationId', object);
  }

  Id putByStationIdSync(FrenchNameEntity object, {bool saveLinks = true}) {
    return putByIndexSync(r'stationId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByStationId(List<FrenchNameEntity> objects) {
    return putAllByIndex(r'stationId', objects);
  }

  List<Id> putAllByStationIdSync(
    List<FrenchNameEntity> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'stationId', objects, saveLinks: saveLinks);
  }
}

extension FrenchNameEntityQueryWhereSort
    on QueryBuilder<FrenchNameEntity, FrenchNameEntity, QWhere> {
  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension FrenchNameEntityQueryWhere
    on QueryBuilder<FrenchNameEntity, FrenchNameEntity, QWhereClause> {
  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterWhereClause> idEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterWhereClause>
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

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterWhereClause>
  idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterWhereClause>
  idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterWhereClause>
  stationIdEqualTo(String stationId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'stationId', value: [stationId]),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterWhereClause>
  stationIdNotEqualTo(String stationId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'stationId',
                lower: [],
                upper: [stationId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'stationId',
                lower: [stationId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'stationId',
                lower: [stationId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'stationId',
                lower: [],
                upper: [stationId],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension FrenchNameEntityQueryFilter
    on QueryBuilder<FrenchNameEntity, FrenchNameEntity, QFilterCondition> {
  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  brandEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'brand',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  brandGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'brand',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  brandLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'brand',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  brandBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'brand',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  brandStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'brand',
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
        FilterCondition.endsWith(
          property: r'brand',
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
        FilterCondition.contains(
          property: r'brand',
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
        FilterCondition.matches(
          property: r'brand',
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
        FilterCondition.equalTo(property: r'brand', value: ''),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  brandIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'brand', value: ''),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  idGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  idLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  nameEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  nameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  nameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  nameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'name',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  nameStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'name',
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
        FilterCondition.endsWith(
          property: r'name',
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
        FilterCondition.contains(
          property: r'name',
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
        FilterCondition.matches(
          property: r'name',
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
        FilterCondition.equalTo(property: r'name', value: ''),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'name', value: ''),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  stationIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'stationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  stationIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'stationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  stationIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'stationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  stationIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'stationId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  stationIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'stationId',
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
        FilterCondition.endsWith(
          property: r'stationId',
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
        FilterCondition.contains(
          property: r'stationId',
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
        FilterCondition.matches(
          property: r'stationId',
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
        FilterCondition.equalTo(property: r'stationId', value: ''),
      );
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterFilterCondition>
  stationIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'stationId', value: ''),
      );
    });
  }
}

extension FrenchNameEntityQueryObject
    on QueryBuilder<FrenchNameEntity, FrenchNameEntity, QFilterCondition> {}

extension FrenchNameEntityQueryLinks
    on QueryBuilder<FrenchNameEntity, FrenchNameEntity, QFilterCondition> {}

extension FrenchNameEntityQuerySortBy
    on QueryBuilder<FrenchNameEntity, FrenchNameEntity, QSortBy> {
  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy> sortByBrand() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'brand', Sort.asc);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy>
  sortByBrandDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'brand', Sort.desc);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy> sortByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy>
  sortByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy>
  sortByStationId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stationId', Sort.asc);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy>
  sortByStationIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stationId', Sort.desc);
    });
  }
}

extension FrenchNameEntityQuerySortThenBy
    on QueryBuilder<FrenchNameEntity, FrenchNameEntity, QSortThenBy> {
  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy> thenByBrand() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'brand', Sort.asc);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy>
  thenByBrandDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'brand', Sort.desc);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy> thenByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy>
  thenByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy>
  thenByStationId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stationId', Sort.asc);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QAfterSortBy>
  thenByStationIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stationId', Sort.desc);
    });
  }
}

extension FrenchNameEntityQueryWhereDistinct
    on QueryBuilder<FrenchNameEntity, FrenchNameEntity, QDistinct> {
  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QDistinct> distinctByBrand({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'brand', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QDistinct> distinctByName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FrenchNameEntity, FrenchNameEntity, QDistinct>
  distinctByStationId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'stationId', caseSensitive: caseSensitive);
    });
  }
}

extension FrenchNameEntityQueryProperty
    on QueryBuilder<FrenchNameEntity, FrenchNameEntity, QQueryProperty> {
  QueryBuilder<FrenchNameEntity, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<FrenchNameEntity, String, QQueryOperations> brandProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'brand');
    });
  }

  QueryBuilder<FrenchNameEntity, String, QQueryOperations> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }

  QueryBuilder<FrenchNameEntity, String, QQueryOperations> stationIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'stationId');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetFrenchNameMetadataEntityCollection on Isar {
  IsarCollection<FrenchNameMetadataEntity> get frenchNameMetadataEntitys =>
      this.collection();
}

const FrenchNameMetadataEntitySchema = CollectionSchema(
  name: r'FrenchNameMetadataEntity',
  id: -6183505316220587543,
  properties: {
    r'lastUpdated': PropertySchema(
      id: 0,
      name: r'lastUpdated',
      type: IsarType.dateTime,
    ),
  },

  estimateSize: _frenchNameMetadataEntityEstimateSize,
  serialize: _frenchNameMetadataEntitySerialize,
  deserialize: _frenchNameMetadataEntityDeserialize,
  deserializeProp: _frenchNameMetadataEntityDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},

  getId: _frenchNameMetadataEntityGetId,
  getLinks: _frenchNameMetadataEntityGetLinks,
  attach: _frenchNameMetadataEntityAttach,
  version: '3.3.2',
);

int _frenchNameMetadataEntityEstimateSize(
  FrenchNameMetadataEntity object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _frenchNameMetadataEntitySerialize(
  FrenchNameMetadataEntity object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.lastUpdated);
}

FrenchNameMetadataEntity _frenchNameMetadataEntityDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = FrenchNameMetadataEntity();
  object.id = id;
  object.lastUpdated = reader.readDateTime(offsets[0]);
  return object;
}

P _frenchNameMetadataEntityDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _frenchNameMetadataEntityGetId(FrenchNameMetadataEntity object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _frenchNameMetadataEntityGetLinks(
  FrenchNameMetadataEntity object,
) {
  return [];
}

void _frenchNameMetadataEntityAttach(
  IsarCollection<dynamic> col,
  Id id,
  FrenchNameMetadataEntity object,
) {
  object.id = id;
}

extension FrenchNameMetadataEntityQueryWhereSort
    on
        QueryBuilder<
          FrenchNameMetadataEntity,
          FrenchNameMetadataEntity,
          QWhere
        > {
  QueryBuilder<FrenchNameMetadataEntity, FrenchNameMetadataEntity, QAfterWhere>
  anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension FrenchNameMetadataEntityQueryWhere
    on
        QueryBuilder<
          FrenchNameMetadataEntity,
          FrenchNameMetadataEntity,
          QWhereClause
        > {
  QueryBuilder<
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
    QAfterWhereClause
  >
  idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
    QAfterWhereClause
  >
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

  QueryBuilder<
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
    QAfterWhereClause
  >
  idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
    QAfterWhereClause
  >
  idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
    QAfterWhereClause
  >
  idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }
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
  idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
    QAfterFilterCondition
  >
  idGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
    QAfterFilterCondition
  >
  idLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
    QAfterFilterCondition
  >
  idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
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
        FilterCondition.equalTo(property: r'lastUpdated', value: value),
      );
    });
  }

  QueryBuilder<
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
    QAfterFilterCondition
  >
  lastUpdatedGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lastUpdated',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
    QAfterFilterCondition
  >
  lastUpdatedLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lastUpdated',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    FrenchNameMetadataEntity,
    FrenchNameMetadataEntity,
    QAfterFilterCondition
  >
  lastUpdatedBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastUpdated',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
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

extension FrenchNameMetadataEntityQueryLinks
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
  sortByLastUpdated() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastUpdated', Sort.asc);
    });
  }

  QueryBuilder<FrenchNameMetadataEntity, FrenchNameMetadataEntity, QAfterSortBy>
  sortByLastUpdatedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastUpdated', Sort.desc);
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
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<FrenchNameMetadataEntity, FrenchNameMetadataEntity, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<FrenchNameMetadataEntity, FrenchNameMetadataEntity, QAfterSortBy>
  thenByLastUpdated() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastUpdated', Sort.asc);
    });
  }

  QueryBuilder<FrenchNameMetadataEntity, FrenchNameMetadataEntity, QAfterSortBy>
  thenByLastUpdatedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastUpdated', Sort.desc);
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
  QueryBuilder<FrenchNameMetadataEntity, FrenchNameMetadataEntity, QDistinct>
  distinctByLastUpdated() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastUpdated');
    });
  }
}

extension FrenchNameMetadataEntityQueryProperty
    on
        QueryBuilder<
          FrenchNameMetadataEntity,
          FrenchNameMetadataEntity,
          QQueryProperty
        > {
  QueryBuilder<FrenchNameMetadataEntity, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<FrenchNameMetadataEntity, DateTime, QQueryOperations>
  lastUpdatedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastUpdated');
    });
  }
}
