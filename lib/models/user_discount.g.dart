// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_discount.dart';

// **************************************************************************
// _IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, invalid_use_of_protected_member, lines_longer_than_80_chars, constant_identifier_names, avoid_js_rounded_ints, no_leading_underscores_for_local_identifiers, require_trailing_commas, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_in_if_null_operators, library_private_types_in_public_api, prefer_const_constructors
// ignore_for_file: type=lint

extension GetUserDiscountCollection on Isar {
  IsarCollection<int, UserDiscount> get userDiscounts => this.collection();
}

final UserDiscountSchema = IsarGeneratedSchema(
  schema: IsarSchema(
    name: 'UserDiscount',
    idName: 'id',
    embedded: false,
    properties: [
      IsarPropertySchema(name: 'title', type: IsarType.string),
      IsarPropertySchema(name: 'isPercentage', type: IsarType.bool),
      IsarPropertySchema(name: 'amount', type: IsarType.double),
      IsarPropertySchema(
        name: 'rules',
        type: IsarType.objectList,
        target: 'DiscountRule',
      ),
      IsarPropertySchema(name: 'stationIds', type: IsarType.stringList),
      IsarPropertySchema(name: 'brandId', type: IsarType.string),
      IsarPropertySchema(name: 'isEnabled', type: IsarType.bool),
      IsarPropertySchema(name: 'colorIndex', type: IsarType.long),
    ],
    indexes: [],
  ),
  converter: IsarObjectConverter<int, UserDiscount>(
    serialize: serializeUserDiscount,
    deserialize: deserializeUserDiscount,
    deserializeProperty: deserializeUserDiscountProp,
  ),
  getEmbeddedSchemas: () => [DiscountRuleSchema],
);

@isarProtected
int serializeUserDiscount(IsarWriter writer, UserDiscount object) {
  IsarCore.writeString(writer, 1, object.title);
  IsarCore.writeBool(writer, 2, value: object.isPercentage);
  IsarCore.writeDouble(writer, 3, object.amount);
  {
    final list = object.rules;
    final listWriter = IsarCore.beginList(writer, 4, list.length);
    for (var i = 0; i < list.length; i++) {
      {
        final value = list[i];
        final objectWriter = IsarCore.beginObject(listWriter, i);
        serializeDiscountRule(objectWriter, value);
        IsarCore.endObject(listWriter, objectWriter);
      }
    }
    IsarCore.endList(writer, listWriter);
  }
  {
    final list = object.stationIds;
    final listWriter = IsarCore.beginList(writer, 5, list.length);
    for (var i = 0; i < list.length; i++) {
      IsarCore.writeString(listWriter, i, list[i]);
    }
    IsarCore.endList(writer, listWriter);
  }
  {
    final value = object.brandId;
    if (value == null) {
      IsarCore.writeNull(writer, 6);
    } else {
      IsarCore.writeString(writer, 6, value);
    }
  }
  IsarCore.writeBool(writer, 7, value: object.isEnabled);
  IsarCore.writeLong(writer, 8, object.colorIndex ?? -9223372036854775808);
  return object.id;
}

