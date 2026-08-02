// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'community_price_entity.dart';

// **************************************************************************
// _IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, invalid_use_of_protected_member, lines_longer_than_80_chars, constant_identifier_names, avoid_js_rounded_ints, no_leading_underscores_for_local_identifiers, require_trailing_commas, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_in_if_null_operators, library_private_types_in_public_api, prefer_const_constructors
// ignore_for_file: type=lint

extension GetCommunityPriceEntityCollection on Isar {
  IsarCollection<int, CommunityPriceEntity> get communityPriceEntitys =>
      this.collection();
}

final CommunityPriceEntitySchema = IsarGeneratedSchema(
  schema: IsarSchema(
    name: 'CommunityPriceEntity',
    idName: 'id',
    embedded: false,
    properties: [
      IsarPropertySchema(name: 'reportId', type: IsarType.string),
      IsarPropertySchema(name: 'stationId', type: IsarType.string),
      IsarPropertySchema(name: 'countryCode', type: IsarType.string),
      IsarPropertySchema(name: 'fuelType', type: IsarType.string),
      IsarPropertySchema(name: 'price', type: IsarType.double),
      IsarPropertySchema(name: 'likes', type: IsarType.long),
      IsarPropertySchema(name: 'isLikedByMe', type: IsarType.bool),
      IsarPropertySchema(name: 'isVerified', type: IsarType.bool),
      IsarPropertySchema(name: 'createdAt', type: IsarType.dateTime),
      IsarPropertySchema(name: 'updatedAt', type: IsarType.dateTime),
      IsarPropertySchema(name: 'isExpired', type: IsarType.bool),
    ],
    indexes: [
      IsarIndexSchema(
        name: 'reportId',
        properties: ["reportId"],
        unique: true,
        hash: false,
      ),
      IsarIndexSchema(
        name: 'stationId',
        properties: ["stationId"],
        unique: false,
        hash: false,
      ),
    ],
  ),
  converter: IsarObjectConverter<int, CommunityPriceEntity>(
    serialize: serializeCommunityPriceEntity,
    deserialize: deserializeCommunityPriceEntity,
    deserializeProperty: deserializeCommunityPriceEntityProp,
  ),
  getEmbeddedSchemas: () => [],
);

@isarProtected
int serializeCommunityPriceEntity(
  IsarWriter writer,
  CommunityPriceEntity object,
) {
  IsarCore.writeString(writer, 1, object.reportId);
  IsarCore.writeString(writer, 2, object.stationId);
  IsarCore.writeString(writer, 3, object.countryCode);
  IsarCore.writeString(writer, 4, object.fuelType);
  IsarCore.writeDouble(writer, 5, object.price);
  IsarCore.writeLong(writer, 6, object.likes);
  IsarCore.writeBool(writer, 7, value: object.isLikedByMe);
  IsarCore.writeBool(writer, 8, value: object.isVerified);
  IsarCore.writeLong(
    writer,
    9,
    object.createdAt.toUtc().microsecondsSinceEpoch,
  );
  IsarCore.writeLong(
    writer,
    10,
    object.updatedAt.toUtc().microsecondsSinceEpoch,
  );
  IsarCore.writeBool(writer, 11, value: object.isExpired);
  return object.id;
}

