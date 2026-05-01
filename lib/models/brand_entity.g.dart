// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_entity.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetBrandEntityCollection on Isar {
  IsarCollection<BrandEntity> get brandEntitys => this.collection();
}

const BrandEntitySchema = CollectionSchema(
  name: r'BrandEntity',
  id: -5205805474596463913,
  properties: {
    r'brandId': PropertySchema(id: 0, name: r'brandId', type: IsarType.string),
    r'countries': PropertySchema(
      id: 1,
      name: r'countries',
      type: IsarType.stringList,
    ),
    r'keywords': PropertySchema(
      id: 2,
      name: r'keywords',
      type: IsarType.stringList,
    ),
    r'logoUrl': PropertySchema(id: 3, name: r'logoUrl', type: IsarType.string),
  },

  estimateSize: _brandEntityEstimateSize,
  serialize: _brandEntitySerialize,
  deserialize: _brandEntityDeserialize,
  deserializeProp: _brandEntityDeserializeProp,
  idName: r'id',
  indexes: {
    r'brandId': IndexSchema(
      id: -8013928053307719822,
      name: r'brandId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'brandId',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _brandEntityGetId,
  getLinks: _brandEntityGetLinks,
  attach: _brandEntityAttach,
  version: '3.3.2',
);

int _brandEntityEstimateSize(
  BrandEntity object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.brandId.length * 3;
  bytesCount += 3 + object.countries.length * 3;
  {
    for (var i = 0; i < object.countries.length; i++) {
      final value = object.countries[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.keywords.length * 3;
  {
    for (var i = 0; i < object.keywords.length; i++) {
      final value = object.keywords[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.logoUrl.length * 3;
  return bytesCount;
}

void _brandEntitySerialize(
  BrandEntity object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.brandId);
  writer.writeStringList(offsets[1], object.countries);
  writer.writeStringList(offsets[2], object.keywords);
  writer.writeString(offsets[3], object.logoUrl);
}

BrandEntity _brandEntityDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = BrandEntity();
  object.brandId = reader.readString(offsets[0]);
  object.countries = reader.readStringList(offsets[1]) ?? [];
  object.id = id;
  object.keywords = reader.readStringList(offsets[2]) ?? [];
  object.logoUrl = reader.readString(offsets[3]);
  return object;
}

P _brandEntityDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readStringList(offset) ?? []) as P;
    case 2:
      return (reader.readStringList(offset) ?? []) as P;
    case 3:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _brandEntityGetId(BrandEntity object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _brandEntityGetLinks(BrandEntity object) {
  return [];
}

void _brandEntityAttach(
  IsarCollection<dynamic> col,
  Id id,
  BrandEntity object,
) {
  object.id = id;
}

extension BrandEntityByIndex on IsarCollection<BrandEntity> {
  Future<BrandEntity?> getByBrandId(String brandId) {
    return getByIndex(r'brandId', [brandId]);
  }

  BrandEntity? getByBrandIdSync(String brandId) {
    return getByIndexSync(r'brandId', [brandId]);
  }

  Future<bool> deleteByBrandId(String brandId) {
    return deleteByIndex(r'brandId', [brandId]);
  }

  bool deleteByBrandIdSync(String brandId) {
    return deleteByIndexSync(r'brandId', [brandId]);
  }

  Future<List<BrandEntity?>> getAllByBrandId(List<String> brandIdValues) {
    final values = brandIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'brandId', values);
  }

  List<BrandEntity?> getAllByBrandIdSync(List<String> brandIdValues) {
    final values = brandIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'brandId', values);
  }

  Future<int> deleteAllByBrandId(List<String> brandIdValues) {
    final values = brandIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'brandId', values);
  }

  int deleteAllByBrandIdSync(List<String> brandIdValues) {
    final values = brandIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'brandId', values);
  }

  Future<Id> putByBrandId(BrandEntity object) {
    return putByIndex(r'brandId', object);
  }

  Id putByBrandIdSync(BrandEntity object, {bool saveLinks = true}) {
    return putByIndexSync(r'brandId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByBrandId(List<BrandEntity> objects) {
    return putAllByIndex(r'brandId', objects);
  }

  List<Id> putAllByBrandIdSync(
    List<BrandEntity> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'brandId', objects, saveLinks: saveLinks);
  }
}

extension BrandEntityQueryWhereSort
    on QueryBuilder<BrandEntity, BrandEntity, QWhere> {
  QueryBuilder<BrandEntity, BrandEntity, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension BrandEntityQueryWhere
    on QueryBuilder<BrandEntity, BrandEntity, QWhereClause> {
  QueryBuilder<BrandEntity, BrandEntity, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterWhereClause> idNotEqualTo(
    Id id,
  ) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterWhereClause> idBetween(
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterWhereClause> brandIdEqualTo(
    String brandId,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'brandId', value: [brandId]),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterWhereClause> brandIdNotEqualTo(
    String brandId,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'brandId',
                lower: [],
                upper: [brandId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'brandId',
                lower: [brandId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'brandId',
                lower: [brandId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'brandId',
                lower: [],
                upper: [brandId],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension BrandEntityQueryFilter
    on QueryBuilder<BrandEntity, BrandEntity, QFilterCondition> {
  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> brandIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'brandId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  brandIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'brandId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> brandIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'brandId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> brandIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'brandId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  brandIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'brandId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> brandIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'brandId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> brandIdContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'brandId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> brandIdMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'brandId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  brandIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'brandId', value: ''),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  brandIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'brandId', value: ''),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'countries',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'countries',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'countries',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'countries',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'countries',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'countries',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'countries',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'countries',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'countries', value: ''),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'countries', value: ''),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'countries', length, true, length, true);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'countries', 0, true, 0, true);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'countries', 0, false, 999999, true);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'countries', 0, true, length, include);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'countries', length, include, 999999, true);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'countries',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> idBetween(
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'keywords',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'keywords',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'keywords',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'keywords',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'keywords',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'keywords',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'keywords',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'keywords',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'keywords', value: ''),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'keywords', value: ''),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'keywords', length, true, length, true);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'keywords', 0, true, 0, true);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'keywords', 0, false, 999999, true);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'keywords', 0, true, length, include);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'keywords', length, include, 999999, true);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'keywords',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> logoUrlEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'logoUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  logoUrlGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'logoUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> logoUrlLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'logoUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> logoUrlBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'logoUrl',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  logoUrlStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'logoUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> logoUrlEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'logoUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> logoUrlContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'logoUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> logoUrlMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'logoUrl',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  logoUrlIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'logoUrl', value: ''),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  logoUrlIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'logoUrl', value: ''),
      );
    });
  }
}

