// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'eu_stat.dart';

// **************************************************************************
// _IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, invalid_use_of_protected_member, lines_longer_than_80_chars, constant_identifier_names, avoid_js_rounded_ints, no_leading_underscores_for_local_identifiers, require_trailing_commas, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_in_if_null_operators, library_private_types_in_public_api, prefer_const_constructors
// ignore_for_file: type=lint

extension GetEuStatCollection on Isar {
  IsarCollection<int, EuStat> get euStats => this.collection();
}

final EuStatSchema = IsarGeneratedSchema(
  schema: IsarSchema(
    name: 'EuStat',
    idName: 'id',
    embedded: false,
    properties: [
      IsarPropertySchema(name: 'countryName', type: IsarType.string),
      IsarPropertySchema(name: 'gasoline95Price', type: IsarType.double),
      IsarPropertySchema(name: 'dieselPrice', type: IsarType.double),
      IsarPropertySchema(name: 'hasTaxes', type: IsarType.bool),
      IsarPropertySchema(name: 'reportDate', type: IsarType.string),
      IsarPropertySchema(name: 'flagEmoji', type: IsarType.string),
      IsarPropertySchema(name: 'localizedName', type: IsarType.string),
    ],
    indexes: [
      IsarIndexSchema(
        name: 'countryName',
        properties: ["countryName"],
        unique: false,
        hash: false,
      ),
      IsarIndexSchema(
        name: 'hasTaxes_countryName',
        properties: ["hasTaxes", "countryName"],
        unique: false,
        hash: false,
      ),
    ],
  ),
  converter: IsarObjectConverter<int, EuStat>(
    serialize: serializeEuStat,
    deserialize: deserializeEuStat,
    deserializeProperty: deserializeEuStatProp,
  ),
  getEmbeddedSchemas: () => [],
);

@isarProtected
int serializeEuStat(IsarWriter writer, EuStat object) {
  IsarCore.writeString(writer, 1, object.countryName);
  IsarCore.writeDouble(writer, 2, object.gasoline95Price);
  IsarCore.writeDouble(writer, 3, object.dieselPrice);
  IsarCore.writeBool(writer, 4, value: object.hasTaxes);
  IsarCore.writeString(writer, 5, object.reportDate);
  IsarCore.writeString(writer, 6, object.flagEmoji);
  IsarCore.writeString(writer, 7, object.localizedName);
  return object.id;
}

@isarProtected
EuStat deserializeEuStat(IsarReader reader) {
  final int _id;
  _id = IsarCore.readId(reader);
  final String _countryName;
  _countryName = IsarCore.readString(reader, 1) ?? '';
  final double _gasoline95Price;
  _gasoline95Price = IsarCore.readDouble(reader, 2);
  final double _dieselPrice;
  _dieselPrice = IsarCore.readDouble(reader, 3);
  final bool _hasTaxes;
  _hasTaxes = IsarCore.readBool(reader, 4);
  final String _reportDate;
  _reportDate = IsarCore.readString(reader, 5) ?? '';
  final object = EuStat(
    id: _id,
    countryName: _countryName,
    gasoline95Price: _gasoline95Price,
    dieselPrice: _dieselPrice,
    hasTaxes: _hasTaxes,
    reportDate: _reportDate,
  );
  return object;
}

@isarProtected
dynamic deserializeEuStatProp(IsarReader reader, int property) {
  switch (property) {
    case 0:
      return IsarCore.readId(reader);
    case 1:
      return IsarCore.readString(reader, 1) ?? '';
    case 2:
      return IsarCore.readDouble(reader, 2);
    case 3:
      return IsarCore.readDouble(reader, 3);
    case 4:
      return IsarCore.readBool(reader, 4);
    case 5:
      return IsarCore.readString(reader, 5) ?? '';
    case 6:
      return IsarCore.readString(reader, 6) ?? '';
    case 7:
      return IsarCore.readString(reader, 7) ?? '';
    default:
      throw ArgumentError('Unknown property: $property');
  }
}

sealed class _EuStatUpdate {
  bool call({
    required int id,
    String? countryName,
    double? gasoline95Price,
    double? dieselPrice,
    bool? hasTaxes,
    String? reportDate,
    String? flagEmoji,
    String? localizedName,
  });
}

