import 'package:athar_portfolio/core/error/exceptions.dart';

/// Typed, loud JSON reading for the data layer.
///
/// Every model parses through these helpers so a malformed field produces a
/// [ParsingException] naming the offending key instead of a `TypeError` from
/// deep inside a cast.
extension JsonMapReader on Map<String, dynamic> {
  String requireString(String key) {
    final value = this[key];
    if (value is! String || value.isEmpty) {
      throw ParsingException('Expected a non-empty string at "$key", got: $value');
    }
    return value;
  }

  String optionalString(String key, {String fallback = ''}) {
    final value = this[key];
    return value is String ? value : fallback;
  }

  int requireInt(String key) {
    final value = this[key];
    if (value is int) return value;
    if (value is num) return value.toInt();
    throw ParsingException('Expected an int at "$key", got: $value');
  }

  bool optionalBool(String key, {bool fallback = false}) {
    final value = this[key];
    return value is bool ? value : fallback;
  }

  List<String> stringList(String key, {bool required = true}) {
    final value = this[key];
    if (value == null && !required) return const <String>[];
    if (value is! List) {
      throw ParsingException('Expected a list at "$key", got: $value');
    }
    return value.map((dynamic item) {
      if (item is! String) {
        throw ParsingException('Expected string entries in "$key", got: $item');
      }
      return item;
    }).toList(growable: false);
  }

  Map<String, dynamic> requireMap(String key) {
    final value = this[key];
    if (value is! Map<String, dynamic>) {
      throw ParsingException('Expected an object at "$key", got: $value');
    }
    return value;
  }

  List<Map<String, dynamic>> mapList(String key, {bool required = true}) {
    final value = this[key];
    if (value == null && !required) return const <Map<String, dynamic>>[];
    if (value is! List) {
      throw ParsingException('Expected a list at "$key", got: $value');
    }
    return value.map((dynamic item) {
      if (item is! Map<String, dynamic>) {
        throw ParsingException('Expected objects in "$key", got: $item');
      }
      return item;
    }).toList(growable: false);
  }

  /// Reads a colour written as `"0xFF22D3EE"` and returns its ARGB int value.
  int requireArgb(String key) {
    final raw = requireString(key);
    final parsed = int.tryParse(raw);
    if (parsed == null) {
      throw ParsingException('Expected an ARGB literal at "$key", got: $raw');
    }
    return parsed;
  }
}
