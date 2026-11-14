//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum ReportReason {
  @JsonValue(r'SPAM')
  SPAM(r'SPAM'),
  @JsonValue(r'INAPPROPRIATE')
  INAPPROPRIATE(r'INAPPROPRIATE'),
  @JsonValue(r'COPYRIGHT')
  COPYRIGHT(r'COPYRIGHT'),
  @JsonValue(r'OTHER')
  OTHER(r'OTHER');

  const ReportReason(this.value);

  final String value;

  @override
  String toString() => value;
}
