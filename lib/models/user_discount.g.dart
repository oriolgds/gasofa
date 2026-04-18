// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_discount.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetUserDiscountCollection on Isar {
  IsarCollection<UserDiscount> get userDiscounts => this.collection();
}

const UserDiscountSchema = CollectionSchema(
  name: r'UserDiscount',
  id: 821172230270541799,
  properties: {
    r'amount': PropertySchema(id: 0, name: r'amount', type: IsarType.double),
    r'brandId': PropertySchema(id: 1, name: r'brandId', type: IsarType.string),
    r'colorIndex': PropertySchema(
      id: 2,
      name: r'colorIndex',
      type: IsarType.long,
    ),
    r'isEnabled': PropertySchema(
      id: 3,
      name: r'isEnabled',
      type: IsarType.bool,
    ),
    r'isPercentage': PropertySchema(
      id: 4,
      name: r'isPercentage',
      type: IsarType.bool,
    ),
    r'rules': PropertySchema(
      id: 5,
      name: r'rules',
      type: IsarType.objectList,

      target: r'DiscountRule',
    ),
    r'stationIds': PropertySchema(
      id: 6,
      name: r'stationIds',
      type: IsarType.stringList,
    ),
    r'title': PropertySchema(id: 7, name: r'title', type: IsarType.string),
  },

  estimateSize: _userDiscountEstimateSize,
  serialize: _userDiscountSerialize,
  deserialize: _userDiscountDeserialize,
  deserializeProp: _userDiscountDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {r'DiscountRule': DiscountRuleSchema},

  getId: _userDiscountGetId,
  getLinks: _userDiscountGetLinks,
  attach: _userDiscountAttach,
  version: '3.3.2',
);

