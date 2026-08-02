// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'discount_plan.dart';

// **************************************************************************
// _IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, invalid_use_of_protected_member, lines_longer_than_80_chars, constant_identifier_names, avoid_js_rounded_ints, no_leading_underscores_for_local_identifiers, require_trailing_commas, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_in_if_null_operators, library_private_types_in_public_api, prefer_const_constructors
// ignore_for_file: type=lint

extension GetDiscountPlanCollection on Isar {
  IsarCollection<int, DiscountPlan> get discountPlans => this.collection();
}

final DiscountPlanSchema = IsarGeneratedSchema(
  schema: IsarSchema(
    name: 'DiscountPlan',
    idName: 'id',
    embedded: false,
    properties: [
      IsarPropertySchema(name: 'operatorName', type: IsarType.string),
      IsarPropertySchema(name: 'planName', type: IsarType.string),
      IsarPropertySchema(name: 'description', type: IsarType.string),
      IsarPropertySchema(name: 'validDate', type: IsarType.string),
      IsarPropertySchema(name: 'discountAmount', type: IsarType.double),
      IsarPropertySchema(name: 'discountType', type: IsarType.string),
      IsarPropertySchema(name: 'targetAudience', type: IsarType.string),
    ],
    indexes: [],
  ),
  converter: IsarObjectConverter<int, DiscountPlan>(
    serialize: serializeDiscountPlan,
    deserialize: deserializeDiscountPlan,
    deserializeProperty: deserializeDiscountPlanProp,
  ),
  getEmbeddedSchemas: () => [],
);

@isarProtected
int serializeDiscountPlan(IsarWriter writer, DiscountPlan object) {
  IsarCore.writeString(writer, 1, object.operatorName);
  IsarCore.writeString(writer, 2, object.planName);
  IsarCore.writeString(writer, 3, object.description);
  IsarCore.writeString(writer, 4, object.validDate);
  IsarCore.writeDouble(writer, 5, object.discountAmount);
  IsarCore.writeString(writer, 6, object.discountType);
  IsarCore.writeString(writer, 7, object.targetAudience);
  return object.id;
}

@isarProtected
DiscountPlan deserializeDiscountPlan(IsarReader reader) {
  final int _id;
  _id = IsarCore.readId(reader);
  final String _operatorName;
  _operatorName = IsarCore.readString(reader, 1) ?? '';
  final String _planName;
  _planName = IsarCore.readString(reader, 2) ?? '';
  final String _description;
  _description = IsarCore.readString(reader, 3) ?? '';
  final String _validDate;
  _validDate = IsarCore.readString(reader, 4) ?? '';
  final double _discountAmount;
  _discountAmount = IsarCore.readDouble(reader, 5);
  final String _discountType;
  _discountType = IsarCore.readString(reader, 6) ?? '';
  final String _targetAudience;
  _targetAudience = IsarCore.readString(reader, 7) ?? '';
  final object = DiscountPlan(
    id: _id,
    operatorName: _operatorName,
    planName: _planName,
    description: _description,
    validDate: _validDate,
    discountAmount: _discountAmount,
    discountType: _discountType,
    targetAudience: _targetAudience,
  );
  return object;
}

@isarProtected
dynamic deserializeDiscountPlanProp(IsarReader reader, int property) {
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
      return IsarCore.readString(reader, 6) ?? '';
    case 7:
      return IsarCore.readString(reader, 7) ?? '';
    default:
      throw ArgumentError('Unknown property: $property');
  }
}

sealed class _DiscountPlanUpdate {
  bool call({
    required int id,
    String? operatorName,
    String? planName,
    String? description,
    String? validDate,
    double? discountAmount,
    String? discountType,
    String? targetAudience,
  });
}

class _DiscountPlanUpdateImpl implements _DiscountPlanUpdate {
  const _DiscountPlanUpdateImpl(this.collection);

  final IsarCollection<int, DiscountPlan> collection;