class _EuStatUpdateImpl implements _EuStatUpdate {
  const _EuStatUpdateImpl(this.collection);

  final IsarCollection<int, EuStat> collection;

  @override
  bool call({
    required int id,
    Object? countryName = ignore,
    Object? gasoline95Price = ignore,
    Object? dieselPrice = ignore,
    Object? hasTaxes = ignore,
    Object? reportDate = ignore,
    Object? flagEmoji = ignore,
    Object? localizedName = ignore,
  }) {
    return collection.updateProperties(
          [id],
          {
            if (countryName != ignore) 1: countryName as String?,
            if (gasoline95Price != ignore) 2: gasoline95Price as double?,
            if (dieselPrice != ignore) 3: dieselPrice as double?,
            if (hasTaxes != ignore) 4: hasTaxes as bool?,
            if (reportDate != ignore) 5: reportDate as String?,
            if (flagEmoji != ignore) 6: flagEmoji as String?,
            if (localizedName != ignore) 7: localizedName as String?,
          },
        ) >
        0;
  }
}

sealed class _EuStatUpdateAll {
  int call({
    required List<int> id,
    String? countryName,
    double? gasoline95Price,
    double? dieselPrice,
    bool? hasTaxes,
    String? reportDate,
    String? flagEmoji,
    String? localizedName,
  });
}

class _EuStatUpdateAllImpl implements _EuStatUpdateAll {
  const _EuStatUpdateAllImpl(this.collection);

  final IsarCollection<int, EuStat> collection;

  @override
  int call({
    required List<int> id,
    Object? countryName = ignore,
    Object? gasoline95Price = ignore,
    Object? dieselPrice = ignore,
    Object? hasTaxes = ignore,
    Object? reportDate = ignore,
    Object? flagEmoji = ignore,
    Object? localizedName = ignore,
  }) {
    return collection.updateProperties(id, {
      if (countryName != ignore) 1: countryName as String?,
      if (gasoline95Price != ignore) 2: gasoline95Price as double?,
      if (dieselPrice != ignore) 3: dieselPrice as double?,
      if (hasTaxes != ignore) 4: hasTaxes as bool?,
      if (reportDate != ignore) 5: reportDate as String?,
      if (flagEmoji != ignore) 6: flagEmoji as String?,
      if (localizedName != ignore) 7: localizedName as String?,
    });
  }
}

extension EuStatUpdate on IsarCollection<int, EuStat> {
  _EuStatUpdate get update => _EuStatUpdateImpl(this);

  _EuStatUpdateAll get updateAll => _EuStatUpdateAllImpl(this);
}

sealed class _EuStatQueryUpdate {
  int call({
    String? countryName,
    double? gasoline95Price,
    double? dieselPrice,
    bool? hasTaxes,
    String? reportDate,
    String? flagEmoji,
    String? localizedName,
  });
}

class _EuStatQueryUpdateImpl implements _EuStatQueryUpdate {
  const _EuStatQueryUpdateImpl(this.query, {this.limit});

  final IsarQuery<EuStat> query;
  final int? limit;

  @override
  int call({
    Object? countryName = ignore,
    Object? gasoline95Price = ignore,
    Object? dieselPrice = ignore,
    Object? hasTaxes = ignore,
    Object? reportDate = ignore,
    Object? flagEmoji = ignore,
    Object? localizedName = ignore,
  }) {
    return query.updateProperties(limit: limit, {
      if (countryName != ignore) 1: countryName as String?,
      if (gasoline95Price != ignore) 2: gasoline95Price as double?,
      if (dieselPrice != ignore) 3: dieselPrice as double?,
      if (hasTaxes != ignore) 4: hasTaxes as bool?,
      if (reportDate != ignore) 5: reportDate as String?,
      if (flagEmoji != ignore) 6: flagEmoji as String?,
      if (localizedName != ignore) 7: localizedName as String?,
    });
  }
}

extension EuStatQueryUpdate on IsarQuery<EuStat> {
  _EuStatQueryUpdate get updateFirst => _EuStatQueryUpdateImpl(this, limit: 1);

  _EuStatQueryUpdate get updateAll => _EuStatQueryUpdateImpl(this);
}

class _EuStatQueryBuilderUpdateImpl implements _EuStatQueryUpdate {
  const _EuStatQueryBuilderUpdateImpl(this.query, {this.limit});

