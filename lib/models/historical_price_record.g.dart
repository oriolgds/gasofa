// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'historical_price_record.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetHistoricalPriceRecordCollection on Isar {
  IsarCollection<HistoricalPriceRecord> get historicalPriceRecords =>
      this.collection();
}

const HistoricalPriceRecordSchema = CollectionSchema(
  name: r'HistoricalPriceRecord',
  id: 603645751302879029,
  properties: {
    r'date': PropertySchema(id: 0, name: r'date', type: IsarType.dateTime),
    r'diesel': PropertySchema(id: 1, name: r'diesel', type: IsarType.double),
    r'dieselB': PropertySchema(id: 2, name: r'dieselB', type: IsarType.double),
    r'dieselPremium': PropertySchema(
      id: 3,
      name: r'dieselPremium',
      type: IsarType.double,
    ),
    r'g95': PropertySchema(id: 4, name: r'g95', type: IsarType.double),
    r'g98': PropertySchema(id: 5, name: r'g98', type: IsarType.double),
    r'glp': PropertySchema(id: 6, name: r'glp', type: IsarType.double),
    r'gnc': PropertySchema(id: 7, name: r'gnc', type: IsarType.double),
    r'interval': PropertySchema(
      id: 8,
      name: r'interval',
      type: IsarType.string,
    ),
    r'stationId': PropertySchema(
      id: 9,
      name: r'stationId',
      type: IsarType.string,
    ),
  },

  estimateSize: _historicalPriceRecordEstimateSize,
  serialize: _historicalPriceRecordSerialize,
  deserialize: _historicalPriceRecordDeserialize,
  deserializeProp: _historicalPriceRecordDeserializeProp,
  idName: r'id',
  indexes: {
    r'stationId_interval': IndexSchema(
      id: 7918245152713020322,
      name: r'stationId_interval',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'stationId',
          type: IndexType.hash,
          caseSensitive: true,
        ),
        IndexPropertySchema(
          name: r'interval',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _historicalPriceRecordGetId,
  getLinks: _historicalPriceRecordGetLinks,
  attach: _historicalPriceRecordAttach,
  version: '3.3.2',
);

int _historicalPriceRecordEstimateSize(
  HistoricalPriceRecord object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.interval.length * 3;
  bytesCount += 3 + object.stationId.length * 3;
  return bytesCount;
}

void _historicalPriceRecordSerialize(
  HistoricalPriceRecord object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.date);
  writer.writeDouble(offsets[1], object.diesel);
  writer.writeDouble(offsets[2], object.dieselB);
  writer.writeDouble(offsets[3], object.dieselPremium);
  writer.writeDouble(offsets[4], object.g95);
  writer.writeDouble(offsets[5], object.g98);
  writer.writeDouble(offsets[6], object.glp);
  writer.writeDouble(offsets[7], object.gnc);
  writer.writeString(offsets[8], object.interval);
  writer.writeString(offsets[9], object.stationId);
}

HistoricalPriceRecord _historicalPriceRecordDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = HistoricalPriceRecord();
  object.date = reader.readDateTime(offsets[0]);
  object.diesel = reader.readDoubleOrNull(offsets[1]);
  object.dieselB = reader.readDoubleOrNull(offsets[2]);
  object.dieselPremium = reader.readDoubleOrNull(offsets[3]);
  object.g95 = reader.readDoubleOrNull(offsets[4]);
  object.g98 = reader.readDoubleOrNull(offsets[5]);
  object.glp = reader.readDoubleOrNull(offsets[6]);
  object.gnc = reader.readDoubleOrNull(offsets[7]);
  object.id = id;
  object.interval = reader.readString(offsets[8]);
  object.stationId = reader.readString(offsets[9]);
  return object;
}

