// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'historical_price_entity.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetHistoricalPriceEntityCollection on Isar {
  IsarCollection<HistoricalPriceEntity> get historicalPriceEntitys =>
      this.collection();
}

final HistoricalPriceEntitySchema = CollectionSchema(
  name: r'HistoricalPriceEntity',
  id: BigInt.parse("-2712895087531559908").toInt(),
  properties: {
    r'date': PropertySchema(id: 0, name: r'date', type: IsarType.dateTime),
    r'priceDieselA': PropertySchema(
      id: 1,
      name: r'priceDieselA',
      type: IsarType.double,
    ),
    r'priceDieselB': PropertySchema(
      id: 2,
      name: r'priceDieselB',
      type: IsarType.double,
    ),
    r'priceDieselPremium': PropertySchema(
      id: 3,
      name: r'priceDieselPremium',
      type: IsarType.double,
    ),
    r'priceGasolina95': PropertySchema(
      id: 4,
      name: r'priceGasolina95',
      type: IsarType.double,
    ),
    r'priceGasolina98': PropertySchema(
      id: 5,
      name: r'priceGasolina98',
      type: IsarType.double,
    ),
    r'priceGlp': PropertySchema(
      id: 6,
      name: r'priceGlp',
      type: IsarType.double,
    ),
    r'priceGnc': PropertySchema(
      id: 7,
      name: r'priceGnc',
      type: IsarType.double,
    ),
    r'stationId': PropertySchema(
      id: 8,
      name: r'stationId',
      type: IsarType.string,
    ),
    r'stationIdWithDate': PropertySchema(
      id: 9,
      name: r'stationIdWithDate',
      type: IsarType.string,
    ),
  },

  estimateSize: _historicalPriceEntityEstimateSize,
  serialize: _historicalPriceEntitySerialize,
  deserialize: _historicalPriceEntityDeserialize,
  deserializeProp: _historicalPriceEntityDeserializeProp,
  idName: r'id',
  indexes: {
    r'stationId': IndexSchema(
      id: BigInt.parse("4702835299779894007").toInt(),
      name: r'stationId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'stationId',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
    r'stationIdWithDate_date': IndexSchema(
      id: BigInt.parse("-1010484047322724090").toInt(),
      name: r'stationIdWithDate_date',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'stationIdWithDate',
          type: IndexType.hash,
          caseSensitive: true,
        ),
        IndexPropertySchema(
          name: r'date',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _historicalPriceEntityGetId,
  getLinks: _historicalPriceEntityGetLinks,
  attach: _historicalPriceEntityAttach,
  version: '3.3.2',
);

int _historicalPriceEntityEstimateSize(
  HistoricalPriceEntity object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.stationId.length * 3;
  bytesCount += 3 + object.stationIdWithDate.length * 3;
  return bytesCount;
}

void _historicalPriceEntitySerialize(
  HistoricalPriceEntity object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.date);
  writer.writeDouble(offsets[1], object.priceDieselA);
  writer.writeDouble(offsets[2], object.priceDieselB);
  writer.writeDouble(offsets[3], object.priceDieselPremium);
  writer.writeDouble(offsets[4], object.priceGasolina95);
  writer.writeDouble(offsets[5], object.priceGasolina98);
  writer.writeDouble(offsets[6], object.priceGlp);
  writer.writeDouble(offsets[7], object.priceGnc);
  writer.writeString(offsets[8], object.stationId);
  writer.writeString(offsets[9], object.stationIdWithDate);
}

HistoricalPriceEntity _historicalPriceEntityDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = HistoricalPriceEntity();
  object.date = reader.readDateTime(offsets[0]);
  object.id = id;
  object.priceDieselA = reader.readDoubleOrNull(offsets[1]);
  object.priceDieselB = reader.readDoubleOrNull(offsets[2]);
  object.priceDieselPremium = reader.readDoubleOrNull(offsets[3]);
  object.priceGasolina95 = reader.readDoubleOrNull(offsets[4]);
  object.priceGasolina98 = reader.readDoubleOrNull(offsets[5]);
  object.priceGlp = reader.readDoubleOrNull(offsets[6]);
  object.priceGnc = reader.readDoubleOrNull(offsets[7]);
  object.stationId = reader.readString(offsets[8]);
  object.stationIdWithDate = reader.readString(offsets[9]);
  return object;
}

P _historicalPriceEntityDeserializeProp<P>(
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

Id _historicalPriceEntityGetId(HistoricalPriceEntity object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _historicalPriceEntityGetLinks(
  HistoricalPriceEntity object,
) {
  return [];
}

void _historicalPriceEntityAttach(
  IsarCollection<dynamic> col,
  Id id,
  HistoricalPriceEntity object,
) {
  object.id = id;
}

extension HistoricalPriceEntityByIndex
    on IsarCollection<HistoricalPriceEntity> {
  Future<HistoricalPriceEntity?> getByStationIdWithDateDate(
    String stationIdWithDate,
    DateTime date,
  ) {
    return getByIndex(r'stationIdWithDate_date', [stationIdWithDate, date]);
  }

  HistoricalPriceEntity? getByStationIdWithDateDateSync(
    String stationIdWithDate,
    DateTime date,
  ) {
    return getByIndexSync(r'stationIdWithDate_date', [stationIdWithDate, date]);
  }

  Future<bool> deleteByStationIdWithDateDate(
    String stationIdWithDate,
    DateTime date,
  ) {
    return deleteByIndex(r'stationIdWithDate_date', [stationIdWithDate, date]);
  }

  bool deleteByStationIdWithDateDateSync(
    String stationIdWithDate,
    DateTime date,
  ) {
    return deleteByIndexSync(r'stationIdWithDate_date', [
      stationIdWithDate,
      date,
    ]);
  }

  Future<List<HistoricalPriceEntity?>> getAllByStationIdWithDateDate(
    List<String> stationIdWithDateValues,
    List<DateTime> dateValues,
  ) {
    final len = stationIdWithDateValues.length;
    assert(
      dateValues.length == len,
      'All index values must have the same length',
    );
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([stationIdWithDateValues[i], dateValues[i]]);
    }

    return getAllByIndex(r'stationIdWithDate_date', values);
  }

  List<HistoricalPriceEntity?> getAllByStationIdWithDateDateSync(
    List<String> stationIdWithDateValues,
    List<DateTime> dateValues,
  ) {
    final len = stationIdWithDateValues.length;
    assert(
      dateValues.length == len,
      'All index values must have the same length',
    );
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([stationIdWithDateValues[i], dateValues[i]]);
    }

    return getAllByIndexSync(r'stationIdWithDate_date', values);
  }

  Future<int> deleteAllByStationIdWithDateDate(
    List<String> stationIdWithDateValues,
    List<DateTime> dateValues,
  ) {
    final len = stationIdWithDateValues.length;
    assert(
      dateValues.length == len,
      'All index values must have the same length',
    );
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([stationIdWithDateValues[i], dateValues[i]]);
    }

    return deleteAllByIndex(r'stationIdWithDate_date', values);
  }

  int deleteAllByStationIdWithDateDateSync(
    List<String> stationIdWithDateValues,
    List<DateTime> dateValues,
  ) {
    final len = stationIdWithDateValues.length;
    assert(
      dateValues.length == len,
      'All index values must have the same length',
    );
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([stationIdWithDateValues[i], dateValues[i]]);
    }

    return deleteAllByIndexSync(r'stationIdWithDate_date', values);
  }

  Future<Id> putByStationIdWithDateDate(HistoricalPriceEntity object) {
    return putByIndex(r'stationIdWithDate_date', object);
  }

  Id putByStationIdWithDateDateSync(
    HistoricalPriceEntity object, {
    bool saveLinks = true,
  }) {
    return putByIndexSync(
      r'stationIdWithDate_date',
      object,
      saveLinks: saveLinks,
    );
  }

  Future<List<Id>> putAllByStationIdWithDateDate(
    List<HistoricalPriceEntity> objects,
  ) {
    return putAllByIndex(r'stationIdWithDate_date', objects);
  }

  List<Id> putAllByStationIdWithDateDateSync(
    List<HistoricalPriceEntity> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(
      r'stationIdWithDate_date',
      objects,
      saveLinks: saveLinks,
    );
  }
}