  final QueryBuilder<EuStat, EuStat, QOperations> query;
  final int? limit;

  @override
  int call({
    Object? countryName = ignore,
    Object? gasoline95Price = ignore,
    Object? dieselPrice = ignore,
    Object? hasTaxes = ignore,
    Object? reportDate = ignore,
    Object? flagEmoji = ignore,
    Object? localizedName = ignore,
  }) {
    final q = query.build();
    try {
      return q.updateProperties(limit: limit, {
        if (countryName != ignore) 1: countryName as String?,
        if (gasoline95Price != ignore) 2: gasoline95Price as double?,
        if (dieselPrice != ignore) 3: dieselPrice as double?,
        if (hasTaxes != ignore) 4: hasTaxes as bool?,
        if (reportDate != ignore) 5: reportDate as String?,
        if (flagEmoji != ignore) 6: flagEmoji as String?,
        if (localizedName != ignore) 7: localizedName as String?,
      });
    } finally {
      q.close();
    }
  }
}

extension EuStatQueryBuilderUpdate
    on QueryBuilder<EuStat, EuStat, QOperations> {
  _EuStatQueryUpdate get updateFirst =>
      _EuStatQueryBuilderUpdateImpl(this, limit: 1);

  _EuStatQueryUpdate get updateAll => _EuStatQueryBuilderUpdateImpl(this);
}

