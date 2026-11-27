import 'package:auth_repository/auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:library_repository/library_repository.dart';

/// Status of the settings feature.
enum SettingsStatus {
  /// Initial state before settings streams are loaded.
  initial,

  /// Currently loading settings.
  loading,

  /// Settings loaded successfully.
  loaded,

  /// An error occurred loading or updating settings.
  failure,
}

/// State for the user settings feature.
class SettingsState extends Equatable {
  /// Creates a [SettingsState].
  const new({
    this.status = SettingsStatus.initial,
    this.profile,
    this.householdProfiles = const [],
    this.savedAccounts = const [],
    this.errorMessage,
    this.infoMessage,
    this.isSigningOut = false,
    this.isSyncingToken = false,
    this.isClearingCache = false,
    this.isManagingProfile = false,
  });

  /// The status of loading user settings.
  final SettingsStatus status;

  /// The active user settings profile, if loaded.
  final UserSettingsProfile? profile;

  /// All household profiles for the current user.
  final List<HouseholdProfile> householdProfiles;

  /// All saved accounts on the local device.
  final List<SavedAccount> savedAccounts;

  /// Error message from failed operations.
  final String? errorMessage;

  /// Transient status or confirmation message key.
  final String? infoMessage;

  /// Whether a sign-out operation is currently in progress.
  final bool isSigningOut;

  /// Whether an FCM push token sync is in progress.
  final bool isSyncingToken;

  /// Whether a cache clear operation is in progress.
  final bool isClearingCache;

  /// Whether a household profile mutation is in progress.
  final bool isManagingProfile;

  /// Copies this state with optional replaced fields.
  SettingsState copyWith({
    SettingsStatus? status,
    UserSettingsProfile? profile,
    List<HouseholdProfile>? householdProfiles,
    List<SavedAccount>? savedAccounts,
    String? errorMessage,
    String? infoMessage,
    bool? isSigningOut,
    bool? isSyncingToken,
    bool? isClearingCache,
    bool? isManagingProfile,
    bool clearInfoMessage = false,
    bool clearErrorMessage = false,
  }) {
    return SettingsState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      householdProfiles: householdProfiles ?? this.householdProfiles,
      savedAccounts: savedAccounts ?? this.savedAccounts,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfoMessage ? null : (infoMessage ?? this.infoMessage),
      isSigningOut: isSigningOut ?? this.isSigningOut,
      isSyncingToken: isSyncingToken ?? this.isSyncingToken,
      isClearingCache: isClearingCache ?? this.isClearingCache,
      isManagingProfile: isManagingProfile ?? this.isManagingProfile,
    );
  }

  @override
  List<Object?> get props => [
    status,
    profile,
    householdProfiles,
    savedAccounts,
    errorMessage,
    infoMessage,
    isSigningOut,
    isSyncingToken,
    isClearingCache,
    isManagingProfile,
  ];
}