@isarProtected
UserDiscount deserializeUserDiscount(IsarReader reader) {
  final int _id;
  _id = IsarCore.readId(reader);
  final String _title;
  _title = IsarCore.readString(reader, 1) ?? '';
  final bool _isPercentage;
  _isPercentage = IsarCore.readBool(reader, 2);
  final double _amount;
  {
    final value = IsarCore.readDouble(reader, 3);
    if (value.isNaN) {
      _amount = 0.0;
    } else {
      _amount = value;
    }
  }
  final List<DiscountRule> _rules;
  {
    final length = IsarCore.readList(reader, 4, IsarCore.readerPtrPtr);
    {
      final reader = IsarCore.readerPtr;
      if (reader.isNull) {
        _rules = const [];
      } else {
        final list = List<DiscountRule>.filled(
          length,
          DiscountRule(),
          growable: true,
        );
        for (var i = 0; i < length; i++) {
          {
            final objectReader = IsarCore.readObject(reader, i);
            if (objectReader.isNull) {
              list[i] = DiscountRule();
            } else {
              final embedded = deserializeDiscountRule(objectReader);
              IsarCore.freeReader(objectReader);
              list[i] = embedded;
            }
          }
        }
        IsarCore.freeReader(reader);
        _rules = list;
      }
    }
  }
  final List<String> _stationIds;
  {
    final length = IsarCore.readList(reader, 5, IsarCore.readerPtrPtr);
    {
      final reader = IsarCore.readerPtr;
      if (reader.isNull) {
        _stationIds = const [];
      } else {
        final list = List<String>.filled(length, '', growable: true);
        for (var i = 0; i < length; i++) {
          list[i] = IsarCore.readString(reader, i) ?? '';
        }
        IsarCore.freeReader(reader);
        _stationIds = list;
      }
    }
  }
  final String? _brandId;
  _brandId = IsarCore.readString(reader, 6);
  final bool _isEnabled;
  {
    if (IsarCore.readNull(reader, 7)) {
      _isEnabled = true;
    } else {
      _isEnabled = IsarCore.readBool(reader, 7);
    }
  }
  final int? _colorIndex;
  {
    final value = IsarCore.readLong(reader, 8);
    if (value == -9223372036854775808) {
      _colorIndex = null;
    } else {
      _colorIndex = value;
    }
  }
  final object = UserDiscount(
    id: _id,
    title: _title,
    isPercentage: _isPercentage,
    amount: _amount,
    rules: _rules,
    stationIds: _stationIds,
    brandId: _brandId,
    isEnabled: _isEnabled,
    colorIndex: _colorIndex,
  );
  return object;
}

@isarProtected
dynamic deserializeUserDiscountProp(IsarReader reader, int property) {
  switch (property) {
    case 0:
      return IsarCore.readId(reader);
    case 1:
      return IsarCore.readString(reader, 1) ?? '';
    case 2:
      return IsarCore.readBool(reader, 2);
    case 3:
      {
        final value = IsarCore.readDouble(reader, 3);
        if (value.isNaN) {
          return 0.0;
        } else {
          return value;
        }
      }
    case 4:
      {
        final length = IsarCore.readList(reader, 4, IsarCore.readerPtrPtr);
        {
          final reader = IsarCore.readerPtr;
          if (reader.isNull) {
            return const [];
          } else {
            final list = List<DiscountRule>.filled(
              length,
              DiscountRule(),
              growable: true,
            );
            for (var i = 0; i < length; i++) {
              {
                final objectReader = IsarCore.readObject(reader, i);
                if (objectReader.isNull) {
                  list[i] = DiscountRule();
                } else {
                  final embedded = deserializeDiscountRule(objectReader);
                  IsarCore.freeReader(objectReader);
                  list[i] = embedded;
                }
              }
            }
            IsarCore.freeReader(reader);
            return list;
          }
        }
      }
    case 5:
      {
        final length = IsarCore.readList(reader, 5, IsarCore.readerPtrPtr);
        {
          final reader = IsarCore.readerPtr;
          if (reader.isNull) {
            return const [];
          } else {
            final list = List<String>.filled(length, '', growable: true);
            for (var i = 0; i < length; i++) {
              list[i] = IsarCore.readString(reader, i) ?? '';
            }
            IsarCore.freeReader(reader);
            return list;
          }
        }
      }
    case 6:
      return IsarCore.readString(reader, 6);
    case 7:
      {
        if (IsarCore.readNull(reader, 7)) {
          return true;
        } else {
          return IsarCore.readBool(reader, 7);
        }
      }
    case 8:
      {
        final value = IsarCore.readLong(reader, 8);
        if (value == -9223372036854775808) {
          return null;
        } else {
          return value;
        }
      }
    default:
      throw ArgumentError('Unknown property: $property');
  }
}

sealed class _UserDiscountUpdate {
  bool call({
    required int id,
    String? title,
    bool? isPercentage,
    double? amount,
    String? brandId,
    bool? isEnabled,
    int? colorIndex,
  });
}

class _UserDiscountUpdateImpl implements _UserDiscountUpdate {
  const _UserDiscountUpdateImpl(this.collection);

  final IsarCollection<int, UserDiscount> collection;

