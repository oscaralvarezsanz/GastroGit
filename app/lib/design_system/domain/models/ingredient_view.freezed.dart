// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ingredient_view.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$IngredientView {
  String get slug => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  QuantityView get quantity => throw _privateConstructorUsedError;
  String? get preparation => throw _privateConstructorUsedError;
  bool get optional => throw _privateConstructorUsedError;
  bool get anchor => throw _privateConstructorUsedError;

  /// Create a copy of IngredientView
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $IngredientViewCopyWith<IngredientView> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $IngredientViewCopyWith<$Res> {
  factory $IngredientViewCopyWith(
    IngredientView value,
    $Res Function(IngredientView) then,
  ) = _$IngredientViewCopyWithImpl<$Res, IngredientView>;
  @useResult
  $Res call({
    String slug,
    String name,
    QuantityView quantity,
    String? preparation,
    bool optional,
    bool anchor,
  });

  $QuantityViewCopyWith<$Res> get quantity;
}

/// @nodoc
class _$IngredientViewCopyWithImpl<$Res, $Val extends IngredientView>
    implements $IngredientViewCopyWith<$Res> {
  _$IngredientViewCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of IngredientView
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? slug = null,
    Object? name = null,
    Object? quantity = null,
    Object? preparation = freezed,
    Object? optional = null,
    Object? anchor = null,
  }) {
    return _then(
      _value.copyWith(
            slug: null == slug
                ? _value.slug
                : slug // ignore: cast_nullable_to_non_nullable
                      as String,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            quantity: null == quantity
                ? _value.quantity
                : quantity // ignore: cast_nullable_to_non_nullable
                      as QuantityView,
            preparation: freezed == preparation
                ? _value.preparation
                : preparation // ignore: cast_nullable_to_non_nullable
                      as String?,
            optional: null == optional
                ? _value.optional
                : optional // ignore: cast_nullable_to_non_nullable
                      as bool,
            anchor: null == anchor
                ? _value.anchor
                : anchor // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }

  /// Create a copy of IngredientView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $QuantityViewCopyWith<$Res> get quantity {
    return $QuantityViewCopyWith<$Res>(_value.quantity, (value) {
      return _then(_value.copyWith(quantity: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$IngredientViewImplCopyWith<$Res>
    implements $IngredientViewCopyWith<$Res> {
  factory _$$IngredientViewImplCopyWith(
    _$IngredientViewImpl value,
    $Res Function(_$IngredientViewImpl) then,
  ) = __$$IngredientViewImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String slug,
    String name,
    QuantityView quantity,
    String? preparation,
    bool optional,
    bool anchor,
  });

  @override
  $QuantityViewCopyWith<$Res> get quantity;
}

/// @nodoc
class __$$IngredientViewImplCopyWithImpl<$Res>
    extends _$IngredientViewCopyWithImpl<$Res, _$IngredientViewImpl>
    implements _$$IngredientViewImplCopyWith<$Res> {
  __$$IngredientViewImplCopyWithImpl(
    _$IngredientViewImpl _value,
    $Res Function(_$IngredientViewImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of IngredientView
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? slug = null,
    Object? name = null,
    Object? quantity = null,
    Object? preparation = freezed,
    Object? optional = null,
    Object? anchor = null,
  }) {
    return _then(
      _$IngredientViewImpl(
        slug: null == slug
            ? _value.slug
            : slug // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        quantity: null == quantity
            ? _value.quantity
            : quantity // ignore: cast_nullable_to_non_nullable
                  as QuantityView,
        preparation: freezed == preparation
            ? _value.preparation
            : preparation // ignore: cast_nullable_to_non_nullable
                  as String?,
        optional: null == optional
            ? _value.optional
            : optional // ignore: cast_nullable_to_non_nullable
                  as bool,
        anchor: null == anchor
            ? _value.anchor
            : anchor // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc

class _$IngredientViewImpl implements _IngredientView {
  const _$IngredientViewImpl({
    required this.slug,
    required this.name,
    required this.quantity,
    this.preparation,
    this.optional = false,
    this.anchor = false,
  });

  @override
  final String slug;
  @override
  final String name;
  @override
  final QuantityView quantity;
  @override
  final String? preparation;
  @override
  @JsonKey()
  final bool optional;
  @override
  @JsonKey()
  final bool anchor;

  @override
  String toString() {
    return 'IngredientView(slug: $slug, name: $name, quantity: $quantity, preparation: $preparation, optional: $optional, anchor: $anchor)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$IngredientViewImpl &&
            (identical(other.slug, slug) || other.slug == slug) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.preparation, preparation) ||
                other.preparation == preparation) &&
            (identical(other.optional, optional) ||
                other.optional == optional) &&
            (identical(other.anchor, anchor) || other.anchor == anchor));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    slug,
    name,
    quantity,
    preparation,
    optional,
    anchor,
  );

  /// Create a copy of IngredientView
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$IngredientViewImplCopyWith<_$IngredientViewImpl> get copyWith =>
      __$$IngredientViewImplCopyWithImpl<_$IngredientViewImpl>(
        this,
        _$identity,
      );
}

abstract class _IngredientView implements IngredientView {
  const factory _IngredientView({
    required final String slug,
    required final String name,
    required final QuantityView quantity,
    final String? preparation,
    final bool optional,
    final bool anchor,
  }) = _$IngredientViewImpl;

  @override
  String get slug;
  @override
  String get name;
  @override
  QuantityView get quantity;
  @override
  String? get preparation;
  @override
  bool get optional;
  @override
  bool get anchor;

  /// Create a copy of IngredientView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$IngredientViewImplCopyWith<_$IngredientViewImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