P _historicalPriceRecordDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readDoubleOrNull(offset)) as P;
    case 2:
      return (reader.readDoubleOrNull(offset)) as P;
    case 3:
      return (reader.readDoubleOrNull(offset)) as P;
    case 4:
      return (reader.readDoubleOrNull(offset)) as P;
    case 5:
      return (reader.readDoubleOrNull(offset)) as P;
    case 6:
      return (reader.readDoubleOrNull(offset)) as P;
    case 7:
      return (reader.readDoubleOrNull(offset)) as P;
    case 8:
      return (reader.readString(offset)) as P;
    case 9:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _historicalPriceRecordGetId(HistoricalPriceRecord object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _historicalPriceRecordGetLinks(
  HistoricalPriceRecord object,
) {
  return [];
}

void _historicalPriceRecordAttach(
  IsarCollection<dynamic> col,
  Id id,
  HistoricalPriceRecord object,
) {
  object.id = id;
}

extension HistoricalPriceRecordQueryWhereSort
    on QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QWhere> {
  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterWhere>
  anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension HistoricalPriceRecordQueryWhere
    on
        QueryBuilder<
          HistoricalPriceRecord,
          HistoricalPriceRecord,
          QWhereClause
        > {
  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterWhereClause>
  idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterWhereClause>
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

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterWhereClause>
  idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterWhereClause>
  idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterWhereClause>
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

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterWhereClause>
  stationIdEqualToAnyInterval(String stationId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'stationId_interval',
          value: [stationId],
        ),
      );
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterWhereClause>
  stationIdNotEqualToAnyInterval(String stationId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'stationId_interval',
                lower: [],
                upper: [stationId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'stationId_interval',
                lower: [stationId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'stationId_interval',
                lower: [stationId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'stationId_interval',
                lower: [],
                upper: [stationId],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterWhereClause>
  stationIdIntervalEqualTo(String stationId, String interval) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'stationId_interval',
          value: [stationId, interval],
        ),
      );
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterWhereClause>
  stationIdEqualToIntervalNotEqualTo(String stationId, String interval) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'stationId_interval',
                lower: [stationId],
                upper: [stationId, interval],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'stationId_interval',
                lower: [stationId, interval],
                includeLower: false,
                upper: [stationId],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'stationId_interval',
                lower: [stationId, interval],
                includeLower: false,
                upper: [stationId],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'stationId_interval',
                lower: [stationId],
                upper: [stationId, interval],
                includeUpper: false,
              ),
            );
      }
    });
  }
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
  dateEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'date', value: value),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dateGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'date',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dateLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'date',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dateBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'date',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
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
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'diesel'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'diesel'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselEqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'diesel',
          value: value,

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
  dieselGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'diesel',
          value: value,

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
  dieselLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'diesel',
          value: value,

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
  dieselBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'diesel',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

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
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'dieselB'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselBIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'dieselB'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselBEqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'dieselB',
          value: value,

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
  dieselBGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'dieselB',
          value: value,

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
  dieselBLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'dieselB',
          value: value,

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
  dieselBBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'dieselB',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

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
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'dieselPremium'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselPremiumIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'dieselPremium'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  dieselPremiumEqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'dieselPremium',
          value: value,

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
  dieselPremiumGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'dieselPremium',
          value: value,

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
  dieselPremiumLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'dieselPremium',
          value: value,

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
  dieselPremiumBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'dieselPremium',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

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
  g95IsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'g95'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  g95IsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'g95'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  g95EqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'g95',
          value: value,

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
  g95GreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'g95',
          value: value,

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
  g95LessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'g95',
          value: value,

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
  g95Between(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'g95',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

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
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'g98'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  g98IsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'g98'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  g98EqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'g98',
          value: value,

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
  g98GreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'g98',
          value: value,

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
  g98LessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'g98',
          value: value,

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
  g98Between(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'g98',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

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
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'glp'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  glpIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'glp'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  glpEqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'glp',
          value: value,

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
  glpGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'glp',
          value: value,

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
  glpLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'glp',
          value: value,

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
  glpBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'glp',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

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
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'gnc'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  gncIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'gnc'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  gncEqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'gnc',
          value: value,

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
  gncGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'gnc',
          value: value,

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
  gncLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'gnc',
          value: value,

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
  gncBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'gnc',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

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
  idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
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
    HistoricalPriceRecord,
    HistoricalPriceRecord,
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
    HistoricalPriceRecord,
    HistoricalPriceRecord,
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
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  intervalEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'interval',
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
  intervalGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'interval',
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
  intervalLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'interval',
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
  intervalBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'interval',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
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
        FilterCondition.startsWith(
          property: r'interval',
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
        FilterCondition.endsWith(
          property: r'interval',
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
        FilterCondition.contains(
          property: r'interval',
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
        FilterCondition.matches(
          property: r'interval',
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
        FilterCondition.equalTo(property: r'interval', value: ''),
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
        FilterCondition.greaterThan(property: r'interval', value: ''),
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
        FilterCondition.equalTo(
          property: r'stationId',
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

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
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

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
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

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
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

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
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

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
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

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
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

  QueryBuilder<
    HistoricalPriceRecord,
    HistoricalPriceRecord,
    QAfterFilterCondition
  >
  stationIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'stationId', value: ''),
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
        FilterCondition.greaterThan(property: r'stationId', value: ''),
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

extension HistoricalPriceRecordQueryLinks
    on
        QueryBuilder<
          HistoricalPriceRecord,
          HistoricalPriceRecord,
          QFilterCondition
        > {}

extension HistoricalPriceRecordQuerySortBy
    on QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QSortBy> {
  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByDiesel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'diesel', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByDieselDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'diesel', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByDieselB() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dieselB', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByDieselBDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dieselB', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByDieselPremium() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dieselPremium', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByDieselPremiumDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dieselPremium', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByG95() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'g95', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByG95Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'g95', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByG98() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'g98', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByG98Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'g98', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByGlp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'glp', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByGlpDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'glp', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByGnc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gnc', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByGncDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gnc', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByInterval() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'interval', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByIntervalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'interval', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByStationId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stationId', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  sortByStationIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stationId', Sort.desc);
    });
  }
}

extension HistoricalPriceRecordQuerySortThenBy
    on QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QSortThenBy> {
  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByDiesel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'diesel', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByDieselDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'diesel', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByDieselB() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dieselB', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByDieselBDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dieselB', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByDieselPremium() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dieselPremium', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByDieselPremiumDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dieselPremium', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByG95() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'g95', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByG95Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'g95', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByG98() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'g98', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByG98Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'g98', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByGlp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'glp', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByGlpDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'glp', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByGnc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gnc', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByGncDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gnc', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByInterval() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'interval', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByIntervalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'interval', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByStationId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stationId', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QAfterSortBy>
  thenByStationIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stationId', Sort.desc);
    });
  }
}

