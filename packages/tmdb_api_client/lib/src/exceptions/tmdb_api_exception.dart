import 'package:equatable/equatable.dart';

/// Exception thrown when an error occurs during TMDB API communication.
class TmdbApiException extends Equatable implements Exception {
  /// Creates a [TmdbApiException].
  const new({required this.message, this.statusCode, this.error});

  /// Human-readable error message.
  final String message;

  /// Optional HTTP status code returned by the server.
  final int? statusCode;

  /// Underlying error or cause.
  final Object? error;

  @override
  List<Object?> get props => [message, statusCode, error];

  @override
  String toString() =>
      'TmdbApiException(statusCode: $statusCode, message: $message)';
}
