/// Exceptions thrown inside the data layer only.
///
/// They never cross a layer boundary: repositories catch them and map them to
/// [Failure]s (see `core/error/failures.dart`).
library;

/// Thrown when a bundled asset cannot be read.
class AssetException implements Exception {
  const AssetException(this.message);

  final String message;

  @override
  String toString() => 'AssetException: $message';
}

/// Thrown when raw data cannot be decoded into the shape the app expects.
class ParsingException implements Exception {
  const ParsingException(this.message);

  final String message;

  @override
  String toString() => 'ParsingException: $message';
}

/// Thrown when an external link (mail client, dialer, browser) cannot be opened.
class LaunchException implements Exception {
  const LaunchException(this.message);

  final String message;

  @override
  String toString() => 'LaunchException: $message';
}

/// Thrown when local key-value storage cannot be read or written.
class CacheException implements Exception {
  const CacheException(this.message);

  final String message;

  @override
  String toString() => 'CacheException: $message';
}
