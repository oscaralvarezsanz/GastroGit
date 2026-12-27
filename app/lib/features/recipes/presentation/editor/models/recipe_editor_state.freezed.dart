// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_editor_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$PhotoUploadSlotState {
  PhotoUploadStatus get status => throw _privateConstructorUsedError;
  double? get progress => throw _privateConstructorUsedError;
  AppFailure? get errorFailure => throw _privateConstructorUsedError;
  bool get isPhotoLimitError => throw _privateConstructorUsedError;
  Uint8List? get lastSourceBytes => throw _privateConstructorUsedError;

  /// Create a copy of PhotoUploadSlotState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PhotoUploadSlotStateCopyWith<PhotoUploadSlotState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PhotoUploadSlotStateCopyWith<$Res> {
  factory $PhotoUploadSlotStateCopyWith(
    PhotoUploadSlotState value,
    $Res Function(PhotoUploadSlotState) then,
  ) = _$PhotoUploadSlotStateCopyWithImpl<$Res, PhotoUploadSlotState>;
  @useResult
  $Res call({
    PhotoUploadStatus status,
    double? progress,
    AppFailure? errorFailure,
    bool isPhotoLimitError,
    Uint8List? lastSourceBytes,
  });
}

/// @nodoc
class _$PhotoUploadSlotStateCopyWithImpl<
  $Res,
  $Val extends PhotoUploadSlotState
>
    implements $PhotoUploadSlotStateCopyWith<$Res> {
  _$PhotoUploadSlotStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PhotoUploadSlotState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? status = null,
    Object? progress = freezed,
    Object? errorFailure = freezed,
    Object? isPhotoLimitError = null,
    Object? lastSourceBytes = freezed,
  }) {
    return _then(
      _value.copyWith(
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as PhotoUploadStatus,
            progress: freezed == progress
                ? _value.progress
                : progress // ignore: cast_nullable_to_non_nullable
                      as double?,
            errorFailure: freezed == errorFailure
                ? _value.errorFailure
                : errorFailure // ignore: cast_nullable_to_non_nullable
                      as AppFailure?,
            isPhotoLimitError: null == isPhotoLimitError
                ? _value.isPhotoLimitError
                : isPhotoLimitError // ignore: cast_nullable_to_non_nullable
                      as bool,
            lastSourceBytes: freezed == lastSourceBytes
                ? _value.lastSourceBytes
                : lastSourceBytes // ignore: cast_nullable_to_non_nullable
                      as Uint8List?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$PhotoUploadSlotStateImplCopyWith<$Res>
    implements $PhotoUploadSlotStateCopyWith<$Res> {
  factory _$$PhotoUploadSlotStateImplCopyWith(
    _$PhotoUploadSlotStateImpl value,
    $Res Function(_$PhotoUploadSlotStateImpl) then,
  ) = __$$PhotoUploadSlotStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    PhotoUploadStatus status,
    double? progress,
    AppFailure? errorFailure,
    bool isPhotoLimitError,
    Uint8List? lastSourceBytes,
  });
}

/// @nodoc
class __$$PhotoUploadSlotStateImplCopyWithImpl<$Res>
    extends _$PhotoUploadSlotStateCopyWithImpl<$Res, _$PhotoUploadSlotStateImpl>
    implements _$$PhotoUploadSlotStateImplCopyWith<$Res> {
  __$$PhotoUploadSlotStateImplCopyWithImpl(
    _$PhotoUploadSlotStateImpl _value,
    $Res Function(_$PhotoUploadSlotStateImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of PhotoUploadSlotState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? status = null,
    Object? progress = freezed,
    Object? errorFailure = freezed,
    Object? isPhotoLimitError = null,
    Object? lastSourceBytes = freezed,
  }) {
    return _then(
      _$PhotoUploadSlotStateImpl(
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as PhotoUploadStatus,
        progress: freezed == progress
            ? _value.progress
            : progress // ignore: cast_nullable_to_non_nullable
                  as double?,
        errorFailure: freezed == errorFailure
            ? _value.errorFailure
            : errorFailure // ignore: cast_nullable_to_non_nullable
                  as AppFailure?,
        isPhotoLimitError: null == isPhotoLimitError
            ? _value.isPhotoLimitError
            : isPhotoLimitError // ignore: cast_nullable_to_non_nullable
                  as bool,
        lastSourceBytes: freezed == lastSourceBytes
            ? _value.lastSourceBytes
            : lastSourceBytes // ignore: cast_nullable_to_non_nullable
                  as Uint8List?,
      ),
    );
  }
}

/// @nodoc

class _$PhotoUploadSlotStateImpl extends _PhotoUploadSlotState {
  const _$PhotoUploadSlotStateImpl({
    this.status = PhotoUploadStatus.idle,
    this.progress,
    this.errorFailure,
    this.isPhotoLimitError = false,
    this.lastSourceBytes,
  }) : super._();

  @override
  @JsonKey()
  final PhotoUploadStatus status;
  @override
  final double? progress;
  @override
  final AppFailure? errorFailure;
  @override
  @JsonKey()
  final bool isPhotoLimitError;
  @override
  final Uint8List? lastSourceBytes;

  @override
  String toString() {
    return 'PhotoUploadSlotState(status: $status, progress: $progress, errorFailure: $errorFailure, isPhotoLimitError: $isPhotoLimitError, lastSourceBytes: $lastSourceBytes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PhotoUploadSlotStateImpl &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.progress, progress) ||
                other.progress == progress) &&
            (identical(other.errorFailure, errorFailure) ||
                other.errorFailure == errorFailure) &&
            (identical(other.isPhotoLimitError, isPhotoLimitError) ||
                other.isPhotoLimitError == isPhotoLimitError) &&
            const DeepCollectionEquality().equals(
              other.lastSourceBytes,
              lastSourceBytes,
            ));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    status,
    progress,
    errorFailure,
    isPhotoLimitError,
    const DeepCollectionEquality().hash(lastSourceBytes),
  );

  /// Create a copy of PhotoUploadSlotState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PhotoUploadSlotStateImplCopyWith<_$PhotoUploadSlotStateImpl>
  get copyWith =>
      __$$PhotoUploadSlotStateImplCopyWithImpl<_$PhotoUploadSlotStateImpl>(
        this,
        _$identity,
      );
}