@isarProtected
CommunityPriceEntity deserializeCommunityPriceEntity(IsarReader reader) {
  final object = CommunityPriceEntity();
  object.id = IsarCore.readId(reader);
  object.reportId = IsarCore.readString(reader, 1) ?? '';
  object.stationId = IsarCore.readString(reader, 2) ?? '';
  object.countryCode = IsarCore.readString(reader, 3) ?? '';
  object.fuelType = IsarCore.readString(reader, 4) ?? '';
  object.price = IsarCore.readDouble(reader, 5);
  object.likes = IsarCore.readLong(reader, 6);
  object.isLikedByMe = IsarCore.readBool(reader, 7);
  object.isVerified = IsarCore.readBool(reader, 8);
  {
    final value = IsarCore.readLong(reader, 9);
    if (value == -9223372036854775808) {
      object.createdAt = DateTime.fromMillisecondsSinceEpoch(
        0,
        isUtc: true,
      ).toLocal();
    } else {
      object.createdAt = DateTime.fromMicrosecondsSinceEpoch(
        value,
        isUtc: true,
      ).toLocal();
    }
  }
  {
    final value = IsarCore.readLong(reader, 10);
    if (value == -9223372036854775808) {
      object.updatedAt = DateTime.fromMillisecondsSinceEpoch(
        0,
        isUtc: true,
      ).toLocal();
    } else {
      object.updatedAt = DateTime.fromMicrosecondsSinceEpoch(
        value,
        isUtc: true,
      ).toLocal();
    }
  }
  return object;
}

@isarProtected
dynamic deserializeCommunityPriceEntityProp(IsarReader reader, int property) {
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
      return IsarCore.readString(reader, 4) ?? '';
    case 5:
      return IsarCore.readDouble(reader, 5);
    case 6:
      return IsarCore.readLong(reader, 6);
    case 7:
      return IsarCore.readBool(reader, 7);
    case 8:
      return IsarCore.readBool(reader, 8);
    case 9:
      {
        final value = IsarCore.readLong(reader, 9);
        if (value == -9223372036854775808) {
          return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true).toLocal();
        } else {
          return DateTime.fromMicrosecondsSinceEpoch(
            value,
            isUtc: true,
          ).toLocal();
        }
      }
    case 10:
      {
        final value = IsarCore.readLong(reader, 10);
        if (value == -9223372036854775808) {
          return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true).toLocal();
        } else {
          return DateTime.fromMicrosecondsSinceEpoch(
            value,
            isUtc: true,
          ).toLocal();
        }
      }
    case 11:
      return IsarCore.readBool(reader, 11);
    default:
      throw ArgumentError('Unknown property: $property');
  }
}

sealed class _CommunityPriceEntityUpdate {
  bool call({
    required int id,
    String? reportId,
    String? stationId,
    String? countryCode,
    String? fuelType,
    double? price,
    int? likes,
    bool? isLikedByMe,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isExpired,
  });
}

class _CommunityPriceEntityUpdateImpl implements _CommunityPriceEntityUpdate {
  const _CommunityPriceEntityUpdateImpl(this.collection);

  final IsarCollection<int, CommunityPriceEntity> collection;

  @override
  bool call({
    required int id,
    Object? reportId = ignore,
    Object? stationId = ignore,
    Object? countryCode = ignore,
    Object? fuelType = ignore,
    Object? price = ignore,
    Object? likes = ignore,
    Object? isLikedByMe = ignore,
    Object? isVerified = ignore,
    Object? createdAt = ignore,
    Object? updatedAt = ignore,
    Object? isExpired = ignore,
  }) {
    return collection.updateProperties(
          [id],
          {
            if (reportId != ignore) 1: reportId as String?,
            if (stationId != ignore) 2: stationId as String?,
            if (countryCode != ignore) 3: countryCode as String?,
            if (fuelType != ignore) 4: fuelType as String?,
            if (price != ignore) 5: price as double?,
            if (likes != ignore) 6: likes as int?,
            if (isLikedByMe != ignore) 7: isLikedByMe as bool?,
            if (isVerified != ignore) 8: isVerified as bool?,
            if (createdAt != ignore) 9: createdAt as DateTime?,
            if (updatedAt != ignore) 10: updatedAt as DateTime?,
            if (isExpired != ignore) 11: isExpired as bool?,
          },
        ) >
        0;
  }
}

sealed class _CommunityPriceEntityUpdateAll {
  int call({
    required List<int> id,
    String? reportId,
    String? stationId,
    String? countryCode,
    String? fuelType,
    double? price,
    int? likes,
    bool? isLikedByMe,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isExpired,
  });
}

