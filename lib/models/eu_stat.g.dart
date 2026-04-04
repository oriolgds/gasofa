// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'eu_stat.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetEuStatCollection on Isar {
  IsarCollection<EuStat> get euStats => this.collection();
}

final EuStatSchema = CollectionSchema(
  name: r'EuStat',
  id: BigInt.parse("-6969251911296017467").toInt(),
  properties: {
    r'countryName': PropertySchema(
      id: 0,
      name: r'countryName',
      type: IsarType.string,
    ),
    r'dieselPrice': PropertySchema(
      id: 1,
      name: r'dieselPrice',
      type: IsarType.double,
    ),
    r'flagEmoji': PropertySchema(
      id: 2,
      name: r'flagEmoji',
      type: IsarType.string,
    ),
    r'gasoline95Price': PropertySchema(
      id: 3,
      name: r'gasoline95Price',
      type: IsarType.double,
    ),
    r'hasTaxes': PropertySchema(id: 4, name: r'hasTaxes', type: IsarType.bool),
    r'localizedName': PropertySchema(
      id: 5,
      name: r'localizedName',
      type: IsarType.string,
    ),
    r'reportDate': PropertySchema(
      id: 6,
      name: r'reportDate',
      type: IsarType.string,
    ),
  },

  estimateSize: _euStatEstimateSize,
  serialize: _euStatSerialize,
  deserialize: _euStatDeserialize,
  deserializeProp: _euStatDeserializeProp,
  idName: r'id',
  indexes: {
    r'countryName_hasTaxes': IndexSchema(
      id: BigInt.parse("-4444006190792183436").toInt(),
      name: r'countryName_hasTaxes',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'countryName',
          type: IndexType.hash,
          caseSensitive: true,
        ),
        IndexPropertySchema(
          name: r'hasTaxes',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _euStatGetId,
  getLinks: _euStatGetLinks,
  attach: _euStatAttach,
  version: '3.3.2',
);

int _euStatEstimateSize(
  EuStat object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.countryName.length * 3;
  bytesCount += 3 + object.flagEmoji.length * 3;
  bytesCount += 3 + object.localizedName.length * 3;
  bytesCount += 3 + object.reportDate.length * 3;
  return bytesCount;
}

void _euStatSerialize(
  EuStat object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.countryName);
  writer.writeDouble(offsets[1], object.dieselPrice);
  writer.writeString(offsets[2], object.flagEmoji);
  writer.writeDouble(offsets[3], object.gasoline95Price);
  writer.writeBool(offsets[4], object.hasTaxes);
  writer.writeString(offsets[5], object.localizedName);
  writer.writeString(offsets[6], object.reportDate);
}

EuStat _euStatDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = EuStat(
    countryName: reader.readString(offsets[0]),
    dieselPrice: reader.readDouble(offsets[1]),
    gasoline95Price: reader.readDouble(offsets[3]),
    hasTaxes: reader.readBoolOrNull(offsets[4]) ?? false,
    reportDate: reader.readStringOrNull(offsets[6]) ?? '',
  );
  object.id = id;
  return object;
}

P _euStatDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readDouble(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readDouble(offset)) as P;
    case 4:
      return (reader.readBoolOrNull(offset) ?? false) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (reader.readStringOrNull(offset) ?? '') as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _euStatGetId(EuStat object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _euStatGetLinks(EuStat object) {
  return [];
}

void _euStatAttach(IsarCollection<dynamic> col, Id id, EuStat object) {
  object.id = id;
}

extension EuStatQueryWhereSort on QueryBuilder<EuStat, EuStat, QWhere> {
  QueryBuilder<EuStat, EuStat, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension EuStatQueryWhere on QueryBuilder<EuStat, EuStat, QWhereClause> {
  QueryBuilder<EuStat, EuStat, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<EuStat, EuStat, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterWhereClause> idBetween(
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

  QueryBuilder<EuStat, EuStat, QAfterWhereClause> countryNameEqualToAnyHasTaxes(
    String countryName,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'countryName_hasTaxes',
          value: [countryName],
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterWhereClause>
  countryNameNotEqualToAnyHasTaxes(String countryName) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'countryName_hasTaxes',
                lower: [],
                upper: [countryName],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'countryName_hasTaxes',
                lower: [countryName],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'countryName_hasTaxes',
                lower: [countryName],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'countryName_hasTaxes',
                lower: [],
                upper: [countryName],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterWhereClause> countryNameHasTaxesEqualTo(
    String countryName,
    bool hasTaxes,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'countryName_hasTaxes',
          value: [countryName, hasTaxes],
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterWhereClause>
  countryNameEqualToHasTaxesNotEqualTo(String countryName, bool hasTaxes) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'countryName_hasTaxes',
                lower: [countryName],
                upper: [countryName, hasTaxes],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'countryName_hasTaxes',
                lower: [countryName, hasTaxes],
                includeLower: false,
                upper: [countryName],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'countryName_hasTaxes',
                lower: [countryName, hasTaxes],
                includeLower: false,
                upper: [countryName],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'countryName_hasTaxes',
                lower: [countryName],
                upper: [countryName, hasTaxes],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension EuStatQueryFilter on QueryBuilder<EuStat, EuStat, QFilterCondition> {
  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> countryNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'countryName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> countryNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'countryName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> countryNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'countryName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> countryNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'countryName',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> countryNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'countryName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> countryNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'countryName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> countryNameContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'countryName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> countryNameMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'countryName',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> countryNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'countryName', value: ''),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> countryNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'countryName', value: ''),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> dieselPriceEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'dieselPrice',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> dieselPriceGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'dieselPrice',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> dieselPriceLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'dieselPrice',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> dieselPriceBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'dieselPrice',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> flagEmojiEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'flagEmoji',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> flagEmojiGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'flagEmoji',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> flagEmojiLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'flagEmoji',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> flagEmojiBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'flagEmoji',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> flagEmojiStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'flagEmoji',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> flagEmojiEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'flagEmoji',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> flagEmojiContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'flagEmoji',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> flagEmojiMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'flagEmoji',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> flagEmojiIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'flagEmoji', value: ''),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> flagEmojiIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'flagEmoji', value: ''),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> gasoline95PriceEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'gasoline95Price',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition>
  gasoline95PriceGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'gasoline95Price',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> gasoline95PriceLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'gasoline95Price',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> gasoline95PriceBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'gasoline95Price',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> hasTaxesEqualTo(
    bool value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'hasTaxes', value: value),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> idBetween(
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> localizedNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'localizedName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> localizedNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'localizedName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> localizedNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'localizedName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> localizedNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'localizedName',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> localizedNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'localizedName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> localizedNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'localizedName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> localizedNameContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'localizedName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> localizedNameMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'localizedName',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> localizedNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'localizedName', value: ''),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition>
  localizedNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'localizedName', value: ''),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> reportDateEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'reportDate',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> reportDateGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'reportDate',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> reportDateLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'reportDate',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> reportDateBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'reportDate',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> reportDateStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'reportDate',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> reportDateEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'reportDate',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> reportDateContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'reportDate',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> reportDateMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'reportDate',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> reportDateIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'reportDate', value: ''),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> reportDateIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'reportDate', value: ''),
      );
    });
  }
}