extension HistoricalPriceEntityQueryWhereSort
    on QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QWhere> {
  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterWhere>
  anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension HistoricalPriceEntityQueryWhere
    on
        QueryBuilder<
          HistoricalPriceEntity,
          HistoricalPriceEntity,
          QWhereClause
        > {
  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterWhereClause>
  idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterWhereClause>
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

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterWhereClause>
  idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterWhereClause>
  idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterWhereClause>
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

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterWhereClause>
  stationIdEqualTo(String stationId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'stationId', value: [stationId]),
      );
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterWhereClause>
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

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterWhereClause>
  stationIdWithDateEqualToAnyDate(String stationIdWithDate) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'stationIdWithDate_date',
          value: [stationIdWithDate],
        ),
      );
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterWhereClause>
  stationIdWithDateNotEqualToAnyDate(String stationIdWithDate) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'stationIdWithDate_date',
                lower: [],
                upper: [stationIdWithDate],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'stationIdWithDate_date',
                lower: [stationIdWithDate],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'stationIdWithDate_date',
                lower: [stationIdWithDate],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'stationIdWithDate_date',
                lower: [],
                upper: [stationIdWithDate],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterWhereClause>
  stationIdWithDateDateEqualTo(String stationIdWithDate, DateTime date) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'stationIdWithDate_date',
          value: [stationIdWithDate, date],
        ),
      );
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterWhereClause>
  stationIdWithDateEqualToDateNotEqualTo(
    String stationIdWithDate,
    DateTime date,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'stationIdWithDate_date',
                lower: [stationIdWithDate],
                upper: [stationIdWithDate, date],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'stationIdWithDate_date',
                lower: [stationIdWithDate, date],
                includeLower: false,
                upper: [stationIdWithDate],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'stationIdWithDate_date',
                lower: [stationIdWithDate, date],
                includeLower: false,
                upper: [stationIdWithDate],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'stationIdWithDate_date',
                lower: [stationIdWithDate],
                upper: [stationIdWithDate, date],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterWhereClause>
  stationIdWithDateEqualToDateGreaterThan(
    String stationIdWithDate,
    DateTime date, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'stationIdWithDate_date',
          lower: [stationIdWithDate, date],
          includeLower: include,
          upper: [stationIdWithDate],
        ),
      );
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterWhereClause>
  stationIdWithDateEqualToDateLessThan(
    String stationIdWithDate,
    DateTime date, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'stationIdWithDate_date',
          lower: [stationIdWithDate],
          upper: [stationIdWithDate, date],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterWhereClause>
  stationIdWithDateEqualToDateBetween(
    String stationIdWithDate,
    DateTime lowerDate,
    DateTime upperDate, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'stationIdWithDate_date',
          lower: [stationIdWithDate, lowerDate],
          includeLower: includeLower,
          upper: [stationIdWithDate, upperDate],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension HistoricalPriceEntityQueryFilter
    on
        QueryBuilder<
          HistoricalPriceEntity,
          HistoricalPriceEntity,
          QFilterCondition
        > {
  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceDieselAIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'priceDieselA'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceDieselAIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'priceDieselA'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceDieselAEqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'priceDieselA',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceDieselAGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'priceDieselA',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceDieselALessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'priceDieselA',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceDieselABetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'priceDieselA',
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceDieselBIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'priceDieselB'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceDieselBIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'priceDieselB'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceDieselBEqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'priceDieselB',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceDieselBGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'priceDieselB',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceDieselBLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'priceDieselB',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceDieselBBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'priceDieselB',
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceDieselPremiumIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'priceDieselPremium'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceDieselPremiumIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'priceDieselPremium'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceDieselPremiumEqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'priceDieselPremium',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceDieselPremiumGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'priceDieselPremium',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceDieselPremiumLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'priceDieselPremium',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceDieselPremiumBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'priceDieselPremium',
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGasolina95IsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'priceGasolina95'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGasolina95IsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'priceGasolina95'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGasolina95EqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'priceGasolina95',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGasolina95GreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'priceGasolina95',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGasolina95LessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'priceGasolina95',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGasolina95Between(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'priceGasolina95',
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGasolina98IsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'priceGasolina98'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGasolina98IsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'priceGasolina98'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGasolina98EqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'priceGasolina98',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGasolina98GreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'priceGasolina98',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGasolina98LessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'priceGasolina98',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGasolina98Between(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'priceGasolina98',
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGlpIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'priceGlp'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGlpIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'priceGlp'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGlpEqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'priceGlp',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGlpGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'priceGlp',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGlpLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'priceGlp',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGlpBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'priceGlp',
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGncIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'priceGnc'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGncIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'priceGnc'),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGncEqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'priceGnc',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGncGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'priceGnc',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGncLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'priceGnc',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  priceGncBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'priceGnc',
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  stationIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'stationId', value: ''),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  stationIdWithDateEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'stationIdWithDate',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  stationIdWithDateGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'stationIdWithDate',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  stationIdWithDateLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'stationIdWithDate',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  stationIdWithDateBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'stationIdWithDate',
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
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  stationIdWithDateStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'stationIdWithDate',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  stationIdWithDateEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'stationIdWithDate',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  stationIdWithDateContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'stationIdWithDate',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  stationIdWithDateMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'stationIdWithDate',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  stationIdWithDateIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'stationIdWithDate', value: ''),
      );
    });
  }

  QueryBuilder<
    HistoricalPriceEntity,
    HistoricalPriceEntity,
    QAfterFilterCondition
  >
  stationIdWithDateIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'stationIdWithDate', value: ''),
      );
    });
  }
}

