import 'package:equatable/equatable.dart';

/// Exception thrown when an error occurs during Anime API communication.
class AnimeApiException extends Equatable implements Exception {
  /// Creates an [AnimeApiException].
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
      'AnimeApiException(statusCode: $statusCode, message: $message)';
}