class _CommunityPriceEntityUpdateAllImpl
    implements _CommunityPriceEntityUpdateAll {
  const _CommunityPriceEntityUpdateAllImpl(this.collection);

  final IsarCollection<int, CommunityPriceEntity> collection;

  @override
  int call({
    required List<int> id,
    Object? reportId = ignore,
    Object? stationId = ignore,
    Object? countryCode = ignore,
    Object? fuelType = ignore,
    Object? price = ignore,
    Object? likes = ignore,
    Object? isLikedByMe = ignore,
    Object? isVerified = ignore,
    Object? createdAt = ignore,
    Object? updatedAt = ignore,
    Object? isExpired = ignore,
  }) {
    return collection.updateProperties(id, {
      if (reportId != ignore) 1: reportId as String?,
      if (stationId != ignore) 2: stationId as String?,
      if (countryCode != ignore) 3: countryCode as String?,
      if (fuelType != ignore) 4: fuelType as String?,
      if (price != ignore) 5: price as double?,
      if (likes != ignore) 6: likes as int?,
      if (isLikedByMe != ignore) 7: isLikedByMe as bool?,
      if (isVerified != ignore) 8: isVerified as bool?,
      if (createdAt != ignore) 9: createdAt as DateTime?,
      if (updatedAt != ignore) 10: updatedAt as DateTime?,
      if (isExpired != ignore) 11: isExpired as bool?,
    });
  }
}

extension CommunityPriceEntityUpdate
    on IsarCollection<int, CommunityPriceEntity> {
  _CommunityPriceEntityUpdate get update =>
      _CommunityPriceEntityUpdateImpl(this);

  _CommunityPriceEntityUpdateAll get updateAll =>
      _CommunityPriceEntityUpdateAllImpl(this);
}

sealed class _CommunityPriceEntityQueryUpdate {
  int call({
    String? reportId,
    String? stationId,
    String? countryCode,
    String? fuelType,
    double? price,
    int? likes,
    bool? isLikedByMe,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isExpired,
  });
}

class _CommunityPriceEntityQueryUpdateImpl
    implements _CommunityPriceEntityQueryUpdate {
  const _CommunityPriceEntityQueryUpdateImpl(this.query, {this.limit});

  final IsarQuery<CommunityPriceEntity> query;
  final int? limit;

  @override
  int call({
    Object? reportId = ignore,
    Object? stationId = ignore,
    Object? countryCode = ignore,
    Object? fuelType = ignore,
    Object? price = ignore,
    Object? likes = ignore,
    Object? isLikedByMe = ignore,
    Object? isVerified = ignore,
    Object? createdAt = ignore,
    Object? updatedAt = ignore,
    Object? isExpired = ignore,
  }) {
    return query.updateProperties(limit: limit, {
      if (reportId != ignore) 1: reportId as String?,
      if (stationId != ignore) 2: stationId as String?,
      if (countryCode != ignore) 3: countryCode as String?,
      if (fuelType != ignore) 4: fuelType as String?,
      if (price != ignore) 5: price as double?,
      if (likes != ignore) 6: likes as int?,
      if (isLikedByMe != ignore) 7: isLikedByMe as bool?,
      if (isVerified != ignore) 8: isVerified as bool?,
      if (createdAt != ignore) 9: createdAt as DateTime?,
      if (updatedAt != ignore) 10: updatedAt as DateTime?,
      if (isExpired != ignore) 11: isExpired as bool?,
    });
  }
}

extension CommunityPriceEntityQueryUpdate on IsarQuery<CommunityPriceEntity> {
  _CommunityPriceEntityQueryUpdate get updateFirst =>
      _CommunityPriceEntityQueryUpdateImpl(this, limit: 1);

  _CommunityPriceEntityQueryUpdate get updateAll =>
      _CommunityPriceEntityQueryUpdateImpl(this);
}