extension HistoricalPriceEntityQueryObject
    on
        QueryBuilder<
          HistoricalPriceEntity,
          HistoricalPriceEntity,
          QFilterCondition
        > {}

extension HistoricalPriceEntityQueryLinks
    on
        QueryBuilder<
          HistoricalPriceEntity,
          HistoricalPriceEntity,
          QFilterCondition
        > {}

extension HistoricalPriceEntityQuerySortBy
    on QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QSortBy> {
  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  sortByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  sortByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  sortByPriceDieselA() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceDieselA', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  sortByPriceDieselADesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceDieselA', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  sortByPriceDieselB() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceDieselB', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  sortByPriceDieselBDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceDieselB', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  sortByPriceDieselPremium() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceDieselPremium', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  sortByPriceDieselPremiumDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceDieselPremium', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  sortByPriceGasolina95() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceGasolina95', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  sortByPriceGasolina95Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceGasolina95', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  sortByPriceGasolina98() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceGasolina98', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  sortByPriceGasolina98Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceGasolina98', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  sortByPriceGlp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceGlp', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  sortByPriceGlpDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceGlp', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  sortByPriceGnc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceGnc', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  sortByPriceGncDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceGnc', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  sortByStationId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stationId', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  sortByStationIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stationId', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  sortByStationIdWithDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stationIdWithDate', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  sortByStationIdWithDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stationIdWithDate', Sort.desc);
    });
  }
}

