// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_snapshot_view.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$RecipeSnapshotView {
  List<IngredientView> get ingredients => throw _privateConstructorUsedError;
  List<StepView> get steps => throw _privateConstructorUsedError;
  CookingMetadataView get metadata => throw _privateConstructorUsedError;
  MediaRefView? get coverPhoto => throw _privateConstructorUsedError;

  /// Create a copy of RecipeSnapshotView
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RecipeSnapshotViewCopyWith<RecipeSnapshotView> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RecipeSnapshotViewCopyWith<$Res> {
  factory $RecipeSnapshotViewCopyWith(
    RecipeSnapshotView value,
    $Res Function(RecipeSnapshotView) then,
  ) = _$RecipeSnapshotViewCopyWithImpl<$Res, RecipeSnapshotView>;
  @useResult
  $Res call({
    List<IngredientView> ingredients,
    List<StepView> steps,
    CookingMetadataView metadata,
    MediaRefView? coverPhoto,
  });

  $CookingMetadataViewCopyWith<$Res> get metadata;
  $MediaRefViewCopyWith<$Res>? get coverPhoto;
}

/// @nodoc
class _$RecipeSnapshotViewCopyWithImpl<$Res, $Val extends RecipeSnapshotView>
    implements $RecipeSnapshotViewCopyWith<$Res> {
  _$RecipeSnapshotViewCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RecipeSnapshotView
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? ingredients = null,
    Object? steps = null,
    Object? metadata = null,
    Object? coverPhoto = freezed,
  }) {
    return _then(
      _value.copyWith(
            ingredients: null == ingredients
                ? _value.ingredients
                : ingredients // ignore: cast_nullable_to_non_nullable
                      as List<IngredientView>,
            steps: null == steps
                ? _value.steps
                : steps // ignore: cast_nullable_to_non_nullable
                      as List<StepView>,
            metadata: null == metadata
                ? _value.metadata
                : metadata // ignore: cast_nullable_to_non_nullable
                      as CookingMetadataView,
            coverPhoto: freezed == coverPhoto
                ? _value.coverPhoto
                : coverPhoto // ignore: cast_nullable_to_non_nullable
                      as MediaRefView?,
          )
          as $Val,
    );
  }

  /// Create a copy of RecipeSnapshotView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CookingMetadataViewCopyWith<$Res> get metadata {
    return $CookingMetadataViewCopyWith<$Res>(_value.metadata, (value) {
      return _then(_value.copyWith(metadata: value) as $Val);
    });
  }

  /// Create a copy of RecipeSnapshotView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $MediaRefViewCopyWith<$Res>? get coverPhoto {
    if (_value.coverPhoto == null) {
      return null;
    }

    return $MediaRefViewCopyWith<$Res>(_value.coverPhoto!, (value) {
      return _then(_value.copyWith(coverPhoto: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$RecipeSnapshotViewImplCopyWith<$Res>
    implements $RecipeSnapshotViewCopyWith<$Res> {
  factory _$$RecipeSnapshotViewImplCopyWith(
    _$RecipeSnapshotViewImpl value,
    $Res Function(_$RecipeSnapshotViewImpl) then,
  ) = __$$RecipeSnapshotViewImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    List<IngredientView> ingredients,
    List<StepView> steps,
    CookingMetadataView metadata,
    MediaRefView? coverPhoto,
  });

  @override
  $CookingMetadataViewCopyWith<$Res> get metadata;
  @override
  $MediaRefViewCopyWith<$Res>? get coverPhoto;
}

/// @nodoc
class __$$RecipeSnapshotViewImplCopyWithImpl<$Res>
    extends _$RecipeSnapshotViewCopyWithImpl<$Res, _$RecipeSnapshotViewImpl>
    implements _$$RecipeSnapshotViewImplCopyWith<$Res> {
  __$$RecipeSnapshotViewImplCopyWithImpl(
    _$RecipeSnapshotViewImpl _value,
    $Res Function(_$RecipeSnapshotViewImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecipeSnapshotView
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? ingredients = null,
    Object? steps = null,
    Object? metadata = null,
    Object? coverPhoto = freezed,
  }) {
    return _then(
      _$RecipeSnapshotViewImpl(
        ingredients: null == ingredients
            ? _value._ingredients
            : ingredients // ignore: cast_nullable_to_non_nullable
                  as List<IngredientView>,
        steps: null == steps
            ? _value._steps
            : steps // ignore: cast_nullable_to_non_nullable
                  as List<StepView>,
        metadata: null == metadata
            ? _value.metadata
            : metadata // ignore: cast_nullable_to_non_nullable
                  as CookingMetadataView,
        coverPhoto: freezed == coverPhoto
            ? _value.coverPhoto
            : coverPhoto // ignore: cast_nullable_to_non_nullable
                  as MediaRefView?,
      ),
    );
  }
}

/// @nodoc

class _$RecipeSnapshotViewImpl implements _RecipeSnapshotView {
  const _$RecipeSnapshotViewImpl({
    required final List<IngredientView> ingredients,
    required final List<StepView> steps,
    required this.metadata,
    this.coverPhoto,
  }) : _ingredients = ingredients,
       _steps = steps;

  final List<IngredientView> _ingredients;
  @override
  List<IngredientView> get ingredients {
    if (_ingredients is EqualUnmodifiableListView) return _ingredients;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_ingredients);
  }

  final List<StepView> _steps;
  @override
  List<StepView> get steps {
    if (_steps is EqualUnmodifiableListView) return _steps;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_steps);
  }

  @override
  final CookingMetadataView metadata;
  @override
  final MediaRefView? coverPhoto;

  @override
  String toString() {
    return 'RecipeSnapshotView(ingredients: $ingredients, steps: $steps, metadata: $metadata, coverPhoto: $coverPhoto)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RecipeSnapshotViewImpl &&
            const DeepCollectionEquality().equals(
              other._ingredients,
              _ingredients,
            ) &&
            const DeepCollectionEquality().equals(other._steps, _steps) &&
            (identical(other.metadata, metadata) ||
                other.metadata == metadata) &&
            (identical(other.coverPhoto, coverPhoto) ||
                other.coverPhoto == coverPhoto));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    const DeepCollectionEquality().hash(_ingredients),
    const DeepCollectionEquality().hash(_steps),
    metadata,
    coverPhoto,
  );

  /// Create a copy of RecipeSnapshotView
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RecipeSnapshotViewImplCopyWith<_$RecipeSnapshotViewImpl> get copyWith =>
      __$$RecipeSnapshotViewImplCopyWithImpl<_$RecipeSnapshotViewImpl>(
        this,
        _$identity,
      );
}

abstract class _RecipeSnapshotView implements RecipeSnapshotView {
  const factory _RecipeSnapshotView({
    required final List<IngredientView> ingredients,
    required final List<StepView> steps,
    required final CookingMetadataView metadata,
    final MediaRefView? coverPhoto,
  }) = _$RecipeSnapshotViewImpl;

  @override
  List<IngredientView> get ingredients;
  @override
  List<StepView> get steps;
  @override
  CookingMetadataView get metadata;
  @override
  MediaRefView? get coverPhoto;

  /// Create a copy of RecipeSnapshotView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RecipeSnapshotViewImplCopyWith<_$RecipeSnapshotViewImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