abstract class _PhotoUploadSlotState extends PhotoUploadSlotState {
  const factory _PhotoUploadSlotState({
    final PhotoUploadStatus status,
    final double? progress,
    final AppFailure? errorFailure,
    final bool isPhotoLimitError,
    final Uint8List? lastSourceBytes,
  }) = _$PhotoUploadSlotStateImpl;
  const _PhotoUploadSlotState._() : super._();

  @override
  PhotoUploadStatus get status;
  @override
  double? get progress;
  @override
  AppFailure? get errorFailure;
  @override
  bool get isPhotoLimitError;
  @override
  Uint8List? get lastSourceBytes;

  /// Create a copy of PhotoUploadSlotState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PhotoUploadSlotStateImplCopyWith<_$PhotoUploadSlotStateImpl>
  get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$RecipeEditorState {
  bool get isCreateMode => throw _privateConstructorUsedError;
  String get recipeName => throw _privateConstructorUsedError;
  String get recipeDescription => throw _privateConstructorUsedError;
  bool get isPublic => throw _privateConstructorUsedError;
  String get initialCommitMessage => throw _privateConstructorUsedError;
  String get whatChanged => throw _privateConstructorUsedError;
  String get tastingNote => throw _privateConstructorUsedError;
  RecipeSnapshotView? get baseSnapshot => throw _privateConstructorUsedError;
  RecipeSnapshotView get draftSnapshot => throw _privateConstructorUsedError;
  String? get expectedHeadCommitId => throw _privateConstructorUsedError;
  String get activeBranchName => throw _privateConstructorUsedError;
  PhotoUploadSlotState get coverUploadStatus =>
      throw _privateConstructorUsedError;
  Map<String, PhotoUploadSlotState> get stepUploadStatuses =>
      throw _privateConstructorUsedError;
  bool get isSubmitting => throw _privateConstructorUsedError;
  String? get errorMessage => throw _privateConstructorUsedError;
  bool get hasConflict => throw _privateConstructorUsedError;
  String? get conflictSuggestedBranch => throw _privateConstructorUsedError;

  /// Create a copy of RecipeEditorState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RecipeEditorStateCopyWith<RecipeEditorState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RecipeEditorStateCopyWith<$Res> {
  factory $RecipeEditorStateCopyWith(
    RecipeEditorState value,
    $Res Function(RecipeEditorState) then,
  ) = _$RecipeEditorStateCopyWithImpl<$Res, RecipeEditorState>;
  @useResult
  $Res call({
    bool isCreateMode,
    String recipeName,
    String recipeDescription,
    bool isPublic,
    String initialCommitMessage,
    String whatChanged,
    String tastingNote,
    RecipeSnapshotView? baseSnapshot,
    RecipeSnapshotView draftSnapshot,
    String? expectedHeadCommitId,
    String activeBranchName,
    PhotoUploadSlotState coverUploadStatus,
    Map<String, PhotoUploadSlotState> stepUploadStatuses,
    bool isSubmitting,
    String? errorMessage,
    bool hasConflict,
    String? conflictSuggestedBranch,
  });

  $RecipeSnapshotViewCopyWith<$Res>? get baseSnapshot;
  $RecipeSnapshotViewCopyWith<$Res> get draftSnapshot;
  $PhotoUploadSlotStateCopyWith<$Res> get coverUploadStatus;
}

/// @nodoc
class _$RecipeEditorStateCopyWithImpl<$Res, $Val extends RecipeEditorState>
    implements $RecipeEditorStateCopyWith<$Res> {
  _$RecipeEditorStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RecipeEditorState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isCreateMode = null,
    Object? recipeName = null,
    Object? recipeDescription = null,
    Object? isPublic = null,
    Object? initialCommitMessage = null,
    Object? whatChanged = null,
    Object? tastingNote = null,
    Object? baseSnapshot = freezed,
    Object? draftSnapshot = null,
    Object? expectedHeadCommitId = freezed,
    Object? activeBranchName = null,
    Object? coverUploadStatus = null,
    Object? stepUploadStatuses = null,
    Object? isSubmitting = null,
    Object? errorMessage = freezed,
    Object? hasConflict = null,
    Object? conflictSuggestedBranch = freezed,
  }) {
    return _then(
      _value.copyWith(
            isCreateMode: null == isCreateMode
                ? _value.isCreateMode
                : isCreateMode // ignore: cast_nullable_to_non_nullable
                      as bool,
            recipeName: null == recipeName
                ? _value.recipeName
                : recipeName // ignore: cast_nullable_to_non_nullable
                      as String,
            recipeDescription: null == recipeDescription
                ? _value.recipeDescription
                : recipeDescription // ignore: cast_nullable_to_non_nullable
                      as String,
            isPublic: null == isPublic
                ? _value.isPublic
                : isPublic // ignore: cast_nullable_to_non_nullable
                      as bool,
            initialCommitMessage: null == initialCommitMessage
                ? _value.initialCommitMessage
                : initialCommitMessage // ignore: cast_nullable_to_non_nullable
                      as String,
            whatChanged: null == whatChanged
                ? _value.whatChanged
                : whatChanged // ignore: cast_nullable_to_non_nullable
                      as String,
            tastingNote: null == tastingNote
                ? _value.tastingNote
                : tastingNote // ignore: cast_nullable_to_non_nullable
                      as String,
            baseSnapshot: freezed == baseSnapshot
                ? _value.baseSnapshot
                : baseSnapshot // ignore: cast_nullable_to_non_nullable
                      as RecipeSnapshotView?,
            draftSnapshot: null == draftSnapshot
                ? _value.draftSnapshot
                : draftSnapshot // ignore: cast_nullable_to_non_nullable
                      as RecipeSnapshotView,
            expectedHeadCommitId: freezed == expectedHeadCommitId
                ? _value.expectedHeadCommitId
                : expectedHeadCommitId // ignore: cast_nullable_to_non_nullable
                      as String?,
            activeBranchName: null == activeBranchName
                ? _value.activeBranchName
                : activeBranchName // ignore: cast_nullable_to_non_nullable
                      as String,
            coverUploadStatus: null == coverUploadStatus
                ? _value.coverUploadStatus
                : coverUploadStatus // ignore: cast_nullable_to_non_nullable
                      as PhotoUploadSlotState,
            stepUploadStatuses: null == stepUploadStatuses
                ? _value.stepUploadStatuses
                : stepUploadStatuses // ignore: cast_nullable_to_non_nullable
                      as Map<String, PhotoUploadSlotState>,
            isSubmitting: null == isSubmitting
                ? _value.isSubmitting
                : isSubmitting // ignore: cast_nullable_to_non_nullable
                      as bool,
            errorMessage: freezed == errorMessage
                ? _value.errorMessage
                : errorMessage // ignore: cast_nullable_to_non_nullable
                      as String?,
            hasConflict: null == hasConflict
                ? _value.hasConflict
                : hasConflict // ignore: cast_nullable_to_non_nullable
                      as bool,
            conflictSuggestedBranch: freezed == conflictSuggestedBranch
                ? _value.conflictSuggestedBranch
                : conflictSuggestedBranch // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }

  /// Create a copy of RecipeEditorState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $RecipeSnapshotViewCopyWith<$Res>? get baseSnapshot {
    if (_value.baseSnapshot == null) {
      return null;
    }

    return $RecipeSnapshotViewCopyWith<$Res>(_value.baseSnapshot!, (value) {
      return _then(_value.copyWith(baseSnapshot: value) as $Val);
    });
  }

  /// Create a copy of RecipeEditorState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $RecipeSnapshotViewCopyWith<$Res> get draftSnapshot {
    return $RecipeSnapshotViewCopyWith<$Res>(_value.draftSnapshot, (value) {
      return _then(_value.copyWith(draftSnapshot: value) as $Val);
    });
  }

  /// Create a copy of RecipeEditorState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PhotoUploadSlotStateCopyWith<$Res> get coverUploadStatus {
    return $PhotoUploadSlotStateCopyWith<$Res>(_value.coverUploadStatus, (
      value,
    ) {
      return _then(_value.copyWith(coverUploadStatus: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$RecipeEditorStateImplCopyWith<$Res>
    implements $RecipeEditorStateCopyWith<$Res> {
  factory _$$RecipeEditorStateImplCopyWith(
    _$RecipeEditorStateImpl value,
    $Res Function(_$RecipeEditorStateImpl) then,
  ) = __$$RecipeEditorStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    bool isCreateMode,
    String recipeName,
    String recipeDescription,
    bool isPublic,
    String initialCommitMessage,
    String whatChanged,
    String tastingNote,
    RecipeSnapshotView? baseSnapshot,
    RecipeSnapshotView draftSnapshot,
    String? expectedHeadCommitId,
    String activeBranchName,
    PhotoUploadSlotState coverUploadStatus,
    Map<String, PhotoUploadSlotState> stepUploadStatuses,
    bool isSubmitting,
    String? errorMessage,
    bool hasConflict,
    String? conflictSuggestedBranch,
  });

  @override
  $RecipeSnapshotViewCopyWith<$Res>? get baseSnapshot;
  @override
  $RecipeSnapshotViewCopyWith<$Res> get draftSnapshot;
  @override
  $PhotoUploadSlotStateCopyWith<$Res> get coverUploadStatus;
}

/// @nodoc
class __$$RecipeEditorStateImplCopyWithImpl<$Res>
    extends _$RecipeEditorStateCopyWithImpl<$Res, _$RecipeEditorStateImpl>
    implements _$$RecipeEditorStateImplCopyWith<$Res> {
  __$$RecipeEditorStateImplCopyWithImpl(
    _$RecipeEditorStateImpl _value,
    $Res Function(_$RecipeEditorStateImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecipeEditorState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isCreateMode = null,
    Object? recipeName = null,
    Object? recipeDescription = null,
    Object? isPublic = null,
    Object? initialCommitMessage = null,
    Object? whatChanged = null,
    Object? tastingNote = null,
    Object? baseSnapshot = freezed,
    Object? draftSnapshot = null,
    Object? expectedHeadCommitId = freezed,
    Object? activeBranchName = null,
    Object? coverUploadStatus = null,
    Object? stepUploadStatuses = null,
    Object? isSubmitting = null,
    Object? errorMessage = freezed,
    Object? hasConflict = null,
    Object? conflictSuggestedBranch = freezed,
  }) {
    return _then(
      _$RecipeEditorStateImpl(
        isCreateMode: null == isCreateMode
            ? _value.isCreateMode
            : isCreateMode // ignore: cast_nullable_to_non_nullable
                  as bool,
        recipeName: null == recipeName
            ? _value.recipeName
            : recipeName // ignore: cast_nullable_to_non_nullable
                  as String,
        recipeDescription: null == recipeDescription
            ? _value.recipeDescription
            : recipeDescription // ignore: cast_nullable_to_non_nullable
                  as String,
        isPublic: null == isPublic
            ? _value.isPublic
            : isPublic // ignore: cast_nullable_to_non_nullable
                  as bool,
        initialCommitMessage: null == initialCommitMessage
            ? _value.initialCommitMessage
            : initialCommitMessage // ignore: cast_nullable_to_non_nullable
                  as String,
        whatChanged: null == whatChanged
            ? _value.whatChanged
            : whatChanged // ignore: cast_nullable_to_non_nullable
                  as String,
        tastingNote: null == tastingNote
            ? _value.tastingNote
            : tastingNote // ignore: cast_nullable_to_non_nullable
                  as String,
        baseSnapshot: freezed == baseSnapshot
            ? _value.baseSnapshot
            : baseSnapshot // ignore: cast_nullable_to_non_nullable
                  as RecipeSnapshotView?,
        draftSnapshot: null == draftSnapshot
            ? _value.draftSnapshot
            : draftSnapshot // ignore: cast_nullable_to_non_nullable
                  as RecipeSnapshotView,
        expectedHeadCommitId: freezed == expectedHeadCommitId
            ? _value.expectedHeadCommitId
            : expectedHeadCommitId // ignore: cast_nullable_to_non_nullable
                  as String?,
        activeBranchName: null == activeBranchName
            ? _value.activeBranchName
            : activeBranchName // ignore: cast_nullable_to_non_nullable
                  as String,
        coverUploadStatus: null == coverUploadStatus
            ? _value.coverUploadStatus
            : coverUploadStatus // ignore: cast_nullable_to_non_nullable
                  as PhotoUploadSlotState,
        stepUploadStatuses: null == stepUploadStatuses
            ? _value._stepUploadStatuses
            : stepUploadStatuses // ignore: cast_nullable_to_non_nullable
                  as Map<String, PhotoUploadSlotState>,
        isSubmitting: null == isSubmitting
            ? _value.isSubmitting
            : isSubmitting // ignore: cast_nullable_to_non_nullable
                  as bool,
        errorMessage: freezed == errorMessage
            ? _value.errorMessage
            : errorMessage // ignore: cast_nullable_to_non_nullable
                  as String?,
        hasConflict: null == hasConflict
            ? _value.hasConflict
            : hasConflict // ignore: cast_nullable_to_non_nullable
                  as bool,
        conflictSuggestedBranch: freezed == conflictSuggestedBranch
            ? _value.conflictSuggestedBranch
            : conflictSuggestedBranch // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$RecipeEditorStateImpl extends _RecipeEditorState {
  const _$RecipeEditorStateImpl({
    required this.isCreateMode,
    this.recipeName = '',
    this.recipeDescription = '',
    this.isPublic = true,
    this.initialCommitMessage = 'Initial recipe',
    this.whatChanged = '',
    this.tastingNote = '',
    this.baseSnapshot,
    required this.draftSnapshot,
    this.expectedHeadCommitId,
    this.activeBranchName = 'main',
    this.coverUploadStatus = const PhotoUploadSlotState(),
    final Map<String, PhotoUploadSlotState> stepUploadStatuses =
        const <String, PhotoUploadSlotState>{},
    this.isSubmitting = false,
    this.errorMessage,
    this.hasConflict = false,
    this.conflictSuggestedBranch,
  }) : _stepUploadStatuses = stepUploadStatuses,
       super._();

  @override
  final bool isCreateMode;
  @override
  @JsonKey()
  final String recipeName;
  @override
  @JsonKey()
  final String recipeDescription;
  @override
  @JsonKey()
  final bool isPublic;
  @override
  @JsonKey()
  final String initialCommitMessage;
  @override
  @JsonKey()
  final String whatChanged;
  @override
  @JsonKey()
  final String tastingNote;
  @override
  final RecipeSnapshotView? baseSnapshot;
  @override
  final RecipeSnapshotView draftSnapshot;
  @override
  final String? expectedHeadCommitId;
  @override
  @JsonKey()
  final String activeBranchName;
  @override
  @JsonKey()
  final PhotoUploadSlotState coverUploadStatus;
  final Map<String, PhotoUploadSlotState> _stepUploadStatuses;
  @override
  @JsonKey()
  Map<String, PhotoUploadSlotState> get stepUploadStatuses {
    if (_stepUploadStatuses is EqualUnmodifiableMapView)
      return _stepUploadStatuses;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_stepUploadStatuses);
  }

  @override
  @JsonKey()
  final bool isSubmitting;
  @override
  final String? errorMessage;
  @override
  @JsonKey()
  final bool hasConflict;
  @override
  final String? conflictSuggestedBranch;

  @override
  String toString() {
    return 'RecipeEditorState(isCreateMode: $isCreateMode, recipeName: $recipeName, recipeDescription: $recipeDescription, isPublic: $isPublic, initialCommitMessage: $initialCommitMessage, whatChanged: $whatChanged, tastingNote: $tastingNote, baseSnapshot: $baseSnapshot, draftSnapshot: $draftSnapshot, expectedHeadCommitId: $expectedHeadCommitId, activeBranchName: $activeBranchName, coverUploadStatus: $coverUploadStatus, stepUploadStatuses: $stepUploadStatuses, isSubmitting: $isSubmitting, errorMessage: $errorMessage, hasConflict: $hasConflict, conflictSuggestedBranch: $conflictSuggestedBranch)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RecipeEditorStateImpl &&
            (identical(other.isCreateMode, isCreateMode) ||
                other.isCreateMode == isCreateMode) &&
            (identical(other.recipeName, recipeName) ||
                other.recipeName == recipeName) &&
            (identical(other.recipeDescription, recipeDescription) ||
                other.recipeDescription == recipeDescription) &&
            (identical(other.isPublic, isPublic) ||
                other.isPublic == isPublic) &&
            (identical(other.initialCommitMessage, initialCommitMessage) ||
                other.initialCommitMessage == initialCommitMessage) &&
            (identical(other.whatChanged, whatChanged) ||
                other.whatChanged == whatChanged) &&
            (identical(other.tastingNote, tastingNote) ||
                other.tastingNote == tastingNote) &&
            (identical(other.baseSnapshot, baseSnapshot) ||
                other.baseSnapshot == baseSnapshot) &&
            (identical(other.draftSnapshot, draftSnapshot) ||
                other.draftSnapshot == draftSnapshot) &&
            (identical(other.expectedHeadCommitId, expectedHeadCommitId) ||
                other.expectedHeadCommitId == expectedHeadCommitId) &&
            (identical(other.activeBranchName, activeBranchName) ||
                other.activeBranchName == activeBranchName) &&
            (identical(other.coverUploadStatus, coverUploadStatus) ||
                other.coverUploadStatus == coverUploadStatus) &&
            const DeepCollectionEquality().equals(
              other._stepUploadStatuses,
              _stepUploadStatuses,
            ) &&
            (identical(other.isSubmitting, isSubmitting) ||
                other.isSubmitting == isSubmitting) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.hasConflict, hasConflict) ||
                other.hasConflict == hasConflict) &&
            (identical(
                  other.conflictSuggestedBranch,
                  conflictSuggestedBranch,
                ) ||
                other.conflictSuggestedBranch == conflictSuggestedBranch));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    isCreateMode,
    recipeName,
    recipeDescription,
    isPublic,
    initialCommitMessage,
    whatChanged,
    tastingNote,
    baseSnapshot,
    draftSnapshot,
    expectedHeadCommitId,
    activeBranchName,
    coverUploadStatus,
    const DeepCollectionEquality().hash(_stepUploadStatuses),
    isSubmitting,
    errorMessage,
    hasConflict,
    conflictSuggestedBranch,
  );

  /// Create a copy of RecipeEditorState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RecipeEditorStateImplCopyWith<_$RecipeEditorStateImpl> get copyWith =>
      __$$RecipeEditorStateImplCopyWithImpl<_$RecipeEditorStateImpl>(
        this,
        _$identity,
      );
}

abstract class _RecipeEditorState extends RecipeEditorState {
  const factory _RecipeEditorState({
    required final bool isCreateMode,
    final String recipeName,
    final String recipeDescription,
    final bool isPublic,
    final String initialCommitMessage,
    final String whatChanged,
    final String tastingNote,
    final RecipeSnapshotView? baseSnapshot,
    required final RecipeSnapshotView draftSnapshot,
    final String? expectedHeadCommitId,
    final String activeBranchName,
    final PhotoUploadSlotState coverUploadStatus,
    final Map<String, PhotoUploadSlotState> stepUploadStatuses,
    final bool isSubmitting,
    final String? errorMessage,
    final bool hasConflict,
    final String? conflictSuggestedBranch,
  }) = _$RecipeEditorStateImpl;
  const _RecipeEditorState._() : super._();

  @override
  bool get isCreateMode;
  @override
  String get recipeName;
  @override
  String get recipeDescription;
  @override
  bool get isPublic;
  @override
  String get initialCommitMessage;
  @override
  String get whatChanged;
  @override
  String get tastingNote;
  @override
  RecipeSnapshotView? get baseSnapshot;
  @override
  RecipeSnapshotView get draftSnapshot;
  @override
  String? get expectedHeadCommitId;
  @override
  String get activeBranchName;
  @override
  PhotoUploadSlotState get coverUploadStatus;
  @override
  Map<String, PhotoUploadSlotState> get stepUploadStatuses;
  @override
  bool get isSubmitting;
  @override
  String? get errorMessage;
  @override
  bool get hasConflict;
  @override
  String? get conflictSuggestedBranch;

  /// Create a copy of RecipeEditorState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RecipeEditorStateImplCopyWith<_$RecipeEditorStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
