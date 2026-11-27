import 'package:equatable/equatable.dart';
import 'package:shows_repository/src/shows_repository.dart';

/// Base exception thrown by [ShowsRepository] operations.
abstract class ShowsRepositoryException extends Equatable implements Exception {
  /// Creates a [ShowsRepositoryException].
  const new(this.message, {this.cause, this.statusCode});

  /// Human-readable error message.
  final String message;

  /// Underlying error or cause if available.
  final Object? cause;

  /// HTTP status code if originated from an API error.
  final int? statusCode;

  @override
  List<Object?> get props => [message, cause, statusCode];

  @override
  String toString() =>
      '$runtimeType(message: $message, statusCode: $statusCode, cause: $cause)';
}

/// Thrown when a requested show or season is not found (HTTP 404).
class ShowsNotFoundException extends ShowsRepositoryException {
  /// Creates a [ShowsNotFoundException].
  const new(super.message, {super.cause, super.statusCode = 404});
}

/// Thrown when network connectivity fails (e.g. offline, connection timeout).
class ShowsNetworkException extends ShowsRepositoryException {
  /// Creates a [ShowsNetworkException].
  const new(super.message, {super.cause, super.statusCode});
}

/// Thrown when rate-limiting is triggered (HTTP 429).
class ShowsRateLimitException extends ShowsRepositoryException {
  /// Creates a [ShowsRateLimitException].
  const new(
    super.message, {
    super.cause,
    super.statusCode = 429,
    this.retryAfterHeader,
  });

  /// Retry-after header duration or string if provided by server.
  final String? retryAfterHeader;

  @override
  List<Object?> get props => [message, cause, statusCode, retryAfterHeader];
}

/// Thrown when request arguments or parameters fail validation (HTTP 400/422).
class ShowsValidationException extends ShowsRepositoryException {
  /// Creates a [ShowsValidationException].
  const new(super.message, {super.cause, super.statusCode = 400});
}

/// Thrown when the remote server encounters an internal error (HTTP 5xx).
class ShowsServerException extends ShowsRepositoryException {
  /// Creates a [ShowsServerException].
  const new(super.message, {super.cause, super.statusCode = 500});
}

/// Thrown when JSON serialization/deserialization or payload parsing fails.
class ShowsParseException extends ShowsRepositoryException {
  /// Creates a [ShowsParseException].
  const new(super.message, {super.cause, super.statusCode});
}

/// Thrown when an unexpected or unclassified error occurs.
class ShowsUnknownException extends ShowsRepositoryException {
  /// Creates a [ShowsUnknownException].
  const new(super.message, {super.cause, super.statusCode});
}