  @override
  bool call({
    required int id,
    Object? title = ignore,
    Object? isPercentage = ignore,
    Object? amount = ignore,
    Object? brandId = ignore,
    Object? isEnabled = ignore,
    Object? colorIndex = ignore,
  }) {
    return collection.updateProperties(
          [id],
          {
            if (title != ignore) 1: title as String?,
            if (isPercentage != ignore) 2: isPercentage as bool?,
            if (amount != ignore) 3: amount as double?,
            if (brandId != ignore) 6: brandId as String?,
            if (isEnabled != ignore) 7: isEnabled as bool?,
            if (colorIndex != ignore) 8: colorIndex as int?,
          },
        ) >
        0;
  }
}

sealed class _UserDiscountUpdateAll {
  int call({
    required List<int> id,
    String? title,
    bool? isPercentage,
    double? amount,
    String? brandId,
    bool? isEnabled,
    int? colorIndex,
  });
}

class _UserDiscountUpdateAllImpl implements _UserDiscountUpdateAll {
  const _UserDiscountUpdateAllImpl(this.collection);

  final IsarCollection<int, UserDiscount> collection;

  @override
  int call({
    required List<int> id,
    Object? title = ignore,
    Object? isPercentage = ignore,
    Object? amount = ignore,
    Object? brandId = ignore,
    Object? isEnabled = ignore,
    Object? colorIndex = ignore,
  }) {
    return collection.updateProperties(id, {
      if (title != ignore) 1: title as String?,
      if (isPercentage != ignore) 2: isPercentage as bool?,
      if (amount != ignore) 3: amount as double?,
      if (brandId != ignore) 6: brandId as String?,
      if (isEnabled != ignore) 7: isEnabled as bool?,
      if (colorIndex != ignore) 8: colorIndex as int?,
    });
  }
}

extension UserDiscountUpdate on IsarCollection<int, UserDiscount> {
  _UserDiscountUpdate get update => _UserDiscountUpdateImpl(this);

  _UserDiscountUpdateAll get updateAll => _UserDiscountUpdateAllImpl(this);
}

sealed class _UserDiscountQueryUpdate {
  int call({
    String? title,
    bool? isPercentage,
    double? amount,
    String? brandId,
    bool? isEnabled,
    int? colorIndex,
  });
}

class _UserDiscountQueryUpdateImpl implements _UserDiscountQueryUpdate {
  const _UserDiscountQueryUpdateImpl(this.query, {this.limit});

  final IsarQuery<UserDiscount> query;
  final int? limit;

  @override
  int call({
    Object? title = ignore,
    Object? isPercentage = ignore,
    Object? amount = ignore,
    Object? brandId = ignore,
    Object? isEnabled = ignore,
    Object? colorIndex = ignore,
  }) {
    return query.updateProperties(limit: limit, {
      if (title != ignore) 1: title as String?,
      if (isPercentage != ignore) 2: isPercentage as bool?,
      if (amount != ignore) 3: amount as double?,
      if (brandId != ignore) 6: brandId as String?,
      if (isEnabled != ignore) 7: isEnabled as bool?,
      if (colorIndex != ignore) 8: colorIndex as int?,
    });
  }
}

extension UserDiscountQueryUpdate on IsarQuery<UserDiscount> {
  _UserDiscountQueryUpdate get updateFirst =>
      _UserDiscountQueryUpdateImpl(this, limit: 1);

  _UserDiscountQueryUpdate get updateAll => _UserDiscountQueryUpdateImpl(this);
}

class _UserDiscountQueryBuilderUpdateImpl implements _UserDiscountQueryUpdate {
  const _UserDiscountQueryBuilderUpdateImpl(this.query, {this.limit});

  final QueryBuilder<UserDiscount, UserDiscount, QOperations> query;
  final int? limit;

  @override
  int call({
    Object? title = ignore,
    Object? isPercentage = ignore,
    Object? amount = ignore,
    Object? brandId = ignore,
    Object? isEnabled = ignore,
    Object? colorIndex = ignore,
  }) {
    final q = query.build();
    try {
      return q.updateProperties(limit: limit, {
        if (title != ignore) 1: title as String?,
        if (isPercentage != ignore) 2: isPercentage as bool?,
        if (amount != ignore) 3: amount as double?,
        if (brandId != ignore) 6: brandId as String?,
        if (isEnabled != ignore) 7: isEnabled as bool?,
        if (colorIndex != ignore) 8: colorIndex as int?,
      });
    } finally {
      q.close();
    }
  }
}