class _CommunityPriceEntityQueryBuilderUpdateImpl
    implements _CommunityPriceEntityQueryUpdate {
  const _CommunityPriceEntityQueryBuilderUpdateImpl(this.query, {this.limit});

  final QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QOperations>
  query;
  final int? limit;

  @override
  int call({
    Object? reportId = ignore,
    Object? stationId = ignore,
    Object? countryCode = ignore,
    Object? fuelType = ignore,
    Object? price = ignore,
    Object? likes = ignore,
    Object? isLikedByMe = ignore,
    Object? isVerified = ignore,
    Object? createdAt = ignore,
    Object? updatedAt = ignore,
    Object? isExpired = ignore,
  }) {
    final q = query.build();
    try {
      return q.updateProperties(limit: limit, {
        if (reportId != ignore) 1: reportId as String?,
        if (stationId != ignore) 2: stationId as String?,
        if (countryCode != ignore) 3: countryCode as String?,
        if (fuelType != ignore) 4: fuelType as String?,
        if (price != ignore) 5: price as double?,
        if (likes != ignore) 6: likes as int?,
        if (isLikedByMe != ignore) 7: isLikedByMe as bool?,
        if (isVerified != ignore) 8: isVerified as bool?,
        if (createdAt != ignore) 9: createdAt as DateTime?,
        if (updatedAt != ignore) 10: updatedAt as DateTime?,
        if (isExpired != ignore) 11: isExpired as bool?,
      });
    } finally {
      q.close();
    }
  }
}

extension CommunityPriceEntityQueryBuilderUpdate
    on QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QOperations> {
  _CommunityPriceEntityQueryUpdate get updateFirst =>
      _CommunityPriceEntityQueryBuilderUpdateImpl(this, limit: 1);

  _CommunityPriceEntityQueryUpdate get updateAll =>
      _CommunityPriceEntityQueryBuilderUpdateImpl(this);
}

