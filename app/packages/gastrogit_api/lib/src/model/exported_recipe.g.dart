// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exported_recipe.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExportedRecipeCWProxy {
  ExportedRecipe id(String id);

  ExportedRecipe name(String name);

  ExportedRecipe slug(String slug);

  ExportedRecipe description(String? description);

  ExportedRecipe visibility(String visibility);

  ExportedRecipe createdAt(DateTime createdAt);

  ExportedRecipe branches(List<ExportedBranch> branches);

  ExportedRecipe commits(List<ExportedCommit> commits);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExportedRecipe(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExportedRecipe(...).copyWith(id: 12, name: "My name")
  /// ````
  ExportedRecipe call({
    String id,
    String name,
    String slug,
    String? description,
    String visibility,
    DateTime createdAt,
    List<ExportedBranch> branches,
    List<ExportedCommit> commits,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExportedRecipe.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExportedRecipe.copyWith.fieldName(...)`
class _$ExportedRecipeCWProxyImpl implements _$ExportedRecipeCWProxy {
  const _$ExportedRecipeCWProxyImpl(this._value);

  final ExportedRecipe _value;

  @override
  ExportedRecipe id(String id) => this(id: id);

  @override
  ExportedRecipe name(String name) => this(name: name);

  @override
  ExportedRecipe slug(String slug) => this(slug: slug);

  @override
  ExportedRecipe description(String? description) =>
      this(description: description);

  @override
  ExportedRecipe visibility(String visibility) => this(visibility: visibility);

  @override
  ExportedRecipe createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  ExportedRecipe branches(List<ExportedBranch> branches) =>
      this(branches: branches);

  @override
  ExportedRecipe commits(List<ExportedCommit> commits) =>
      this(commits: commits);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExportedRecipe(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExportedRecipe(...).copyWith(id: 12, name: "My name")
  /// ````
  ExportedRecipe call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? slug = const $CopyWithPlaceholder(),
    Object? description = const $CopyWithPlaceholder(),
    Object? visibility = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? branches = const $CopyWithPlaceholder(),
    Object? commits = const $CopyWithPlaceholder(),
  }) {
    return ExportedRecipe(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      slug: slug == const $CopyWithPlaceholder()
          ? _value.slug
          // ignore: cast_nullable_to_non_nullable
          : slug as String,
      description: description == const $CopyWithPlaceholder()
          ? _value.description
          // ignore: cast_nullable_to_non_nullable
          : description as String?,
      visibility: visibility == const $CopyWithPlaceholder()
          ? _value.visibility
          // ignore: cast_nullable_to_non_nullable
          : visibility as String,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      branches: branches == const $CopyWithPlaceholder()
          ? _value.branches
          // ignore: cast_nullable_to_non_nullable
          : branches as List<ExportedBranch>,
      commits: commits == const $CopyWithPlaceholder()
          ? _value.commits
          // ignore: cast_nullable_to_non_nullable
          : commits as List<ExportedCommit>,
    );
  }
}

extension $ExportedRecipeCopyWith on ExportedRecipe {
  /// Returns a callable class that can be used as follows: `instanceOfExportedRecipe.copyWith(...)` or like so:`instanceOfExportedRecipe.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExportedRecipeCWProxy get copyWith => _$ExportedRecipeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExportedRecipe _$ExportedRecipeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ExportedRecipe', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'name',
          'slug',
          'visibility',
          'createdAt',
          'branches',
          'commits',
        ],
      );
      final val = ExportedRecipe(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        slug: $checkedConvert('slug', (v) => v as String),
        description: $checkedConvert('description', (v) => v as String?),
        visibility: $checkedConvert('visibility', (v) => v as String),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
        branches: $checkedConvert(
          'branches',
          (v) => (v as List<dynamic>)
              .map((e) => ExportedBranch.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        commits: $checkedConvert(
          'commits',
          (v) => (v as List<dynamic>)
              .map((e) => ExportedCommit.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ExportedRecipeToJson(ExportedRecipe instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
      'description': ?instance.description,
      'visibility': instance.visibility,
      'createdAt': instance.createdAt.toIso8601String(),
      'branches': instance.branches.map((e) => e.toJson()).toList(),
      'commits': instance.commits.map((e) => e.toJson()).toList(),
    };