extension BrandEntityQueryObject
    on QueryBuilder<BrandEntity, BrandEntity, QFilterCondition> {}

extension BrandEntityQueryLinks
    on QueryBuilder<BrandEntity, BrandEntity, QFilterCondition> {}

extension BrandEntityQuerySortBy
    on QueryBuilder<BrandEntity, BrandEntity, QSortBy> {
  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> sortByBrandId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'brandId', Sort.asc);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> sortByBrandIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'brandId', Sort.desc);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> sortByLogoUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'logoUrl', Sort.asc);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> sortByLogoUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'logoUrl', Sort.desc);
    });
  }
}

extension BrandEntityQuerySortThenBy
    on QueryBuilder<BrandEntity, BrandEntity, QSortThenBy> {
  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> thenByBrandId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'brandId', Sort.asc);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> thenByBrandIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'brandId', Sort.desc);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> thenByLogoUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'logoUrl', Sort.asc);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> thenByLogoUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'logoUrl', Sort.desc);
    });
  }
}

extension BrandEntityQueryWhereDistinct
    on QueryBuilder<BrandEntity, BrandEntity, QDistinct> {
  QueryBuilder<BrandEntity, BrandEntity, QDistinct> distinctByBrandId({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'brandId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QDistinct> distinctByCountries() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'countries');
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QDistinct> distinctByKeywords() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'keywords');
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QDistinct> distinctByLogoUrl({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'logoUrl', caseSensitive: caseSensitive);
    });
  }
}

extension BrandEntityQueryProperty
    on QueryBuilder<BrandEntity, BrandEntity, QQueryProperty> {
  QueryBuilder<BrandEntity, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<BrandEntity, String, QQueryOperations> brandIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'brandId');
    });
  }

  QueryBuilder<BrandEntity, List<String>, QQueryOperations>
  countriesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'countries');
    });
  }

  QueryBuilder<BrandEntity, List<String>, QQueryOperations> keywordsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'keywords');
    });
  }

  QueryBuilder<BrandEntity, String, QQueryOperations> logoUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'logoUrl');
    });
  }
}