extension UserDiscountQueryBuilderUpdate
    on QueryBuilder<UserDiscount, UserDiscount, QOperations> {
  _UserDiscountQueryUpdate get updateFirst =>
      _UserDiscountQueryBuilderUpdateImpl(this, limit: 1);

  _UserDiscountQueryUpdate get updateAll =>
      _UserDiscountQueryBuilderUpdateImpl(this);
}

extension UserDiscountQueryFilter
    on QueryBuilder<UserDiscount, UserDiscount, QFilterCondition> {
  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> idEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> idGreaterThan(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  idGreaterThanOrEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> idLessThan(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(LessCondition(property: 0, value: value));
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  idLessThanOrEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> idBetween(
    int lower,
    int upper,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(property: 0, lower: lower, upper: upper),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> titleEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 1, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  titleGreaterThan(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  titleGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> titleLessThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 1, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  titleLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> titleBetween(
    String lower,
    String upper, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  titleStartsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> titleEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> titleContains(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> titleMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  titleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 1, value: ''),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  titleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 1, value: ''),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  isPercentageEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 2, value: value),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> amountEqualTo(
    double value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 3, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  amountGreaterThan(double value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 3, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  amountGreaterThanOrEqualTo(double value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 3, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  amountLessThan(double value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 3, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  amountLessThanOrEqualTo(double value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 3, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition> amountBetween(
    double lower,
    double upper, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 3,
          lower: lower,
          upper: upper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  rulesIsEmpty() {
    return not().rulesIsNotEmpty();
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  rulesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterOrEqualCondition(property: 4, value: null),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsElementEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 5, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsElementGreaterThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 5,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsElementGreaterThanOrEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 5,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsElementLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 5, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsElementLessThanOrEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 5,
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
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 5,
          lower: lower,
          upper: upper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsElementStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        StartsWithCondition(
          property: 5,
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
        EndsWithCondition(
          property: 5,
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
        ContainsCondition(
          property: 5,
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
        MatchesCondition(
          property: 5,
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
        const EqualCondition(property: 5, value: ''),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 5, value: ''),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsIsEmpty() {
    return not().stationIdsIsNotEmpty();
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  stationIdsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterOrEqualCondition(property: 5, value: null),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const IsNullCondition(property: 6));
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdIsNotNull() {
    return QueryBuilder.apply(not(), (query) {
      return query.addFilterCondition(const IsNullCondition(property: 6));
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 6, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdGreaterThan(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 6,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdGreaterThanOrEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 6,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdLessThan(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 6, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdLessThanOrEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 6,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdBetween(String? lower, String? upper, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 6,
          lower: lower,
          upper: upper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        StartsWithCondition(
          property: 6,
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
        EndsWithCondition(
          property: 6,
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
        ContainsCondition(
          property: 6,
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
        MatchesCondition(
          property: 6,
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
        const EqualCondition(property: 6, value: ''),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  brandIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 6, value: ''),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  isEnabledEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 7, value: value),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  colorIndexIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const IsNullCondition(property: 8));
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  colorIndexIsNotNull() {
    return QueryBuilder.apply(not(), (query) {
      return query.addFilterCondition(const IsNullCondition(property: 8));
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  colorIndexEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 8, value: value),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  colorIndexGreaterThan(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 8, value: value),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  colorIndexGreaterThanOrEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 8, value: value),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  colorIndexLessThan(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(LessCondition(property: 8, value: value));
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  colorIndexLessThanOrEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 8, value: value),
      );
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterFilterCondition>
  colorIndexBetween(int? lower, int? upper) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(property: 8, lower: lower, upper: upper),
      );
    });
  }
}

extension UserDiscountQueryObject
    on QueryBuilder<UserDiscount, UserDiscount, QFilterCondition> {}

extension UserDiscountQuerySortBy
    on QueryBuilder<UserDiscount, UserDiscount, QSortBy> {
  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByTitle({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByTitleDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByIsPercentage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy>
  sortByIsPercentageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, sort: Sort.desc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, sort: Sort.desc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByBrandId({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(6, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByBrandIdDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(6, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByIsEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(7);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByIsEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(7, sort: Sort.desc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> sortByColorIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(8);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy>
  sortByColorIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(8, sort: Sort.desc);
    });
  }
}

extension UserDiscountQuerySortThenBy
    on QueryBuilder<UserDiscount, UserDiscount, QSortThenBy> {
  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByTitle({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByTitleDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByIsPercentage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy>
  thenByIsPercentageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, sort: Sort.desc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, sort: Sort.desc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByBrandId({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(6, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByBrandIdDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(6, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByIsEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(7);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByIsEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(7, sort: Sort.desc);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy> thenByColorIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(8);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterSortBy>
  thenByColorIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(8, sort: Sort.desc);
    });
  }
}

extension UserDiscountQueryWhereDistinct
    on QueryBuilder<UserDiscount, UserDiscount, QDistinct> {
  QueryBuilder<UserDiscount, UserDiscount, QAfterDistinct> distinctByTitle({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterDistinct>
  distinctByIsPercentage() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(2);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterDistinct> distinctByAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(3);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterDistinct>
  distinctByStationIds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(5);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterDistinct> distinctByBrandId({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(6, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterDistinct>
  distinctByIsEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(7);
    });
  }

  QueryBuilder<UserDiscount, UserDiscount, QAfterDistinct>
  distinctByColorIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(8);
    });
  }
}

extension UserDiscountQueryProperty1
    on QueryBuilder<UserDiscount, UserDiscount, QProperty> {
  QueryBuilder<UserDiscount, int, QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<UserDiscount, String, QAfterProperty> titleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<UserDiscount, bool, QAfterProperty> isPercentageProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<UserDiscount, double, QAfterProperty> amountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<UserDiscount, List<DiscountRule>, QAfterProperty>
  rulesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }

  QueryBuilder<UserDiscount, List<String>, QAfterProperty>
  stationIdsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(5);
    });
  }

  QueryBuilder<UserDiscount, String?, QAfterProperty> brandIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(6);
    });
  }

  QueryBuilder<UserDiscount, bool, QAfterProperty> isEnabledProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(7);
    });
  }

  QueryBuilder<UserDiscount, int?, QAfterProperty> colorIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(8);
    });
  }
}

extension UserDiscountQueryProperty2<R>
    on QueryBuilder<UserDiscount, R, QAfterProperty> {
  QueryBuilder<UserDiscount, (R, int), QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<UserDiscount, (R, String), QAfterProperty> titleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<UserDiscount, (R, bool), QAfterProperty> isPercentageProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<UserDiscount, (R, double), QAfterProperty> amountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<UserDiscount, (R, List<DiscountRule>), QAfterProperty>
  rulesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }

  QueryBuilder<UserDiscount, (R, List<String>), QAfterProperty>
  stationIdsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(5);
    });
  }

  QueryBuilder<UserDiscount, (R, String?), QAfterProperty> brandIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(6);
    });
  }

  QueryBuilder<UserDiscount, (R, bool), QAfterProperty> isEnabledProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(7);
    });
  }

  QueryBuilder<UserDiscount, (R, int?), QAfterProperty> colorIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(8);
    });
  }
}

