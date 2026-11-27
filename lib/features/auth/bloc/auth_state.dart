import 'package:auth_repository/auth_repository.dart';
import 'package:equatable/equatable.dart';

/// Form mode for user authentication.
enum AuthMode {
  /// Sign in with an existing account.
  signIn,

  /// Register a new account.
  signUp,
}

/// Status of the active authentication submission.
enum AuthStatus {
  /// Initial idle state.
  initial,

  /// Authentication submission in-flight.
  submitting,

  /// Authentication completed successfully.
  success,

  /// Authentication failed with an error.
  failure,
}

/// Error codes mapped from domain authentication failures.
enum AuthErrorCode {
  /// Invalid email or password credentials.
  invalidCredentials,

  /// The email is already registered with another account.
  emailAlreadyInUse,

  /// The provided password does not meet security requirements.
  weakPassword,

  /// The interactive Google Sign-In flow was cancelled by the user.
  googleCancelled,

  /// Network error or connectivity failure.
  network,

  /// Unexpected or unclassified error.
  unknown,
}

/// {@template auth_state}
/// State representation for the authentication presentation layer.
/// {@endtemplate}
class AuthState extends Equatable {
  /// {@macro auth_state}
  const new({
    this.mode = AuthMode.signIn,
    this.status = AuthStatus.initial,
    this.errorCode,
    this.savedAccounts = const [],
  });

  /// The active form mode (sign-in or sign-up).
  final AuthMode mode;

  /// Active submission status.
  final AuthStatus status;

  /// Categorized error code if [status] is [AuthStatus.failure].
  final AuthErrorCode? errorCode;

  /// List of locally saved accounts available for quick switching.
  final List<SavedAccount> savedAccounts;

  /// Whether an authentication request is in flight.
  bool get isSubmitting => status == AuthStatus.submitting;

  /// Whether authentication succeeded.
  bool get isSuccess => status == AuthStatus.success;

  /// Whether authentication failed.
  bool get isFailure => status == AuthStatus.failure;

  /// Whether the form is currently in registration mode.
  bool get isSignUp => mode == AuthMode.signUp;

  /// Whether any saved accounts are cached on this device.
  bool get hasSavedAccounts => savedAccounts.isNotEmpty;

  /// Creates a copy of this state with optional updated attributes.
  AuthState copyWith({
    AuthMode? mode,
    AuthStatus? status,
    AuthErrorCode? Function()? errorCode,
    List<SavedAccount>? savedAccounts,
  }) {
    return AuthState(
      mode: mode ?? this.mode,
      status: status ?? this.status,
      errorCode: errorCode != null ? errorCode() : this.errorCode,
      savedAccounts: savedAccounts ?? this.savedAccounts,
    );
  }

  @override
  List<Object?> get props => [mode, status, errorCode, savedAccounts];
}