extension EuStatQueryFilter on QueryBuilder<EuStat, EuStat, QFilterCondition> {
  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> idEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> idGreaterThan(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> idGreaterThanOrEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> idLessThan(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(LessCondition(property: 0, value: value));
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> idLessThanOrEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> idBetween(
    int lower,
    int upper,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(property: 0, lower: lower, upper: upper),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> countryNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 1, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> countryNameGreaterThan(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition>
  countryNameGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> countryNameLessThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 1, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition>
  countryNameLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> countryNameBetween(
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> countryNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> countryNameEndsWith(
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> countryNameContains(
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> countryNameMatches(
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> countryNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 1, value: ''),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> countryNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 1, value: ''),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> gasoline95PriceEqualTo(
    double value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 2, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition>
  gasoline95PriceGreaterThan(double value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 2, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition>
  gasoline95PriceGreaterThanOrEqualTo(
    double value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 2, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> gasoline95PriceLessThan(
    double value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 2, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition>
  gasoline95PriceLessThanOrEqualTo(
    double value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 2, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> gasoline95PriceBetween(
    double lower,
    double upper, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 2,
          lower: lower,
          upper: upper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> dieselPriceEqualTo(
    double value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 3, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> dieselPriceGreaterThan(
    double value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 3, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition>
  dieselPriceGreaterThanOrEqualTo(
    double value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 3, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> dieselPriceLessThan(
    double value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 3, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition>
  dieselPriceLessThanOrEqualTo(
    double value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 3, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> dieselPriceBetween(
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> hasTaxesEqualTo(
    bool value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 4, value: value),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> reportDateEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 5, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> reportDateGreaterThan(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition>
  reportDateGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> reportDateLessThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 5, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition>
  reportDateLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> reportDateBetween(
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> reportDateStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> reportDateEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> reportDateContains(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> reportDateMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> reportDateIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 5, value: ''),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> reportDateIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 5, value: ''),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> flagEmojiEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 6, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> flagEmojiGreaterThan(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition>
  flagEmojiGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> flagEmojiLessThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 6, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition>
  flagEmojiLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> flagEmojiBetween(
    String lower,
    String upper, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> flagEmojiStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> flagEmojiEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> flagEmojiContains(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> flagEmojiMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> flagEmojiIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 6, value: ''),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> flagEmojiIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 6, value: ''),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> localizedNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 7, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> localizedNameGreaterThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 7,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition>
  localizedNameGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 7,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> localizedNameLessThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 7, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition>
  localizedNameLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 7,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> localizedNameBetween(
    String lower,
    String upper, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 7,
          lower: lower,
          upper: upper,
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
        StartsWithCondition(
          property: 7,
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
        EndsWithCondition(
          property: 7,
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
        ContainsCondition(
          property: 7,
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
        MatchesCondition(
          property: 7,
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition> localizedNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 7, value: ''),
      );
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterFilterCondition>
  localizedNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 7, value: ''),
      );
    });
  }
}

extension EuStatQueryObject on QueryBuilder<EuStat, EuStat, QFilterCondition> {}

extension EuStatQuerySortBy on QueryBuilder<EuStat, EuStat, QSortBy> {
  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByCountryName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByCountryNameDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByGasoline95Price() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByGasoline95PriceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, sort: Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByDieselPrice() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByDieselPriceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, sort: Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByHasTaxes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByHasTaxesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4, sort: Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByReportDate({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(5, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByReportDateDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(5, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByFlagEmoji({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(6, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByFlagEmojiDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(6, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByLocalizedName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(7, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> sortByLocalizedNameDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(7, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }
}

extension EuStatQuerySortThenBy on QueryBuilder<EuStat, EuStat, QSortThenBy> {
  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByCountryName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByCountryNameDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByGasoline95Price() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByGasoline95PriceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, sort: Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByDieselPrice() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByDieselPriceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, sort: Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByHasTaxes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByHasTaxesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4, sort: Sort.desc);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByReportDate({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(5, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByReportDateDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(5, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByFlagEmoji({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(6, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByFlagEmojiDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(6, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByLocalizedName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(7, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterSortBy> thenByLocalizedNameDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(7, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }
}

extension EuStatQueryWhereDistinct on QueryBuilder<EuStat, EuStat, QDistinct> {
  QueryBuilder<EuStat, EuStat, QAfterDistinct> distinctByCountryName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterDistinct> distinctByGasoline95Price() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(2);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterDistinct> distinctByDieselPrice() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(3);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterDistinct> distinctByHasTaxes() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(4);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterDistinct> distinctByReportDate({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(5, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterDistinct> distinctByFlagEmoji({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(6, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EuStat, EuStat, QAfterDistinct> distinctByLocalizedName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(7, caseSensitive: caseSensitive);
    });
  }
}

extension EuStatQueryProperty1 on QueryBuilder<EuStat, EuStat, QProperty> {
  QueryBuilder<EuStat, int, QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<EuStat, String, QAfterProperty> countryNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<EuStat, double, QAfterProperty> gasoline95PriceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<EuStat, double, QAfterProperty> dieselPriceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<EuStat, bool, QAfterProperty> hasTaxesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }

  QueryBuilder<EuStat, String, QAfterProperty> reportDateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(5);
    });
  }

  QueryBuilder<EuStat, String, QAfterProperty> flagEmojiProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(6);
    });
  }

  QueryBuilder<EuStat, String, QAfterProperty> localizedNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(7);
    });
  }
}

extension EuStatQueryProperty2<R> on QueryBuilder<EuStat, R, QAfterProperty> {
  QueryBuilder<EuStat, (R, int), QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<EuStat, (R, String), QAfterProperty> countryNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<EuStat, (R, double), QAfterProperty> gasoline95PriceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<EuStat, (R, double), QAfterProperty> dieselPriceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<EuStat, (R, bool), QAfterProperty> hasTaxesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }

  QueryBuilder<EuStat, (R, String), QAfterProperty> reportDateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(5);
    });
  }

  QueryBuilder<EuStat, (R, String), QAfterProperty> flagEmojiProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(6);
    });
  }

  QueryBuilder<EuStat, (R, String), QAfterProperty> localizedNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(7);
    });
  }
}

extension EuStatQueryProperty3<R1, R2>
    on QueryBuilder<EuStat, (R1, R2), QAfterProperty> {
  QueryBuilder<EuStat, (R1, R2, int), QOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<EuStat, (R1, R2, String), QOperations> countryNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<EuStat, (R1, R2, double), QOperations>
  gasoline95PriceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<EuStat, (R1, R2, double), QOperations> dieselPriceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<EuStat, (R1, R2, bool), QOperations> hasTaxesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }

  QueryBuilder<EuStat, (R1, R2, String), QOperations> reportDateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(5);
    });
  }

  QueryBuilder<EuStat, (R1, R2, String), QOperations> flagEmojiProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(6);
    });
  }

  QueryBuilder<EuStat, (R1, R2, String), QOperations> localizedNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(7);
    });
  }
}