extension CommunityPriceEntityQueryFilter
    on
        QueryBuilder<
          CommunityPriceEntity,
          CommunityPriceEntity,
          QFilterCondition
        > {
  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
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
    CommunityPriceEntity,
    CommunityPriceEntity,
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
    CommunityPriceEntity,
    CommunityPriceEntity,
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
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  idLessThan(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(LessCondition(property: 0, value: value));
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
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
    CommunityPriceEntity,
    CommunityPriceEntity,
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
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  reportIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 1, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  reportIdGreaterThan(String value, {bool caseSensitive = true}) {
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
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  reportIdGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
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
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  reportIdLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 1, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  reportIdLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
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
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  reportIdBetween(String lower, String upper, {bool caseSensitive = true}) {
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
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  reportIdStartsWith(String value, {bool caseSensitive = true}) {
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
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  reportIdEndsWith(String value, {bool caseSensitive = true}) {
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
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  reportIdContains(String value, {bool caseSensitive = true}) {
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
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  reportIdMatches(String pattern, {bool caseSensitive = true}) {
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
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  reportIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 1, value: ''),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  reportIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 1, value: ''),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  stationIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 2, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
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

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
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

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  stationIdLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 2, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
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

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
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

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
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

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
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

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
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

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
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

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  stationIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 2, value: ''),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  stationIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 2, value: ''),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  countryCodeEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 3, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  countryCodeGreaterThan(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  countryCodeGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  countryCodeLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 3, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  countryCodeLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  countryCodeBetween(String lower, String upper, {bool caseSensitive = true}) {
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

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  countryCodeStartsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  countryCodeEndsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  countryCodeContains(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  countryCodeMatches(String pattern, {bool caseSensitive = true}) {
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

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  countryCodeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 3, value: ''),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  countryCodeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 3, value: ''),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  fuelTypeEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 4, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  fuelTypeGreaterThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 4,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  fuelTypeGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 4,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  fuelTypeLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 4, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  fuelTypeLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 4,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  fuelTypeBetween(String lower, String upper, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 4,
          lower: lower,
          upper: upper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  fuelTypeStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        StartsWithCondition(
          property: 4,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  fuelTypeEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EndsWithCondition(
          property: 4,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  fuelTypeContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        ContainsCondition(
          property: 4,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  fuelTypeMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        MatchesCondition(
          property: 4,
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  fuelTypeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 4, value: ''),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  fuelTypeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 4, value: ''),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  priceEqualTo(double value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 5, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  priceGreaterThan(double value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 5, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  priceGreaterThanOrEqualTo(double value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 5, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  priceLessThan(double value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 5, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  priceLessThanOrEqualTo(double value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 5, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  priceBetween(double lower, double upper, {double epsilon = Filter.epsilon}) {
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
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  likesEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 6, value: value),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  likesGreaterThan(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 6, value: value),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  likesGreaterThanOrEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 6, value: value),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  likesLessThan(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(LessCondition(property: 6, value: value));
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  likesLessThanOrEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 6, value: value),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  likesBetween(int lower, int upper) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(property: 6, lower: lower, upper: upper),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  isLikedByMeEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 7, value: value),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  isVerifiedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 8, value: value),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  createdAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 9, value: value),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  createdAtGreaterThan(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 9, value: value),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  createdAtGreaterThanOrEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 9, value: value),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  createdAtLessThan(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(LessCondition(property: 9, value: value));
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  createdAtLessThanOrEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 9, value: value),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  createdAtBetween(DateTime lower, DateTime upper) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(property: 9, lower: lower, upper: upper),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  updatedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 10, value: value),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  updatedAtGreaterThan(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 10, value: value),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  updatedAtGreaterThanOrEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 10, value: value),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  updatedAtLessThan(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 10, value: value),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  updatedAtLessThanOrEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 10, value: value),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  updatedAtBetween(DateTime lower, DateTime upper) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(property: 10, lower: lower, upper: upper),
      );
    });
  }

  QueryBuilder<
    CommunityPriceEntity,
    CommunityPriceEntity,
    QAfterFilterCondition
  >
  isExpiredEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 11, value: value),
      );
    });
  }
}

extension CommunityPriceEntityQueryObject
    on
        QueryBuilder<
          CommunityPriceEntity,
          CommunityPriceEntity,
          QFilterCondition
        > {}

