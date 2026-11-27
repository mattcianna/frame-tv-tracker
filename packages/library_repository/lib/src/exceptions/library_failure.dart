import 'package:equatable/equatable.dart';

/// {@template library_failure}
/// Exception thrown when a library repository operation fails.
/// {@endtemplate}
class LibraryFailure with Equatable implements Exception {
  /// {@macro library_failure}
  const new([
    this.message = 'An unknown library failure occurred.',
    this.cause,
    this.stackTrace,
  ]);

  /// Creates a [LibraryFailure] with named arguments.
  factory from({
    String message = 'An unknown library failure occurred.',
    Object? cause,
    StackTrace? stackTrace,
  }) => LibraryFailure(message, cause, stackTrace);

  /// The human-readable error message.
  final String message;

  /// The underlying cause of the failure, if available.
  final Object? cause;

  /// The stack trace associated with the failure, if available.
  final StackTrace? stackTrace;

  @override
  List<Object?> get props => [message, cause, stackTrace];

  @override
  String toString() => 'LibraryFailure(message: $message, cause: $cause)';
}
