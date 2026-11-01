// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'commit_graph_layout_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$GraphEdgeSegment {
  int get fromLane => throw _privateConstructorUsedError;
  int get toLane => throw _privateConstructorUsedError;
  int get colorIndex => throw _privateConstructorUsedError;
  bool get startsAtNode => throw _privateConstructorUsedError;
  bool get endsAtNode => throw _privateConstructorUsedError;

  /// Create a copy of GraphEdgeSegment
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $GraphEdgeSegmentCopyWith<GraphEdgeSegment> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GraphEdgeSegmentCopyWith<$Res> {
  factory $GraphEdgeSegmentCopyWith(
    GraphEdgeSegment value,
    $Res Function(GraphEdgeSegment) then,
  ) = _$GraphEdgeSegmentCopyWithImpl<$Res, GraphEdgeSegment>;
  @useResult
  $Res call({
    int fromLane,
    int toLane,
    int colorIndex,
    bool startsAtNode,
    bool endsAtNode,
  });
}

/// @nodoc
class _$GraphEdgeSegmentCopyWithImpl<$Res, $Val extends GraphEdgeSegment>
    implements $GraphEdgeSegmentCopyWith<$Res> {
  _$GraphEdgeSegmentCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of GraphEdgeSegment
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? fromLane = null,
    Object? toLane = null,
    Object? colorIndex = null,
    Object? startsAtNode = null,
    Object? endsAtNode = null,
  }) {
    return _then(
      _value.copyWith(
            fromLane: null == fromLane
                ? _value.fromLane
                : fromLane // ignore: cast_nullable_to_non_nullable
                      as int,
            toLane: null == toLane
                ? _value.toLane
                : toLane // ignore: cast_nullable_to_non_nullable
                      as int,
            colorIndex: null == colorIndex
                ? _value.colorIndex
                : colorIndex // ignore: cast_nullable_to_non_nullable
                      as int,
            startsAtNode: null == startsAtNode
                ? _value.startsAtNode
                : startsAtNode // ignore: cast_nullable_to_non_nullable
                      as bool,
            endsAtNode: null == endsAtNode
                ? _value.endsAtNode
                : endsAtNode // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$GraphEdgeSegmentImplCopyWith<$Res>
    implements $GraphEdgeSegmentCopyWith<$Res> {
  factory _$$GraphEdgeSegmentImplCopyWith(
    _$GraphEdgeSegmentImpl value,
    $Res Function(_$GraphEdgeSegmentImpl) then,
  ) = __$$GraphEdgeSegmentImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int fromLane,
    int toLane,
    int colorIndex,
    bool startsAtNode,
    bool endsAtNode,
  });
}

/// @nodoc
class __$$GraphEdgeSegmentImplCopyWithImpl<$Res>
    extends _$GraphEdgeSegmentCopyWithImpl<$Res, _$GraphEdgeSegmentImpl>
    implements _$$GraphEdgeSegmentImplCopyWith<$Res> {
  __$$GraphEdgeSegmentImplCopyWithImpl(
    _$GraphEdgeSegmentImpl _value,
    $Res Function(_$GraphEdgeSegmentImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of GraphEdgeSegment
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? fromLane = null,
    Object? toLane = null,
    Object? colorIndex = null,
    Object? startsAtNode = null,
    Object? endsAtNode = null,
  }) {
    return _then(
      _$GraphEdgeSegmentImpl(
        fromLane: null == fromLane
            ? _value.fromLane
            : fromLane // ignore: cast_nullable_to_non_nullable
                  as int,
        toLane: null == toLane
            ? _value.toLane
            : toLane // ignore: cast_nullable_to_non_nullable
                  as int,
        colorIndex: null == colorIndex
            ? _value.colorIndex
            : colorIndex // ignore: cast_nullable_to_non_nullable
                  as int,
        startsAtNode: null == startsAtNode
            ? _value.startsAtNode
            : startsAtNode // ignore: cast_nullable_to_non_nullable
                  as bool,
        endsAtNode: null == endsAtNode
            ? _value.endsAtNode
            : endsAtNode // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc

class _$GraphEdgeSegmentImpl extends _GraphEdgeSegment {
  const _$GraphEdgeSegmentImpl({
    required this.fromLane,
    required this.toLane,
    required this.colorIndex,
    required this.startsAtNode,
    required this.endsAtNode,
  }) : super._();

  @override
  final int fromLane;
  @override
  final int toLane;
  @override
  final int colorIndex;
  @override
  final bool startsAtNode;
  @override
  final bool endsAtNode;

  @override
  String toString() {
    return 'GraphEdgeSegment(fromLane: $fromLane, toLane: $toLane, colorIndex: $colorIndex, startsAtNode: $startsAtNode, endsAtNode: $endsAtNode)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GraphEdgeSegmentImpl &&
            (identical(other.fromLane, fromLane) ||
                other.fromLane == fromLane) &&
            (identical(other.toLane, toLane) || other.toLane == toLane) &&
            (identical(other.colorIndex, colorIndex) ||
                other.colorIndex == colorIndex) &&
            (identical(other.startsAtNode, startsAtNode) ||
                other.startsAtNode == startsAtNode) &&
            (identical(other.endsAtNode, endsAtNode) ||
                other.endsAtNode == endsAtNode));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    fromLane,
    toLane,
    colorIndex,
    startsAtNode,
    endsAtNode,
  );

  /// Create a copy of GraphEdgeSegment
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$GraphEdgeSegmentImplCopyWith<_$GraphEdgeSegmentImpl> get copyWith =>
      __$$GraphEdgeSegmentImplCopyWithImpl<_$GraphEdgeSegmentImpl>(
        this,
        _$identity,
      );
}

abstract class _GraphEdgeSegment extends GraphEdgeSegment {
  const factory _GraphEdgeSegment({
    required final int fromLane,
    required final int toLane,
    required final int colorIndex,
    required final bool startsAtNode,
    required final bool endsAtNode,
  }) = _$GraphEdgeSegmentImpl;
  const _GraphEdgeSegment._() : super._();

  @override
  int get fromLane;
  @override
  int get toLane;
  @override
  int get colorIndex;
  @override
  bool get startsAtNode;
  @override
  bool get endsAtNode;

  /// Create a copy of GraphEdgeSegment
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$GraphEdgeSegmentImplCopyWith<_$GraphEdgeSegmentImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$GraphRowLayout {
  String get commitId => throw _privateConstructorUsedError;
  int get nodeLane => throw _privateConstructorUsedError;
  int get nodeColorIndex => throw _privateConstructorUsedError;
  GraphNodeType get nodeType => throw _privateConstructorUsedError;
  List<GraphEdgeSegment> get passThroughEdges =>
      throw _privateConstructorUsedError;
  List<GraphEdgeSegment> get incomingEdges =>
      throw _privateConstructorUsedError;
  List<GraphEdgeSegment> get outgoingEdges =>
      throw _privateConstructorUsedError;
  int get maxActiveLanes => throw _privateConstructorUsedError;

  /// Create a copy of GraphRowLayout
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $GraphRowLayoutCopyWith<GraphRowLayout> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GraphRowLayoutCopyWith<$Res> {
  factory $GraphRowLayoutCopyWith(
    GraphRowLayout value,
    $Res Function(GraphRowLayout) then,
  ) = _$GraphRowLayoutCopyWithImpl<$Res, GraphRowLayout>;
  @useResult
  $Res call({
    String commitId,
    int nodeLane,
    int nodeColorIndex,
    GraphNodeType nodeType,
    List<GraphEdgeSegment> passThroughEdges,
    List<GraphEdgeSegment> incomingEdges,
    List<GraphEdgeSegment> outgoingEdges,
    int maxActiveLanes,
  });
}

/// @nodoc
class _$GraphRowLayoutCopyWithImpl<$Res, $Val extends GraphRowLayout>
    implements $GraphRowLayoutCopyWith<$Res> {
  _$GraphRowLayoutCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of GraphRowLayout
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? commitId = null,
    Object? nodeLane = null,
    Object? nodeColorIndex = null,
    Object? nodeType = null,
    Object? passThroughEdges = null,
    Object? incomingEdges = null,
    Object? outgoingEdges = null,
    Object? maxActiveLanes = null,
  }) {
    return _then(
      _value.copyWith(
            commitId: null == commitId
                ? _value.commitId
                : commitId // ignore: cast_nullable_to_non_nullable
                      as String,
            nodeLane: null == nodeLane
                ? _value.nodeLane
                : nodeLane // ignore: cast_nullable_to_non_nullable
                      as int,
            nodeColorIndex: null == nodeColorIndex
                ? _value.nodeColorIndex
                : nodeColorIndex // ignore: cast_nullable_to_non_nullable
                      as int,
            nodeType: null == nodeType
                ? _value.nodeType
                : nodeType // ignore: cast_nullable_to_non_nullable
                      as GraphNodeType,
            passThroughEdges: null == passThroughEdges
                ? _value.passThroughEdges
                : passThroughEdges // ignore: cast_nullable_to_non_nullable
                      as List<GraphEdgeSegment>,
            incomingEdges: null == incomingEdges
                ? _value.incomingEdges
                : incomingEdges // ignore: cast_nullable_to_non_nullable
                      as List<GraphEdgeSegment>,
            outgoingEdges: null == outgoingEdges
                ? _value.outgoingEdges
                : outgoingEdges // ignore: cast_nullable_to_non_nullable
                      as List<GraphEdgeSegment>,
            maxActiveLanes: null == maxActiveLanes
                ? _value.maxActiveLanes
                : maxActiveLanes // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$GraphRowLayoutImplCopyWith<$Res>
    implements $GraphRowLayoutCopyWith<$Res> {
  factory _$$GraphRowLayoutImplCopyWith(
    _$GraphRowLayoutImpl value,
    $Res Function(_$GraphRowLayoutImpl) then,
  ) = __$$GraphRowLayoutImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String commitId,
    int nodeLane,
    int nodeColorIndex,
    GraphNodeType nodeType,
    List<GraphEdgeSegment> passThroughEdges,
    List<GraphEdgeSegment> incomingEdges,
    List<GraphEdgeSegment> outgoingEdges,
    int maxActiveLanes,
  });
}

/// @nodoc
class __$$GraphRowLayoutImplCopyWithImpl<$Res>
    extends _$GraphRowLayoutCopyWithImpl<$Res, _$GraphRowLayoutImpl>
    implements _$$GraphRowLayoutImplCopyWith<$Res> {
  __$$GraphRowLayoutImplCopyWithImpl(
    _$GraphRowLayoutImpl _value,
    $Res Function(_$GraphRowLayoutImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of GraphRowLayout
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? commitId = null,
    Object? nodeLane = null,
    Object? nodeColorIndex = null,
    Object? nodeType = null,
    Object? passThroughEdges = null,
    Object? incomingEdges = null,
    Object? outgoingEdges = null,
    Object? maxActiveLanes = null,
  }) {
    return _then(
      _$GraphRowLayoutImpl(
        commitId: null == commitId
            ? _value.commitId
            : commitId // ignore: cast_nullable_to_non_nullable
                  as String,
        nodeLane: null == nodeLane
            ? _value.nodeLane
            : nodeLane // ignore: cast_nullable_to_non_nullable
                  as int,
        nodeColorIndex: null == nodeColorIndex
            ? _value.nodeColorIndex
            : nodeColorIndex // ignore: cast_nullable_to_non_nullable
                  as int,
        nodeType: null == nodeType
            ? _value.nodeType
            : nodeType // ignore: cast_nullable_to_non_nullable
                  as GraphNodeType,
        passThroughEdges: null == passThroughEdges
            ? _value._passThroughEdges
            : passThroughEdges // ignore: cast_nullable_to_non_nullable
                  as List<GraphEdgeSegment>,
        incomingEdges: null == incomingEdges
            ? _value._incomingEdges
            : incomingEdges // ignore: cast_nullable_to_non_nullable
                  as List<GraphEdgeSegment>,
        outgoingEdges: null == outgoingEdges
            ? _value._outgoingEdges
            : outgoingEdges // ignore: cast_nullable_to_non_nullable
                  as List<GraphEdgeSegment>,
        maxActiveLanes: null == maxActiveLanes
            ? _value.maxActiveLanes
            : maxActiveLanes // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc

class _$GraphRowLayoutImpl implements _GraphRowLayout {
  const _$GraphRowLayoutImpl({
    required this.commitId,
    required this.nodeLane,
    required this.nodeColorIndex,
    required this.nodeType,
    final List<GraphEdgeSegment> passThroughEdges = const [],
    final List<GraphEdgeSegment> incomingEdges = const [],
    final List<GraphEdgeSegment> outgoingEdges = const [],
    this.maxActiveLanes = 1,
  }) : _passThroughEdges = passThroughEdges,
       _incomingEdges = incomingEdges,
       _outgoingEdges = outgoingEdges;

  @override
  final String commitId;
  @override
  final int nodeLane;
  @override
  final int nodeColorIndex;
  @override
  final GraphNodeType nodeType;
  final List<GraphEdgeSegment> _passThroughEdges;
  @override
  @JsonKey()
  List<GraphEdgeSegment> get passThroughEdges {
    if (_passThroughEdges is EqualUnmodifiableListView)
      return _passThroughEdges;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_passThroughEdges);
  }

  final List<GraphEdgeSegment> _incomingEdges;
  @override
  @JsonKey()
  List<GraphEdgeSegment> get incomingEdges {
    if (_incomingEdges is EqualUnmodifiableListView) return _incomingEdges;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_incomingEdges);
  }

  final List<GraphEdgeSegment> _outgoingEdges;
  @override
  @JsonKey()
  List<GraphEdgeSegment> get outgoingEdges {
    if (_outgoingEdges is EqualUnmodifiableListView) return _outgoingEdges;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_outgoingEdges);
  }

  @override
  @JsonKey()
  final int maxActiveLanes;

  @override
  String toString() {
    return 'GraphRowLayout(commitId: $commitId, nodeLane: $nodeLane, nodeColorIndex: $nodeColorIndex, nodeType: $nodeType, passThroughEdges: $passThroughEdges, incomingEdges: $incomingEdges, outgoingEdges: $outgoingEdges, maxActiveLanes: $maxActiveLanes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GraphRowLayoutImpl &&
            (identical(other.commitId, commitId) ||
                other.commitId == commitId) &&
            (identical(other.nodeLane, nodeLane) ||
                other.nodeLane == nodeLane) &&
            (identical(other.nodeColorIndex, nodeColorIndex) ||
                other.nodeColorIndex == nodeColorIndex) &&
            (identical(other.nodeType, nodeType) ||
                other.nodeType == nodeType) &&
            const DeepCollectionEquality().equals(
              other._passThroughEdges,
              _passThroughEdges,
            ) &&
            const DeepCollectionEquality().equals(
              other._incomingEdges,
              _incomingEdges,
            ) &&
            const DeepCollectionEquality().equals(
              other._outgoingEdges,
              _outgoingEdges,
            ) &&
            (identical(other.maxActiveLanes, maxActiveLanes) ||
                other.maxActiveLanes == maxActiveLanes));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    commitId,
    nodeLane,
    nodeColorIndex,
    nodeType,
    const DeepCollectionEquality().hash(_passThroughEdges),
    const DeepCollectionEquality().hash(_incomingEdges),
    const DeepCollectionEquality().hash(_outgoingEdges),
    maxActiveLanes,
  );

  /// Create a copy of GraphRowLayout
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$GraphRowLayoutImplCopyWith<_$GraphRowLayoutImpl> get copyWith =>
      __$$GraphRowLayoutImplCopyWithImpl<_$GraphRowLayoutImpl>(
        this,
        _$identity,
      );
}

abstract class _GraphRowLayout implements GraphRowLayout {
  const factory _GraphRowLayout({
    required final String commitId,
    required final int nodeLane,
    required final int nodeColorIndex,
    required final GraphNodeType nodeType,
    final List<GraphEdgeSegment> passThroughEdges,
    final List<GraphEdgeSegment> incomingEdges,
    final List<GraphEdgeSegment> outgoingEdges,
    final int maxActiveLanes,
  }) = _$GraphRowLayoutImpl;

  @override
  String get commitId;
  @override
  int get nodeLane;
  @override
  int get nodeColorIndex;
  @override
  GraphNodeType get nodeType;
  @override
  List<GraphEdgeSegment> get passThroughEdges;
  @override
  List<GraphEdgeSegment> get incomingEdges;
  @override
  List<GraphEdgeSegment> get outgoingEdges;
  @override
  int get maxActiveLanes;

  /// Create a copy of GraphRowLayout
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$GraphRowLayoutImplCopyWith<_$GraphRowLayoutImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$CommitSummaryItem {
  String get id => throw _privateConstructorUsedError;
  String get hash => throw _privateConstructorUsedError;
  String get message => throw _privateConstructorUsedError;
  String get headline => throw _privateConstructorUsedError;
  String? get tastingNote => throw _privateConstructorUsedError;
  String? get authorId => throw _privateConstructorUsedError;
  String? get authorHandle => throw _privateConstructorUsedError;
  String? get parentId => throw _privateConstructorUsedError;
  String? get mergeParentId => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  bool get isMerge => throw _privateConstructorUsedError;

  /// Create a copy of CommitSummaryItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CommitSummaryItemCopyWith<CommitSummaryItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CommitSummaryItemCopyWith<$Res> {
  factory $CommitSummaryItemCopyWith(
    CommitSummaryItem value,
    $Res Function(CommitSummaryItem) then,
  ) = _$CommitSummaryItemCopyWithImpl<$Res, CommitSummaryItem>;
  @useResult
  $Res call({
    String id,
    String hash,
    String message,
    String headline,
    String? tastingNote,
    String? authorId,
    String? authorHandle,
    String? parentId,
    String? mergeParentId,
    DateTime createdAt,
    bool isMerge,
  });
}

/// @nodoc
class _$CommitSummaryItemCopyWithImpl<$Res, $Val extends CommitSummaryItem>
    implements $CommitSummaryItemCopyWith<$Res> {
  _$CommitSummaryItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CommitSummaryItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? hash = null,
    Object? message = null,
    Object? headline = null,
    Object? tastingNote = freezed,
    Object? authorId = freezed,
    Object? authorHandle = freezed,
    Object? parentId = freezed,
    Object? mergeParentId = freezed,
    Object? createdAt = null,
    Object? isMerge = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            hash: null == hash
                ? _value.hash
                : hash // ignore: cast_nullable_to_non_nullable
                      as String,
            message: null == message
                ? _value.message
                : message // ignore: cast_nullable_to_non_nullable
                      as String,
            headline: null == headline
                ? _value.headline
                : headline // ignore: cast_nullable_to_non_nullable
                      as String,
            tastingNote: freezed == tastingNote
                ? _value.tastingNote
                : tastingNote // ignore: cast_nullable_to_non_nullable
                      as String?,
            authorId: freezed == authorId
                ? _value.authorId
                : authorId // ignore: cast_nullable_to_non_nullable
                      as String?,
            authorHandle: freezed == authorHandle
                ? _value.authorHandle
                : authorHandle // ignore: cast_nullable_to_non_nullable
                      as String?,
            parentId: freezed == parentId
                ? _value.parentId
                : parentId // ignore: cast_nullable_to_non_nullable
                      as String?,
            mergeParentId: freezed == mergeParentId
                ? _value.mergeParentId
                : mergeParentId // ignore: cast_nullable_to_non_nullable
                      as String?,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            isMerge: null == isMerge
                ? _value.isMerge
                : isMerge // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CommitSummaryItemImplCopyWith<$Res>
    implements $CommitSummaryItemCopyWith<$Res> {
  factory _$$CommitSummaryItemImplCopyWith(
    _$CommitSummaryItemImpl value,
    $Res Function(_$CommitSummaryItemImpl) then,
  ) = __$$CommitSummaryItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String hash,
    String message,
    String headline,
    String? tastingNote,
    String? authorId,
    String? authorHandle,
    String? parentId,
    String? mergeParentId,
    DateTime createdAt,
    bool isMerge,
  });
}

/// @nodoc
class __$$CommitSummaryItemImplCopyWithImpl<$Res>
    extends _$CommitSummaryItemCopyWithImpl<$Res, _$CommitSummaryItemImpl>
    implements _$$CommitSummaryItemImplCopyWith<$Res> {
  __$$CommitSummaryItemImplCopyWithImpl(
    _$CommitSummaryItemImpl _value,
    $Res Function(_$CommitSummaryItemImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CommitSummaryItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? hash = null,
    Object? message = null,
    Object? headline = null,
    Object? tastingNote = freezed,
    Object? authorId = freezed,
    Object? authorHandle = freezed,
    Object? parentId = freezed,
    Object? mergeParentId = freezed,
    Object? createdAt = null,
    Object? isMerge = null,
  }) {
    return _then(
      _$CommitSummaryItemImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        hash: null == hash
            ? _value.hash
            : hash // ignore: cast_nullable_to_non_nullable
                  as String,
        message: null == message
            ? _value.message
            : message // ignore: cast_nullable_to_non_nullable
                  as String,
        headline: null == headline
            ? _value.headline
            : headline // ignore: cast_nullable_to_non_nullable
                  as String,
        tastingNote: freezed == tastingNote
            ? _value.tastingNote
            : tastingNote // ignore: cast_nullable_to_non_nullable
                  as String?,
        authorId: freezed == authorId
            ? _value.authorId
            : authorId // ignore: cast_nullable_to_non_nullable
                  as String?,
        authorHandle: freezed == authorHandle
            ? _value.authorHandle
            : authorHandle // ignore: cast_nullable_to_non_nullable
                  as String?,
        parentId: freezed == parentId
            ? _value.parentId
            : parentId // ignore: cast_nullable_to_non_nullable
                  as String?,
        mergeParentId: freezed == mergeParentId
            ? _value.mergeParentId
            : mergeParentId // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        isMerge: null == isMerge
            ? _value.isMerge
            : isMerge // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc

class _$CommitSummaryItemImpl implements _CommitSummaryItem {
  const _$CommitSummaryItemImpl({
    required this.id,
    required this.hash,
    required this.message,
    required this.headline,
    this.tastingNote,
    this.authorId,
    this.authorHandle,
    this.parentId,
    this.mergeParentId,
    required this.createdAt,
    this.isMerge = false,
  });

  @override
  final String id;
  @override
  final String hash;
  @override
  final String message;
  @override
  final String headline;
  @override
  final String? tastingNote;
  @override
  final String? authorId;
  @override
  final String? authorHandle;
  @override
  final String? parentId;
  @override
  final String? mergeParentId;
  @override
  final DateTime createdAt;
  @override
  @JsonKey()
  final bool isMerge;

  @override
  String toString() {
    return 'CommitSummaryItem(id: $id, hash: $hash, message: $message, headline: $headline, tastingNote: $tastingNote, authorId: $authorId, authorHandle: $authorHandle, parentId: $parentId, mergeParentId: $mergeParentId, createdAt: $createdAt, isMerge: $isMerge)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CommitSummaryItemImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.hash, hash) || other.hash == hash) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.headline, headline) ||
                other.headline == headline) &&
            (identical(other.tastingNote, tastingNote) ||
                other.tastingNote == tastingNote) &&
            (identical(other.authorId, authorId) ||
                other.authorId == authorId) &&
            (identical(other.authorHandle, authorHandle) ||
                other.authorHandle == authorHandle) &&
            (identical(other.parentId, parentId) ||
                other.parentId == parentId) &&
            (identical(other.mergeParentId, mergeParentId) ||
                other.mergeParentId == mergeParentId) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.isMerge, isMerge) || other.isMerge == isMerge));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    hash,
    message,
    headline,
    tastingNote,
    authorId,
    authorHandle,
    parentId,
    mergeParentId,
    createdAt,
    isMerge,
  );

  /// Create a copy of CommitSummaryItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CommitSummaryItemImplCopyWith<_$CommitSummaryItemImpl> get copyWith =>
      __$$CommitSummaryItemImplCopyWithImpl<_$CommitSummaryItemImpl>(
        this,
        _$identity,
      );
}

abstract class _CommitSummaryItem implements CommitSummaryItem {
  const factory _CommitSummaryItem({
    required final String id,
    required final String hash,
    required final String message,
    required final String headline,
    final String? tastingNote,
    final String? authorId,
    final String? authorHandle,
    final String? parentId,
    final String? mergeParentId,
    required final DateTime createdAt,
    final bool isMerge,
  }) = _$CommitSummaryItemImpl;

  @override
  String get id;
  @override
  String get hash;
  @override
  String get message;
  @override
  String get headline;
  @override
  String? get tastingNote;
  @override
  String? get authorId;
  @override
  String? get authorHandle;
  @override
  String? get parentId;
  @override
  String? get mergeParentId;
  @override
  DateTime get createdAt;
  @override
  bool get isMerge;

  /// Create a copy of CommitSummaryItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CommitSummaryItemImplCopyWith<_$CommitSummaryItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