extension CommunityPriceEntityQuerySortBy
    on QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QSortBy> {
  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByReportId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByReportIdDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByStationId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByStationIdDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByCountryCode({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByCountryCodeDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByFuelType({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByFuelTypeDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByPrice() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(5);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByPriceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(5, sort: Sort.desc);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByLikes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(6);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByLikesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(6, sort: Sort.desc);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByIsLikedByMe() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(7);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByIsLikedByMeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(7, sort: Sort.desc);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByIsVerified() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(8);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByIsVerifiedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(8, sort: Sort.desc);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(9);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(9, sort: Sort.desc);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(10);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(10, sort: Sort.desc);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByIsExpired() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(11);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  sortByIsExpiredDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(11, sort: Sort.desc);
    });
  }
}

extension CommunityPriceEntityQuerySortThenBy
    on QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QSortThenBy> {
  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByReportId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByReportIdDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByStationId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByStationIdDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByCountryCode({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByCountryCodeDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByFuelType({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByFuelTypeDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByPrice() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(5);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByPriceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(5, sort: Sort.desc);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByLikes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(6);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByLikesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(6, sort: Sort.desc);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByIsLikedByMe() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(7);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByIsLikedByMeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(7, sort: Sort.desc);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByIsVerified() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(8);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByIsVerifiedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(8, sort: Sort.desc);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(9);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(9, sort: Sort.desc);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(10);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(10, sort: Sort.desc);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByIsExpired() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(11);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterSortBy>
  thenByIsExpiredDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(11, sort: Sort.desc);
    });
  }
}

extension CommunityPriceEntityQueryWhereDistinct
    on QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QDistinct> {
  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterDistinct>
  distinctByReportId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterDistinct>
  distinctByStationId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(2, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterDistinct>
  distinctByCountryCode({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(3, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterDistinct>
  distinctByFuelType({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(4, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterDistinct>
  distinctByPrice() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(5);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterDistinct>
  distinctByLikes() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(6);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterDistinct>
  distinctByIsLikedByMe() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(7);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterDistinct>
  distinctByIsVerified() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(8);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterDistinct>
  distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(9);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterDistinct>
  distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(10);
    });
  }

  QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QAfterDistinct>
  distinctByIsExpired() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(11);
    });
  }
}

extension CommunityPriceEntityQueryProperty1
    on QueryBuilder<CommunityPriceEntity, CommunityPriceEntity, QProperty> {
  QueryBuilder<CommunityPriceEntity, int, QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<CommunityPriceEntity, String, QAfterProperty>
  reportIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<CommunityPriceEntity, String, QAfterProperty>
  stationIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<CommunityPriceEntity, String, QAfterProperty>
  countryCodeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<CommunityPriceEntity, String, QAfterProperty>
  fuelTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }

  QueryBuilder<CommunityPriceEntity, double, QAfterProperty> priceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(5);
    });
  }

  QueryBuilder<CommunityPriceEntity, int, QAfterProperty> likesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(6);
    });
  }

  QueryBuilder<CommunityPriceEntity, bool, QAfterProperty>
  isLikedByMeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(7);
    });
  }

  QueryBuilder<CommunityPriceEntity, bool, QAfterProperty>
  isVerifiedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(8);
    });
  }

  QueryBuilder<CommunityPriceEntity, DateTime, QAfterProperty>
  createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(9);
    });
  }

  QueryBuilder<CommunityPriceEntity, DateTime, QAfterProperty>
  updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(10);
    });
  }

  QueryBuilder<CommunityPriceEntity, bool, QAfterProperty> isExpiredProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(11);
    });
  }
}

extension CommunityPriceEntityQueryProperty2<R>
    on QueryBuilder<CommunityPriceEntity, R, QAfterProperty> {
  QueryBuilder<CommunityPriceEntity, (R, int), QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R, String), QAfterProperty>
  reportIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R, String), QAfterProperty>
  stationIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R, String), QAfterProperty>
  countryCodeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R, String), QAfterProperty>
  fuelTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R, double), QAfterProperty>
  priceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(5);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R, int), QAfterProperty> likesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(6);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R, bool), QAfterProperty>
  isLikedByMeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(7);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R, bool), QAfterProperty>
  isVerifiedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(8);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R, DateTime), QAfterProperty>
  createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(9);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R, DateTime), QAfterProperty>
  updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(10);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R, bool), QAfterProperty>
  isExpiredProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(11);
    });
  }
}

extension CommunityPriceEntityQueryProperty3<R1, R2>
    on QueryBuilder<CommunityPriceEntity, (R1, R2), QAfterProperty> {
  QueryBuilder<CommunityPriceEntity, (R1, R2, int), QOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R1, R2, String), QOperations>
  reportIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R1, R2, String), QOperations>
  stationIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R1, R2, String), QOperations>
  countryCodeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R1, R2, String), QOperations>
  fuelTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R1, R2, double), QOperations>
  priceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(5);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R1, R2, int), QOperations>
  likesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(6);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R1, R2, bool), QOperations>
  isLikedByMeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(7);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R1, R2, bool), QOperations>
  isVerifiedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(8);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R1, R2, DateTime), QOperations>
  createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(9);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R1, R2, DateTime), QOperations>
  updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(10);
    });
  }

  QueryBuilder<CommunityPriceEntity, (R1, R2, bool), QOperations>
  isExpiredProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(11);
    });
  }
}