extension UserDiscountQueryProperty3<R1, R2>
    on QueryBuilder<UserDiscount, (R1, R2), QAfterProperty> {
  QueryBuilder<UserDiscount, (R1, R2, int), QOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<UserDiscount, (R1, R2, String), QOperations> titleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<UserDiscount, (R1, R2, bool), QOperations>
  isPercentageProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<UserDiscount, (R1, R2, double), QOperations> amountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<UserDiscount, (R1, R2, List<DiscountRule>), QOperations>
  rulesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }

  QueryBuilder<UserDiscount, (R1, R2, List<String>), QOperations>
  stationIdsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(5);
    });
  }

  QueryBuilder<UserDiscount, (R1, R2, String?), QOperations> brandIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(6);
    });
  }

  QueryBuilder<UserDiscount, (R1, R2, bool), QOperations> isEnabledProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(7);
    });
  }

  QueryBuilder<UserDiscount, (R1, R2, int?), QOperations> colorIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(8);
    });
  }
}

// **************************************************************************
// _IsarEmbeddedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, invalid_use_of_protected_member, lines_longer_than_80_chars, constant_identifier_names, avoid_js_rounded_ints, no_leading_underscores_for_local_identifiers, require_trailing_commas, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_in_if_null_operators, library_private_types_in_public_api, prefer_const_constructors
// ignore_for_file: type=lint

