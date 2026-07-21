// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_entity.dart';

// **************************************************************************
// _IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, invalid_use_of_protected_member, lines_longer_than_80_chars, constant_identifier_names, avoid_js_rounded_ints, no_leading_underscores_for_local_identifiers, require_trailing_commas, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_in_if_null_operators, library_private_types_in_public_api, prefer_const_constructors
// ignore_for_file: type=lint

extension GetBrandEntityCollection on Isar {
  IsarCollection<int, BrandEntity> get brandEntitys => this.collection();
}

final BrandEntitySchema = IsarGeneratedSchema(
  schema: IsarSchema(
    name: 'BrandEntity',
    idName: 'id',
    embedded: false,
    properties: [
      IsarPropertySchema(name: 'brandId', type: IsarType.string),
      IsarPropertySchema(name: 'logoUrl', type: IsarType.string),
      IsarPropertySchema(name: 'keywords', type: IsarType.stringList),
      IsarPropertySchema(name: 'countries', type: IsarType.stringList),
    ],
    indexes: [
      IsarIndexSchema(
        name: 'brandId',
        properties: ["brandId"],
        unique: true,
        hash: false,
      ),
    ],
  ),
  converter: IsarObjectConverter<int, BrandEntity>(
    serialize: serializeBrandEntity,
    deserialize: deserializeBrandEntity,
    deserializeProperty: deserializeBrandEntityProp,
  ),
  getEmbeddedSchemas: () => [],
);

@isarProtected
int serializeBrandEntity(IsarWriter writer, BrandEntity object) {
  IsarCore.writeString(writer, 1, object.brandId);
  IsarCore.writeString(writer, 2, object.logoUrl);
  {
    final list = object.keywords;
    final listWriter = IsarCore.beginList(writer, 3, list.length);
    for (var i = 0; i < list.length; i++) {
      IsarCore.writeString(listWriter, i, list[i]);
    }
    IsarCore.endList(writer, listWriter);
  }
  {
    final list = object.countries;
    final listWriter = IsarCore.beginList(writer, 4, list.length);
    for (var i = 0; i < list.length; i++) {
      IsarCore.writeString(listWriter, i, list[i]);
    }
    IsarCore.endList(writer, listWriter);
  }
  return object.id;
}

@isarProtected
BrandEntity deserializeBrandEntity(IsarReader reader) {
  final object = BrandEntity();
  object.id = IsarCore.readId(reader);
  object.brandId = IsarCore.readString(reader, 1) ?? '';
  object.logoUrl = IsarCore.readString(reader, 2) ?? '';
  {
    final length = IsarCore.readList(reader, 3, IsarCore.readerPtrPtr);
    {
      final reader = IsarCore.readerPtr;
      if (reader.isNull) {
        object.keywords = const <String>[];
      } else {
        final list = List<String>.filled(length, '', growable: true);
        for (var i = 0; i < length; i++) {
          list[i] = IsarCore.readString(reader, i) ?? '';
        }
        IsarCore.freeReader(reader);
        object.keywords = list;
      }
    }
  }
  {
    final length = IsarCore.readList(reader, 4, IsarCore.readerPtrPtr);
    {
      final reader = IsarCore.readerPtr;
      if (reader.isNull) {
        object.countries = const <String>[];
      } else {
        final list = List<String>.filled(length, '', growable: true);
        for (var i = 0; i < length; i++) {
          list[i] = IsarCore.readString(reader, i) ?? '';
        }
        IsarCore.freeReader(reader);
        object.countries = list;
      }
    }
  }
  return object;
}