  @override
  bool call({
    required int id,
    Object? operatorName = ignore,
    Object? planName = ignore,
    Object? description = ignore,
    Object? validDate = ignore,
    Object? discountAmount = ignore,
    Object? discountType = ignore,
    Object? targetAudience = ignore,
  }) {
    return collection.updateProperties(
          [id],
          {
            if (operatorName != ignore) 1: operatorName as String?,
            if (planName != ignore) 2: planName as String?,
            if (description != ignore) 3: description as String?,
            if (validDate != ignore) 4: validDate as String?,
            if (discountAmount != ignore) 5: discountAmount as double?,
            if (discountType != ignore) 6: discountType as String?,
            if (targetAudience != ignore) 7: targetAudience as String?,
          },
        ) >
        0;
  }
}

sealed class _DiscountPlanUpdateAll {
  int call({
    required List<int> id,
    String? operatorName,
    String? planName,
    String? description,
    String? validDate,
    double? discountAmount,
    String? discountType,
    String? targetAudience,
  });
}

class _DiscountPlanUpdateAllImpl implements _DiscountPlanUpdateAll {
  const _DiscountPlanUpdateAllImpl(this.collection);

  final IsarCollection<int, DiscountPlan> collection;

  @override
  int call({
    required List<int> id,
    Object? operatorName = ignore,
    Object? planName = ignore,
    Object? description = ignore,
    Object? validDate = ignore,
    Object? discountAmount = ignore,
    Object? discountType = ignore,
    Object? targetAudience = ignore,
  }) {
    return collection.updateProperties(id, {
      if (operatorName != ignore) 1: operatorName as String?,
      if (planName != ignore) 2: planName as String?,
      if (description != ignore) 3: description as String?,
      if (validDate != ignore) 4: validDate as String?,
      if (discountAmount != ignore) 5: discountAmount as double?,
      if (discountType != ignore) 6: discountType as String?,
      if (targetAudience != ignore) 7: targetAudience as String?,
    });
  }
}

extension DiscountPlanUpdate on IsarCollection<int, DiscountPlan> {
  _DiscountPlanUpdate get update => _DiscountPlanUpdateImpl(this);

  _DiscountPlanUpdateAll get updateAll => _DiscountPlanUpdateAllImpl(this);
}

sealed class _DiscountPlanQueryUpdate {
  int call({
    String? operatorName,
    String? planName,
    String? description,
    String? validDate,
    double? discountAmount,
    String? discountType,
    String? targetAudience,
  });
}

class _DiscountPlanQueryUpdateImpl implements _DiscountPlanQueryUpdate {
  const _DiscountPlanQueryUpdateImpl(this.query, {this.limit});

  final IsarQuery<DiscountPlan> query;
  final int? limit;

  @override
  int call({
    Object? operatorName = ignore,
    Object? planName = ignore,
    Object? description = ignore,
    Object? validDate = ignore,
    Object? discountAmount = ignore,
    Object? discountType = ignore,
    Object? targetAudience = ignore,
  }) {
    return query.updateProperties(limit: limit, {
      if (operatorName != ignore) 1: operatorName as String?,
      if (planName != ignore) 2: planName as String?,
      if (description != ignore) 3: description as String?,
      if (validDate != ignore) 4: validDate as String?,
      if (discountAmount != ignore) 5: discountAmount as double?,
      if (discountType != ignore) 6: discountType as String?,
      if (targetAudience != ignore) 7: targetAudience as String?,
    });
  }
}

extension DiscountPlanQueryUpdate on IsarQuery<DiscountPlan> {
  _DiscountPlanQueryUpdate get updateFirst =>
      _DiscountPlanQueryUpdateImpl(this, limit: 1);

  _DiscountPlanQueryUpdate get updateAll => _DiscountPlanQueryUpdateImpl(this);
}

class _DiscountPlanQueryBuilderUpdateImpl implements _DiscountPlanQueryUpdate {
  const _DiscountPlanQueryBuilderUpdateImpl(this.query, {this.limit});

  final QueryBuilder<DiscountPlan, DiscountPlan, QOperations> query;
  final int? limit;

  @override
  int call({
    Object? operatorName = ignore,
    Object? planName = ignore,
    Object? description = ignore,
    Object? validDate = ignore,
    Object? discountAmount = ignore,
    Object? discountType = ignore,
    Object? targetAudience = ignore,
  }) {
    final q = query.build();
    try {
      return q.updateProperties(limit: limit, {
        if (operatorName != ignore) 1: operatorName as String?,
        if (planName != ignore) 2: planName as String?,
        if (description != ignore) 3: description as String?,
        if (validDate != ignore) 4: validDate as String?,
        if (discountAmount != ignore) 5: discountAmount as double?,
        if (discountType != ignore) 6: discountType as String?,
        if (targetAudience != ignore) 7: targetAudience as String?,
      });
    } finally {
      q.close();
    }
  }
}

