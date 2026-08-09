/// A course or certification.
class Credential {
  const Credential({
    required this.title,
    required this.issuer,
    required this.period,
    required this.note,
  });

  final String title;
  final String issuer;
  final String period;

  /// Optional extra line, e.g. a specialisation. Empty when unused.
  final String note;
}