@isarProtected
dynamic deserializeBrandEntityProp(IsarReader reader, int property) {
  switch (property) {
    case 0:
      return IsarCore.readId(reader);
    case 1:
      return IsarCore.readString(reader, 1) ?? '';
    case 2:
      return IsarCore.readString(reader, 2) ?? '';
    case 3:
      {
        final length = IsarCore.readList(reader, 3, IsarCore.readerPtrPtr);
        {
          final reader = IsarCore.readerPtr;
          if (reader.isNull) {
            return const <String>[];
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
    case 4:
      {
        final length = IsarCore.readList(reader, 4, IsarCore.readerPtrPtr);
        {
          final reader = IsarCore.readerPtr;
          if (reader.isNull) {
            return const <String>[];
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
    default:
      throw ArgumentError('Unknown property: $property');
  }
}

sealed class _BrandEntityUpdate {
  bool call({required int id, String? brandId, String? logoUrl});
}

class _BrandEntityUpdateImpl implements _BrandEntityUpdate {
  const _BrandEntityUpdateImpl(this.collection);

  final IsarCollection<int, BrandEntity> collection;

  @override
  bool call({
    required int id,
    Object? brandId = ignore,
    Object? logoUrl = ignore,
  }) {
    return collection.updateProperties(
          [id],
          {
            if (brandId != ignore) 1: brandId as String?,
            if (logoUrl != ignore) 2: logoUrl as String?,
          },
        ) >
        0;
  }
}

sealed class _BrandEntityUpdateAll {
  int call({required List<int> id, String? brandId, String? logoUrl});
}

class _BrandEntityUpdateAllImpl implements _BrandEntityUpdateAll {
  const _BrandEntityUpdateAllImpl(this.collection);

  final IsarCollection<int, BrandEntity> collection;

  @override
  int call({
    required List<int> id,
    Object? brandId = ignore,
    Object? logoUrl = ignore,
  }) {
    return collection.updateProperties(id, {
      if (brandId != ignore) 1: brandId as String?,
      if (logoUrl != ignore) 2: logoUrl as String?,
    });
  }
}

extension BrandEntityUpdate on IsarCollection<int, BrandEntity> {
  _BrandEntityUpdate get update => _BrandEntityUpdateImpl(this);

  _BrandEntityUpdateAll get updateAll => _BrandEntityUpdateAllImpl(this);
}

sealed class _BrandEntityQueryUpdate {
  int call({String? brandId, String? logoUrl});
}

class _BrandEntityQueryUpdateImpl implements _BrandEntityQueryUpdate {
  const _BrandEntityQueryUpdateImpl(this.query, {this.limit});

  final IsarQuery<BrandEntity> query;
  final int? limit;

  @override
  int call({Object? brandId = ignore, Object? logoUrl = ignore}) {
    return query.updateProperties(limit: limit, {
      if (brandId != ignore) 1: brandId as String?,
      if (logoUrl != ignore) 2: logoUrl as String?,
    });
  }
}

extension BrandEntityQueryUpdate on IsarQuery<BrandEntity> {
  _BrandEntityQueryUpdate get updateFirst =>
      _BrandEntityQueryUpdateImpl(this, limit: 1);

  _BrandEntityQueryUpdate get updateAll => _BrandEntityQueryUpdateImpl(this);
}

class _BrandEntityQueryBuilderUpdateImpl implements _BrandEntityQueryUpdate {
  const _BrandEntityQueryBuilderUpdateImpl(this.query, {this.limit});

  final QueryBuilder<BrandEntity, BrandEntity, QOperations> query;
  final int? limit;

  @override
  int call({Object? brandId = ignore, Object? logoUrl = ignore}) {
    final q = query.build();
    try {
      return q.updateProperties(limit: limit, {
        if (brandId != ignore) 1: brandId as String?,
        if (logoUrl != ignore) 2: logoUrl as String?,
      });
    } finally {
      q.close();
    }
  }
}

extension BrandEntityQueryBuilderUpdate
    on QueryBuilder<BrandEntity, BrandEntity, QOperations> {
  _BrandEntityQueryUpdate get updateFirst =>
      _BrandEntityQueryBuilderUpdateImpl(this, limit: 1);

  _BrandEntityQueryUpdate get updateAll =>
      _BrandEntityQueryBuilderUpdateImpl(this);
}

extension BrandEntityQueryFilter
    on QueryBuilder<BrandEntity, BrandEntity, QFilterCondition> {
  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> idEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> idGreaterThan(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  idGreaterThanOrEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> idLessThan(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(LessCondition(property: 0, value: value));
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  idLessThanOrEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> idBetween(
    int lower,
    int upper,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(property: 0, lower: lower, upper: upper),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> brandIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 1, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  brandIdGreaterThan(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  brandIdGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> brandIdLessThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 1, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  brandIdLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> brandIdBetween(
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  brandIdStartsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> brandIdEndsWith(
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> brandIdContains(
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> brandIdMatches(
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  brandIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 1, value: ''),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  brandIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 1, value: ''),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> logoUrlEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 2, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  logoUrlGreaterThan(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  logoUrlGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> logoUrlLessThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 2, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  logoUrlLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> logoUrlBetween(
    String lower,
    String upper, {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  logoUrlStartsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> logoUrlEndsWith(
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> logoUrlContains(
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition> logoUrlMatches(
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  logoUrlIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 2, value: ''),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  logoUrlIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 2, value: ''),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 3, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementGreaterThan(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementGreaterThanOrEqualTo(
    String value, {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 3, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementBetween(
    String lower,
    String upper, {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementStartsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementEndsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementContains(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementMatches(String pattern, {bool caseSensitive = true}) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 3, value: ''),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 3, value: ''),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsIsEmpty() {
    return not().keywordsIsNotEmpty();
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  keywordsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterOrEqualCondition(property: 3, value: null),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 4, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementGreaterThan(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementGreaterThanOrEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 4, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementBetween(
    String lower,
    String upper, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementStartsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementEndsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementContains(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementMatches(String pattern, {bool caseSensitive = true}) {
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

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 4, value: ''),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 4, value: ''),
      );
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesIsEmpty() {
    return not().countriesIsNotEmpty();
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterFilterCondition>
  countriesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterOrEqualCondition(property: 4, value: null),
      );
    });
  }
}

extension BrandEntityQueryObject
    on QueryBuilder<BrandEntity, BrandEntity, QFilterCondition> {}

extension BrandEntityQuerySortBy
    on QueryBuilder<BrandEntity, BrandEntity, QSortBy> {
  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> sortById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> sortByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> sortByBrandId({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> sortByBrandIdDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> sortByLogoUrl({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> sortByLogoUrlDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }
}

extension BrandEntityQuerySortThenBy
    on QueryBuilder<BrandEntity, BrandEntity, QSortThenBy> {
  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> thenByBrandId({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> thenByBrandIdDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> thenByLogoUrl({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterSortBy> thenByLogoUrlDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }
}

extension BrandEntityQueryWhereDistinct
    on QueryBuilder<BrandEntity, BrandEntity, QDistinct> {
  QueryBuilder<BrandEntity, BrandEntity, QAfterDistinct> distinctByBrandId({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterDistinct> distinctByLogoUrl({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(2, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterDistinct> distinctByKeywords() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(3);
    });
  }

  QueryBuilder<BrandEntity, BrandEntity, QAfterDistinct> distinctByCountries() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(4);
    });
  }
}

extension BrandEntityQueryProperty1
    on QueryBuilder<BrandEntity, BrandEntity, QProperty> {
  QueryBuilder<BrandEntity, int, QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<BrandEntity, String, QAfterProperty> brandIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<BrandEntity, String, QAfterProperty> logoUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<BrandEntity, List<String>, QAfterProperty> keywordsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<BrandEntity, List<String>, QAfterProperty> countriesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }
}

extension BrandEntityQueryProperty2<R>
    on QueryBuilder<BrandEntity, R, QAfterProperty> {
  QueryBuilder<BrandEntity, (R, int), QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<BrandEntity, (R, String), QAfterProperty> brandIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<BrandEntity, (R, String), QAfterProperty> logoUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<BrandEntity, (R, List<String>), QAfterProperty>
  keywordsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<BrandEntity, (R, List<String>), QAfterProperty>
  countriesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }
}

extension BrandEntityQueryProperty3<R1, R2>
    on QueryBuilder<BrandEntity, (R1, R2), QAfterProperty> {
  QueryBuilder<BrandEntity, (R1, R2, int), QOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<BrandEntity, (R1, R2, String), QOperations> brandIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<BrandEntity, (R1, R2, String), QOperations> logoUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<BrandEntity, (R1, R2, List<String>), QOperations>
  keywordsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<BrandEntity, (R1, R2, List<String>), QOperations>
  countriesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }
}