extension DiscountPlanQueryBuilderUpdate
    on QueryBuilder<DiscountPlan, DiscountPlan, QOperations> {
  _DiscountPlanQueryUpdate get updateFirst =>
      _DiscountPlanQueryBuilderUpdateImpl(this, limit: 1);

  _DiscountPlanQueryUpdate get updateAll =>
      _DiscountPlanQueryBuilderUpdateImpl(this);
}

extension DiscountPlanQueryFilter
    on QueryBuilder<DiscountPlan, DiscountPlan, QFilterCondition> {
  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition> idEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition> idGreaterThan(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  idGreaterThanOrEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition> idLessThan(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(LessCondition(property: 0, value: value));
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  idLessThanOrEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 0, value: value),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition> idBetween(
    int lower,
    int upper,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(property: 0, lower: lower, upper: upper),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  operatorNameEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 1, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  operatorNameGreaterThan(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  operatorNameGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  operatorNameLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 1, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  operatorNameLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  operatorNameBetween(String lower, String upper, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  operatorNameStartsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  operatorNameEndsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  operatorNameContains(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  operatorNameMatches(String pattern, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  operatorNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 1, value: ''),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  operatorNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 1, value: ''),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  planNameEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 2, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  planNameGreaterThan(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  planNameGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  planNameLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 2, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  planNameLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  planNameBetween(String lower, String upper, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  planNameStartsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  planNameEndsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  planNameContains(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  planNameMatches(String pattern, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  planNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 2, value: ''),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  planNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 2, value: ''),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  descriptionEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 3, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  descriptionGreaterThan(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  descriptionGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  descriptionLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 3, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  descriptionLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  descriptionBetween(String lower, String upper, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  descriptionStartsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  descriptionEndsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  descriptionContains(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  descriptionMatches(String pattern, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  descriptionIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 3, value: ''),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  descriptionIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 3, value: ''),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  validDateEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 4, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  validDateGreaterThan(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  validDateGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  validDateLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 4, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  validDateLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  validDateBetween(String lower, String upper, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  validDateStartsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  validDateEndsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  validDateContains(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  validDateMatches(String pattern, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  validDateIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 4, value: ''),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  validDateIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 4, value: ''),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  discountAmountEqualTo(double value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 5, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  discountAmountGreaterThan(double value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(property: 5, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  discountAmountGreaterThanOrEqualTo(
    double value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(property: 5, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  discountAmountLessThan(double value, {double epsilon = Filter.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 5, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  discountAmountLessThanOrEqualTo(
    double value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(property: 5, value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  discountAmountBetween(
    double lower,
    double upper, {
    double epsilon = Filter.epsilon,
  }) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  discountTypeEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 6, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  discountTypeGreaterThan(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  discountTypeGreaterThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  discountTypeLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 6, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  discountTypeLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  discountTypeBetween(String lower, String upper, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  discountTypeStartsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  discountTypeEndsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  discountTypeContains(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  discountTypeMatches(String pattern, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  discountTypeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 6, value: ''),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  discountTypeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 6, value: ''),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  targetAudienceEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(property: 7, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  targetAudienceGreaterThan(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  targetAudienceGreaterThanOrEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  targetAudienceLessThan(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(property: 7, value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  targetAudienceLessThanOrEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  targetAudienceBetween(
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  targetAudienceStartsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  targetAudienceEndsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  targetAudienceContains(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  targetAudienceMatches(String pattern, {bool caseSensitive = true}) {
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

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  targetAudienceIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(property: 7, value: ''),
      );
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterFilterCondition>
  targetAudienceIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(property: 7, value: ''),
      );
    });
  }
}

extension DiscountPlanQueryObject
    on QueryBuilder<DiscountPlan, DiscountPlan, QFilterCondition> {}

extension DiscountPlanQuerySortBy
    on QueryBuilder<DiscountPlan, DiscountPlan, QSortBy> {
  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> sortById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> sortByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> sortByOperatorName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy>
  sortByOperatorNameDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> sortByPlanName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> sortByPlanNameDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> sortByDescription({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> sortByDescriptionDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> sortByValidDate({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> sortByValidDateDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy>
  sortByDiscountAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(5);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy>
  sortByDiscountAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(5, sort: Sort.desc);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> sortByDiscountType({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(6, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy>
  sortByDiscountTypeDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(6, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> sortByTargetAudience({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(7, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy>
  sortByTargetAudienceDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(7, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }
}

extension DiscountPlanQuerySortThenBy
    on QueryBuilder<DiscountPlan, DiscountPlan, QSortThenBy> {
  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> thenByOperatorName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy>
  thenByOperatorNameDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> thenByPlanName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> thenByPlanNameDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> thenByDescription({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> thenByDescriptionDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> thenByValidDate({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> thenByValidDateDesc({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy>
  thenByDiscountAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(5);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy>
  thenByDiscountAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(5, sort: Sort.desc);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> thenByDiscountType({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(6, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy>
  thenByDiscountTypeDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(6, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy> thenByTargetAudience({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(7, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterSortBy>
  thenByTargetAudienceDesc({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(7, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }
}

extension DiscountPlanQueryWhereDistinct
    on QueryBuilder<DiscountPlan, DiscountPlan, QDistinct> {
  QueryBuilder<DiscountPlan, DiscountPlan, QAfterDistinct>
  distinctByOperatorName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterDistinct> distinctByPlanName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(2, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterDistinct>
  distinctByDescription({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(3, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterDistinct> distinctByValidDate({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(4, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterDistinct>
  distinctByDiscountAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(5);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterDistinct>
  distinctByDiscountType({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(6, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DiscountPlan, DiscountPlan, QAfterDistinct>
  distinctByTargetAudience({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(7, caseSensitive: caseSensitive);
    });
  }
}

extension DiscountPlanQueryProperty1
    on QueryBuilder<DiscountPlan, DiscountPlan, QProperty> {
  QueryBuilder<DiscountPlan, int, QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<DiscountPlan, String, QAfterProperty> operatorNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<DiscountPlan, String, QAfterProperty> planNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<DiscountPlan, String, QAfterProperty> descriptionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<DiscountPlan, String, QAfterProperty> validDateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }

  QueryBuilder<DiscountPlan, double, QAfterProperty> discountAmountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(5);
    });
  }

  QueryBuilder<DiscountPlan, String, QAfterProperty> discountTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(6);
    });
  }

  QueryBuilder<DiscountPlan, String, QAfterProperty> targetAudienceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(7);
    });
  }
}

extension DiscountPlanQueryProperty2<R>
    on QueryBuilder<DiscountPlan, R, QAfterProperty> {
  QueryBuilder<DiscountPlan, (R, int), QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<DiscountPlan, (R, String), QAfterProperty>
  operatorNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<DiscountPlan, (R, String), QAfterProperty> planNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<DiscountPlan, (R, String), QAfterProperty>
  descriptionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<DiscountPlan, (R, String), QAfterProperty> validDateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }

  QueryBuilder<DiscountPlan, (R, double), QAfterProperty>
  discountAmountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(5);
    });
  }

  QueryBuilder<DiscountPlan, (R, String), QAfterProperty>
  discountTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(6);
    });
  }

  QueryBuilder<DiscountPlan, (R, String), QAfterProperty>
  targetAudienceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(7);
    });
  }
}

extension DiscountPlanQueryProperty3<R1, R2>
    on QueryBuilder<DiscountPlan, (R1, R2), QAfterProperty> {
  QueryBuilder<DiscountPlan, (R1, R2, int), QOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<DiscountPlan, (R1, R2, String), QOperations>
  operatorNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<DiscountPlan, (R1, R2, String), QOperations> planNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<DiscountPlan, (R1, R2, String), QOperations>
  descriptionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<DiscountPlan, (R1, R2, String), QOperations>
  validDateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }

  QueryBuilder<DiscountPlan, (R1, R2, double), QOperations>
  discountAmountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(5);
    });
  }

  QueryBuilder<DiscountPlan, (R1, R2, String), QOperations>
  discountTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(6);
    });
  }

  QueryBuilder<DiscountPlan, (R1, R2, String), QOperations>
  targetAudienceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(7);
    });
  }
}
