/// One role in the work history.
class Experience {
  const Experience({
    required this.role,
    required this.company,
    required this.location,
    required this.period,
    required this.isCurrent,
    required this.highlights,
    required this.tech,
  });

  final String role;
  final String company;
  final String location;

  /// Pre-formatted, e.g. `Feb 2026 — Present`.
  final String period;
  final bool isCurrent;
  final List<String> highlights;
  final List<String> tech;
}
