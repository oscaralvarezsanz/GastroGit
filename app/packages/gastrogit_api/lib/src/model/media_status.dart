//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum MediaStatus {
  @JsonValue(r'PENDING')
  PENDING(r'PENDING'),
  @JsonValue(r'READY')
  READY(r'READY'),
  @JsonValue(r'DELETED')
  DELETED(r'DELETED');

  const MediaStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
