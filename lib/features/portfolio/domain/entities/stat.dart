/// A headline number, e.g. `4+ Years of experience`.
class Stat {
  const Stat({
    required this.value,
    required this.suffix,
    required this.label,
  });

  final int value;
  final String suffix;
  final String label;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Stat &&
          other.value == value &&
          other.suffix == suffix &&
          other.label == label);

  @override
  int get hashCode => Object.hash(value, suffix, label);
}