int _userDiscountEstimateSize(
  UserDiscount object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.brandId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.rules.length * 3;
  {
    final offsets = allOffsets[DiscountRule]!;
    for (var i = 0; i < object.rules.length; i++) {
      final value = object.rules[i];
      bytesCount += DiscountRuleSchema.estimateSize(value, offsets, allOffsets);
    }
  }
  bytesCount += 3 + object.stationIds.length * 3;
  {
    for (var i = 0; i < object.stationIds.length; i++) {
      final value = object.stationIds[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.title.length * 3;
  return bytesCount;
}

void _userDiscountSerialize(
  UserDiscount object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDouble(offsets[0], object.amount);
  writer.writeString(offsets[1], object.brandId);
  writer.writeLong(offsets[2], object.colorIndex);
  writer.writeBool(offsets[3], object.isEnabled);
  writer.writeBool(offsets[4], object.isPercentage);
  writer.writeObjectList<DiscountRule>(
    offsets[5],
    allOffsets,
    DiscountRuleSchema.serialize,
    object.rules,
  );
  writer.writeStringList(offsets[6], object.stationIds);
  writer.writeString(offsets[7], object.title);
}

UserDiscount _userDiscountDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = UserDiscount(
    amount: reader.readDoubleOrNull(offsets[0]) ?? 0.0,
    brandId: reader.readStringOrNull(offsets[1]),
    colorIndex: reader.readLongOrNull(offsets[2]),
    isEnabled: reader.readBoolOrNull(offsets[3]) ?? true,
    isPercentage: reader.readBoolOrNull(offsets[4]) ?? false,
    rules:
        reader.readObjectList<DiscountRule>(
          offsets[5],
          DiscountRuleSchema.deserialize,
          allOffsets,
          DiscountRule(),
        ) ??
        const [],
    stationIds: reader.readStringList(offsets[6]) ?? const [],
    title: reader.readStringOrNull(offsets[7]) ?? '',
  );
  object.id = id;
  return object;
}

P _userDiscountDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDoubleOrNull(offset) ?? 0.0) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readLongOrNull(offset)) as P;
    case 3:
      return (reader.readBoolOrNull(offset) ?? true) as P;
    case 4:
      return (reader.readBoolOrNull(offset) ?? false) as P;
    case 5:
      return (reader.readObjectList<DiscountRule>(
                offset,
                DiscountRuleSchema.deserialize,
                allOffsets,
                DiscountRule(),
              ) ??
              const [])
          as P;
    case 6:
      return (reader.readStringList(offset) ?? const []) as P;
    case 7:
      return (reader.readStringOrNull(offset) ?? '') as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _userDiscountGetId(UserDiscount object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _userDiscountGetLinks(UserDiscount object) {
  return [];
}

void _userDiscountAttach(
  IsarCollection<dynamic> col,
  Id id,
  UserDiscount object,
) {
  object.id = id;
}

extension UserDiscountQueryWhereSort
    on QueryBuilder<UserDiscount, UserDiscount, QWhere> {
  QueryBuilder<UserDiscount, UserDiscount, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension UserDiscountQueryWhere
    on QueryBuilder<UserDiscount, UserDiscount, QWhereClause> {
  QueryBuilder<UserDiscount, UserDiscount, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterWhereClause> idNotEqualTo(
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

  QueryBuilder<UserDiscount, UserDiscount, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterWhereClause> idBetween(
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

extension UserDiscountQueryFilter
    on QueryBuilder<UserDiscount, UserDiscount, QFilterCondition> {
  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> amountEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'amount',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  amountGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'amount',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  amountLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'amount',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> amountBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'amount',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'brandId'),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'brandId'),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdEqualTo(String? value, {bool caseSensitive = true}) {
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

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdGreaterThan(
    String? value, {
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

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdLessThan(
    String? value, {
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

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdBetween(
    String? lower,
    String? upper, {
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

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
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

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdEndsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdContains(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdMatches(String pattern, {bool caseSensitive = true}) {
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

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'brandId', value: ''),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'brandId', value: ''),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  colorIndexIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'colorIndex'),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  colorIndexIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'colorIndex'),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  colorIndexEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'colorIndex', value: value),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  colorIndexGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'colorIndex',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  colorIndexLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'colorIndex',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  colorIndexBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'colorIndex',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> idBetween(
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

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  isEnabledEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isEnabled', value: value),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  isPercentageEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isPercentage', value: value),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  rulesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'rules', length, true, length, true);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  rulesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'rules', 0, true, 0, true);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  rulesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'rules', 0, false, 999999, true);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  rulesLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'rules', 0, true, length, include);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  rulesLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'rules', length, include, 999999, true);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  rulesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'rules',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsElementEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'stationIds',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'stationIds',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'stationIds',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'stationIds',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsElementStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'stationIds',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsElementEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'stationIds',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'stationIds',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'stationIds',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'stationIds', value: ''),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'stationIds', value: ''),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'stationIds', length, true, length, true);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'stationIds', 0, true, 0, true);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'stationIds', 0, false, 999999, true);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'stationIds', 0, true, length, include);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'stationIds', length, include, 999999, true);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'stationIds',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> titleEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  titleGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> titleLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> titleBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'title',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  titleStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> titleEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> titleContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> titleMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'title',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  titleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'title', value: ''),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  titleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'title', value: ''),
      );
    });
  }
}

extension UserDiscountQueryObject
    on QueryBuilder<UserDiscount, UserDiscount, QFilterCondition> {
  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> rulesElement(
    FilterQuery<DiscountRule> q,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'rules');
    });
  }
}

extension UserDiscountQueryLinks
    on QueryBuilder<UserDiscount, UserDiscount, QFilterCondition> {}

extension UserDiscountQuerySortBy
    on QueryBuilder<UserDiscount, UserDiscount, QSortBy> {
  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'amount', Sort.asc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'amount', Sort.desc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByBrandId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'brandId', Sort.asc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByBrandIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'brandId', Sort.desc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByColorIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'colorIndex', Sort.asc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy>
  sortByColorIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'colorIndex', Sort.desc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByIsEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isEnabled', Sort.asc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByIsEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isEnabled', Sort.desc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByIsPercentage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isPercentage', Sort.asc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy>
  sortByIsPercentageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isPercentage', Sort.desc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }
}

extension UserDiscountQuerySortThenBy
    on QueryBuilder<UserDiscount, UserDiscount, QSortThenBy> {
  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'amount', Sort.asc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'amount', Sort.desc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByBrandId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'brandId', Sort.asc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByBrandIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'brandId', Sort.desc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByColorIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'colorIndex', Sort.asc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy>
  thenByColorIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'colorIndex', Sort.desc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByIsEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isEnabled', Sort.asc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByIsEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isEnabled', Sort.desc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByIsPercentage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isPercentage', Sort.asc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy>
  thenByIsPercentageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isPercentage', Sort.desc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }
}