extension HistoricalPriceEntityQuerySortThenBy
    on QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QSortThenBy> {
  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByPriceDieselA() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceDieselA', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByPriceDieselADesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceDieselA', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByPriceDieselB() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceDieselB', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByPriceDieselBDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceDieselB', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByPriceDieselPremium() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceDieselPremium', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByPriceDieselPremiumDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceDieselPremium', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByPriceGasolina95() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceGasolina95', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByPriceGasolina95Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceGasolina95', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByPriceGasolina98() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceGasolina98', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByPriceGasolina98Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceGasolina98', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByPriceGlp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceGlp', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByPriceGlpDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceGlp', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByPriceGnc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceGnc', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByPriceGncDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceGnc', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByStationId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stationId', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByStationIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stationId', Sort.desc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByStationIdWithDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stationIdWithDate', Sort.asc);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QAfterSortBy>
  thenByStationIdWithDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stationIdWithDate', Sort.desc);
    });
  }
}

extension HistoricalPriceEntityQueryWhereDistinct
    on QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QDistinct> {
  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QDistinct>
  distinctByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'date');
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QDistinct>
  distinctByPriceDieselA() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'priceDieselA');
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QDistinct>
  distinctByPriceDieselB() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'priceDieselB');
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QDistinct>
  distinctByPriceDieselPremium() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'priceDieselPremium');
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QDistinct>
  distinctByPriceGasolina95() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'priceGasolina95');
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QDistinct>
  distinctByPriceGasolina98() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'priceGasolina98');
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QDistinct>
  distinctByPriceGlp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'priceGlp');
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QDistinct>
  distinctByPriceGnc() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'priceGnc');
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QDistinct>
  distinctByStationId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'stationId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HistoricalPriceEntity, HistoricalPriceEntity, QDistinct>
  distinctByStationIdWithDate({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'stationIdWithDate',
        caseSensitive: caseSensitive,
      );
    });
  }
}

extension HistoricalPriceEntityQueryProperty
    on
        QueryBuilder<
          HistoricalPriceEntity,
          HistoricalPriceEntity,
          QQueryProperty
        > {
  QueryBuilder<HistoricalPriceEntity, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<HistoricalPriceEntity, DateTime, QQueryOperations>
  dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'date');
    });
  }

  QueryBuilder<HistoricalPriceEntity, double?, QQueryOperations>
  priceDieselAProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'priceDieselA');
    });
  }

  QueryBuilder<HistoricalPriceEntity, double?, QQueryOperations>
  priceDieselBProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'priceDieselB');
    });
  }

  QueryBuilder<HistoricalPriceEntity, double?, QQueryOperations>
  priceDieselPremiumProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'priceDieselPremium');
    });
  }

  QueryBuilder<HistoricalPriceEntity, double?, QQueryOperations>
  priceGasolina95Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'priceGasolina95');
    });
  }

  QueryBuilder<HistoricalPriceEntity, double?, QQueryOperations>
  priceGasolina98Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'priceGasolina98');
    });
  }

  QueryBuilder<HistoricalPriceEntity, double?, QQueryOperations>
  priceGlpProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'priceGlp');
    });
  }

  QueryBuilder<HistoricalPriceEntity, double?, QQueryOperations>
  priceGncProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'priceGnc');
    });
  }

  QueryBuilder<HistoricalPriceEntity, String, QQueryOperations>
  stationIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'stationId');
    });
  }

  QueryBuilder<HistoricalPriceEntity, String, QQueryOperations>
  stationIdWithDateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'stationIdWithDate');
    });
  }
}
