/// Motion vocabulary. Sections and widgets pick from this list instead of
/// inventing one-off durations, which keeps the whole page feeling like one
/// piece of choreography.
abstract final class AppDurations {
  static const Duration instant = Duration(milliseconds: 120);
  static const Duration fast = Duration(milliseconds: 220);
  static const Duration medium = Duration(milliseconds: 420);
  static const Duration slow = Duration(milliseconds: 700);
  static const Duration reveal = Duration(milliseconds: 650);
  static const Duration counter = Duration(milliseconds: 1600);
  static const Duration typewriterChar = Duration(milliseconds: 55);
  static const Duration typewriterHold = Duration(milliseconds: 1400);
  static const Duration scrollTo = Duration(milliseconds: 850);

  /// Long, continuously looping ambience (aurora drift, orbit rings).
  static const Duration ambientLoop = Duration(seconds: 24);
  static const Duration orbitLoop = Duration(seconds: 12);
  static const Duration marqueeLoop = Duration(seconds: 32);

  /// Stagger step between siblings in a revealed group.
  static const Duration stagger = Duration(milliseconds: 90);
}