extension EuStatQueryObject on QueryBuilder<EuStat, EuStat, QFilterCondition> {}

extension EuStatQueryLinks on QueryBuilder<EuStat, EuStat, QFilterCondition> {}

extension EuStatQuerySortBy on QueryBuilder<EuStat, EuStat, QSortBy> {
  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByCountryName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'countryName', Sort.asc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByCountryNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'countryName', Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByDieselPrice() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dieselPrice', Sort.asc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByDieselPriceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dieselPrice', Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByFlagEmoji() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'flagEmoji', Sort.asc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByFlagEmojiDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'flagEmoji', Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByGasoline95Price() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gasoline95Price', Sort.asc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByGasoline95PriceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gasoline95Price', Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByHasTaxes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasTaxes', Sort.asc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByHasTaxesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasTaxes', Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByLocalizedName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'localizedName', Sort.asc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByLocalizedNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'localizedName', Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByReportDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reportDate', Sort.asc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByReportDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reportDate', Sort.desc);
    });
  }
}

extension EuStatQuerySortThenBy on QueryBuilder<EuStat, EuStat, QSortThenBy> {
  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByCountryName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'countryName', Sort.asc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByCountryNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'countryName', Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByDieselPrice() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dieselPrice', Sort.asc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByDieselPriceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dieselPrice', Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByFlagEmoji() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'flagEmoji', Sort.asc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByFlagEmojiDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'flagEmoji', Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByGasoline95Price() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gasoline95Price', Sort.asc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByGasoline95PriceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gasoline95Price', Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByHasTaxes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasTaxes', Sort.asc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByHasTaxesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasTaxes', Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByLocalizedName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'localizedName', Sort.asc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByLocalizedNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'localizedName', Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByReportDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reportDate', Sort.asc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByReportDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reportDate', Sort.desc);
    });
  }
}

extension EuStatQueryWhereDistinct on QueryBuilder<EuStat, EuStat, QDistinct> {
  QueryBuilder<EuStat, EuStat, QDistinct> distinctByCountryName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'countryName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EuStat, EuStat, QDistinct> distinctByDieselPrice() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dieselPrice');
    });
  }

  QueryBuilder<EuStat, EuStat, QDistinct> distinctByFlagEmoji({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'flagEmoji', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EuStat, EuStat, QDistinct> distinctByGasoline95Price() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'gasoline95Price');
    });
  }

  QueryBuilder<EuStat, EuStat, QDistinct> distinctByHasTaxes() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hasTaxes');
    });
  }

  QueryBuilder<EuStat, EuStat, QDistinct> distinctByLocalizedName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'localizedName',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QDistinct> distinctByReportDate({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'reportDate', caseSensitive: caseSensitive);
    });
  }
}

extension EuStatQueryProperty on QueryBuilder<EuStat, EuStat, QQueryProperty> {
  QueryBuilder<EuStat, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<EuStat, String, QQueryOperations> countryNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'countryName');
    });
  }

  QueryBuilder<EuStat, double, QQueryOperations> dieselPriceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dieselPrice');
    });
  }

  QueryBuilder<EuStat, String, QQueryOperations> flagEmojiProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'flagEmoji');
    });
  }

  QueryBuilder<EuStat, double, QQueryOperations> gasoline95PriceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'gasoline95Price');
    });
  }

  QueryBuilder<EuStat, bool, QQueryOperations> hasTaxesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hasTaxes');
    });
  }

  QueryBuilder<EuStat, String, QQueryOperations> localizedNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'localizedName');
    });
  }

  QueryBuilder<EuStat, String, QQueryOperations> reportDateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'reportDate');
    });
  }
}
