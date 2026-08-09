/// Typed failures produced by the data layer and consumed by the presentation
/// layer. Pure Dart on purpose — no Flutter imports anywhere in this chain.
sealed class Failure {
  const Failure(this.debugMessage);

  /// Developer-facing detail. Never rendered to users as-is.
  final String debugMessage;

  /// User-facing copy. Presentation widgets render this directly.
  String get userMessage;

  @override
  String toString() => '$runtimeType($debugMessage)';
}

/// A bundled asset was missing or unreadable.
final class AssetLoadFailure extends Failure {
  const AssetLoadFailure(super.debugMessage);

  @override
  String get userMessage =>
      'Some portfolio content could not be loaded. Please refresh the page.';
}

/// Data was found but did not match the expected shape.
final class DataParsingFailure extends Failure {
  const DataParsingFailure(super.debugMessage);

  @override
  String get userMessage =>
      'The portfolio content is malformed and could not be displayed.';
}

/// An external app (mail client, dialer, browser) refused to open.
final class LinkLaunchFailure extends Failure {
  const LinkLaunchFailure(super.debugMessage);

  @override
  String get userMessage =>
      'Could not open that link. You can copy the details instead.';
}

/// Local storage could not be read or written.
final class CacheFailure extends Failure {
  const CacheFailure(super.debugMessage);

  @override
  String get userMessage => 'Your preference could not be saved on this device.';
}

/// Anything unanticipated. Keeps the app from crashing on unknown errors.
final class UnknownFailure extends Failure {
  const UnknownFailure(super.debugMessage);

  @override
  String get userMessage => 'Something went wrong. Please try again.';
}
