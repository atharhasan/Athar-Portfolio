import 'package:athar_portfolio/core/error/failures.dart';

/// The contract every repository and use case returns.
///
/// Dart 3 `sealed` gives exhaustive `switch` at the call site, so the
/// presentation layer physically cannot forget the failure branch — which is
/// why no code-generation package is needed here.
sealed class ApiResult<T> {
  const ApiResult();

  /// Convenience for call sites that only need the happy value.
  T? get dataOrNull => switch (this) {
        Success<T>(:final data) => data,
        Failed<T>() => null,
      };

  bool get isSuccess => this is Success<T>;
}

final class Success<T> extends ApiResult<T> {
  const Success(this.data);

  final T data;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Success<T> && other.data == data);

  @override
  int get hashCode => Object.hash(runtimeType, data);

  @override
  String toString() => 'Success<$T>($data)';
}

final class Failed<T> extends ApiResult<T> {
  const Failed(this.failure);

  final Failure failure;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Failed<T> &&
          other.failure.runtimeType == failure.runtimeType &&
          other.failure.debugMessage == failure.debugMessage);

  @override
  int get hashCode => Object.hash(runtimeType, failure.runtimeType, failure.debugMessage);

  @override
  String toString() => 'Failed<$T>($failure)';
}