extension HistoricalPriceRecordQueryWhereDistinct
    on QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QDistinct> {
  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QDistinct>
  distinctByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'date');
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QDistinct>
  distinctByDiesel() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'diesel');
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QDistinct>
  distinctByDieselB() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dieselB');
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QDistinct>
  distinctByDieselPremium() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dieselPremium');
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QDistinct>
  distinctByG95() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'g95');
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QDistinct>
  distinctByG98() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'g98');
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QDistinct>
  distinctByGlp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'glp');
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QDistinct>
  distinctByGnc() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'gnc');
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QDistinct>
  distinctByInterval({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'interval', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoricalPriceRecord, HistoricalPriceRecord, QDistinct>
  distinctByStationId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'stationId', caseSensitive: caseSensitive);
    });
  }
}

extension HistoricalPriceRecordQueryProperty
    on
        QueryBuilder<
          HistoricalPriceRecord,
          HistoricalPriceRecord,
          QQueryProperty
        > {
  QueryBuilder<HistoricalPriceRecord, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<HistoricalPriceRecord, DateTime, QQueryOperations>
  dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'date');
    });
  }

  QueryBuilder<HistoricalPriceRecord, double?, QQueryOperations>
  dieselProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'diesel');
    });
  }

  QueryBuilder<HistoricalPriceRecord, double?, QQueryOperations>
  dieselBProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dieselB');
    });
  }

  QueryBuilder<HistoricalPriceRecord, double?, QQueryOperations>
  dieselPremiumProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dieselPremium');
    });
  }

  QueryBuilder<HistoricalPriceRecord, double?, QQueryOperations> g95Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'g95');
    });
  }

  QueryBuilder<HistoricalPriceRecord, double?, QQueryOperations> g98Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'g98');
    });
  }

  QueryBuilder<HistoricalPriceRecord, double?, QQueryOperations> glpProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'glp');
    });
  }

  QueryBuilder<HistoricalPriceRecord, double?, QQueryOperations> gncProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'gnc');
    });
  }

  QueryBuilder<HistoricalPriceRecord, String, QQueryOperations>
  intervalProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'interval');
    });
  }

  QueryBuilder<HistoricalPriceRecord, String, QQueryOperations>
  stationIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'stationId');
    });
  }
}