final DiscountRuleSchema = IsarGeneratedSchema(
  schema: IsarSchema(
    name: 'DiscountRule',

    embedded: true,
    properties: [
      IsarPropertySchema(name: 'target', type: IsarType.string),
      IsarPropertySchema(name: 'value', type: IsarType.string),
      IsarPropertySchema(name: 'logicalOperator', type: IsarType.string),
    ],
    indexes: [],
  ),
  converter: IsarObjectConverter<void, DiscountRule>(
    serialize: serializeDiscountRule,
    deserialize: deserializeDiscountRule,
  ),
);

@isarProtected
int serializeDiscountRule(IsarWriter writer, DiscountRule object) {
  {
    final value = object.target;
    if (value == null) {
      IsarCore.writeNull(writer, 1);
    } else {
      IsarCore.writeString(writer, 1, value);
    }
  }
  {
    final value = object.value;
    if (value == null) {
      IsarCore.writeNull(writer, 2);
    } else {
      IsarCore.writeString(writer, 2, value);
    }
  }
  {
    final value = object.logicalOperator;
    if (value == null) {
      IsarCore.writeNull(writer, 3);
    } else {
      IsarCore.writeString(writer, 3, value);
    }
  }
  return 0;
}

@isarProtected
DiscountRule deserializeDiscountRule(IsarReader reader) {
  final String? _target;
  _target = IsarCore.readString(reader, 1);
  final String? _value;
  _value = IsarCore.readString(reader, 2);
  final String? _logicalOperator;
  _logicalOperator = IsarCore.readString(reader, 3);
  final object = DiscountRule(
    target: _target,
    value: _value,
    logicalOperator: _logicalOperator,
  );
  return object;
}

extension DiscountRuleQueryFilter
    on QueryBuilder<DiscountRule, DiscountRule, QFilterCondition> {
  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  targetIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const IsNullCondition(property: 1));
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  targetIsNotNull() {
    return QueryBuilder.apply(not(), (query) {
      return query.addFilterCondition(const IsNullCondition(property: 1));
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition> targetEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 1, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  targetGreaterThan(String? value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  targetGreaterThanOrEqualTo(String? value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  targetLessThan(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 1, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  targetLessThanOrEqualTo(String? value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition> targetBetween(
    String? lower,
    String? upper, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  targetStartsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  targetEndsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  targetContains(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition> targetMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  targetIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 1, value: ''),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  targetIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 1, value: ''),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  valueIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const IsNullCondition(property: 2));
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  valueIsNotNull() {
    return QueryBuilder.apply(not(), (query) {
      return query.addFilterCondition(const IsNullCondition(property: 2));
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition> valueEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 2, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  valueGreaterThan(String? value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  valueGreaterThanOrEqualTo(String? value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition> valueLessThan(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 2, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  valueLessThanOrEqualTo(String? value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition> valueBetween(
    String? lower,
    String? upper, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  valueStartsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition> valueEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition> valueContains(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition> valueMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  valueIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 2, value: ''),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  valueIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 2, value: ''),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const IsNullCondition(property: 3));
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorIsNotNull() {
    return QueryBuilder.apply(not(), (query) {
      return query.addFilterCondition(const IsNullCondition(property: 3));
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 3, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorGreaterThan(String? value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorGreaterThanOrEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorLessThan(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 3, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorLessThanOrEqualTo(String? value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorBetween(
    String? lower,
    String? upper, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorStartsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorEndsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorContains(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorMatches(String pattern, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 3, value: ''),
      );
    });
  }

  QueryBuilder<DiscountRule, DiscountRule, QAfterFilterCondition>
  logicalOperatorIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 3, value: ''),
      );
    });
  }
}

extension DiscountRuleQueryObject
    on QueryBuilder<DiscountRule, DiscountRule, QFilterCondition> {}