extension UserDiscountQueryWhereDistinct
    on QueryBuilder<UserDiscount, UserDiscount, QDistinct> {
  QueryBuilder<UserDiscount, UserDiscount, QDistinct> distinctByAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'amount');
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QDistinct> distinctByBrandId({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'brandId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QDistinct> distinctByColorIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'colorIndex');
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QDistinct> distinctByIsEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isEnabled');
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QDistinct> distinctByIsPercentage() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isPercentage');
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QDistinct> distinctByStationIds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'stationIds');
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QDistinct> distinctByTitle({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'title', caseSensitive: caseSensitive);
    });
  }
}

extension UserDiscountQueryProperty
    on QueryBuilder<UserDiscount, UserDiscount, QQueryProperty> {
  QueryBuilder<UserDiscount, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<UserDiscount, double, QQueryOperations> amountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'amount');
    });
  }

  QueryBuilder<UserDiscount, String?, QQueryOperations> brandIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'brandId');
    });
  }

  QueryBuilder<UserDiscount, int?, QQueryOperations> colorIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'colorIndex');
    });
  }

  QueryBuilder<UserDiscount, bool, QQueryOperations> isEnabledProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isEnabled');
    });
  }

  QueryBuilder<UserDiscount, bool, QQueryOperations> isPercentageProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isPercentage');
    });
  }

  QueryBuilder<UserDiscount, List<DiscountRule>, QQueryOperations>
  rulesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rules');
    });
  }

  QueryBuilder<UserDiscount, List<String>, QQueryOperations>
  stationIdsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'stationIds');
    });
  }

  QueryBuilder<UserDiscount, String, QQueryOperations> titleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'title');
    });
  }
}

// **************************************************************************
// IsarEmbeddedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const DiscountRuleSchema = Schema(
  name: r'DiscountRule',
  id: -4997253218653062691,
  properties: {
    r'logicalOperator': PropertySchema(
      id: 0,
      name: r'logicalOperator',
      type: IsarType.string,
    ),
    r'target': PropertySchema(id: 1, name: r'target', type: IsarType.string),
    r'value': PropertySchema(id: 2, name: r'value', type: IsarType.string),
  },

  estimateSize: _discountRuleEstimateSize,
  serialize: _discountRuleSerialize,
  deserialize: _discountRuleDeserialize,
  deserializeProp: _discountRuleDeserializeProp,
);

int _discountRuleEstimateSize(
  DiscountRule object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.logicalOperator;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.target;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.value;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _discountRuleSerialize(
  DiscountRule object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.logicalOperator);
  writer.writeString(offsets[1], object.target);
  writer.writeString(offsets[2], object.value);
}

DiscountRule _discountRuleDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = DiscountRule(
    logicalOperator: reader.readStringOrNull(offsets[0]),
    target: reader.readStringOrNull(offsets[1]),
    value: reader.readStringOrNull(offsets[2]),
  );
  return object;
}

P _discountRuleDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension DiscountRuleQueryFilter
    on QueryBuilder<DiscountRule, DiscountRule, QFilterCondition> {
  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'logicalOperator'),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'logicalOperator'),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'logicalOperator',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'logicalOperator',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'logicalOperator',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'logicalOperator',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'logicalOperator',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'logicalOperator',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'logicalOperator',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'logicalOperator',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'logicalOperator', value: ''),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'logicalOperator', value: ''),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  targetIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'target'),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  targetIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'target'),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition> targetEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'target',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  targetGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'target',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  targetLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'target',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition> targetBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'target',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  targetStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'target',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  targetEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'target',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  targetContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'target',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition> targetMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'target',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  targetIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'target', value: ''),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  targetIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'target', value: ''),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  valueIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'value'),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  valueIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'value'),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition> valueEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'value',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  valueGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'value',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition> valueLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'value',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition> valueBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'value',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  valueStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'value',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition> valueEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'value',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition> valueContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'value',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition> valueMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'value',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  valueIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'value', value: ''),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  valueIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'value', value: ''),
      );
    });
  }
}

extension DiscountRuleQueryObject
    on QueryBuilder<DiscountRule, DiscountRule, QFilterCondition> {}
