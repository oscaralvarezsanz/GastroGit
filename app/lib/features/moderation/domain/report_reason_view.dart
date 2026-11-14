/// Domain enum for UGC recipe moderation report reasons (ADR-020 §3).
enum ReportReasonView {
  spam,
  inappropriate,
  copyright,
  other;

  /// Whether free-text details are mandatory for this reason.
  bool get requiresDetails => this == ReportReasonView.other;
}
