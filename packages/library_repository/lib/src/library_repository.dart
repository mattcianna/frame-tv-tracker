import 'package:firestore_library_client/firestore_library_client.dart';
import 'package:library_repository/src/exceptions/library_failure.dart';
import 'package:library_repository/src/models/household_profile.dart';
import 'package:library_repository/src/models/library_entry.dart';
import 'package:library_repository/src/models/user_settings_profile.dart';
import 'package:library_repository/src/models/watch_history_event.dart';

/// {@template library_repository}
/// Repository that manages personal libraries, watch progress, household
/// profiles, and watch history backed by Cloud Firestore.
/// {@endtemplate}
class LibraryRepository {
  /// {@macro library_repository}
  new({FirestoreLibraryClient? firestoreLibraryClient})
    : _firestoreLibraryClient =
          firestoreLibraryClient ?? FirestoreLibraryClient();

  final FirestoreLibraryClient _firestoreLibraryClient;

  // ===========================================================================
  // User Profile & Settings
  // ===========================================================================

  /// Ensures that a user profile document and default household profile exist.
  Future<UserSettingsProfile> ensureUserAndDefaultProfile({
    required String uid,
    required String email,
    String? displayName,
    String? photoUrl,
    String uiLocale = 'en',
    String preferredContentLocale = 'en-US',
    String watchRegion = 'US',
    bool notificationsEnabled = true,
    String defaultProfileName = 'Default',
  }) async {
    try {
      final record = await _firestoreLibraryClient.ensureUserAndDefaultProfile(
        uid: uid,
        email: email,
        displayName: displayName,
        photoUrl: photoUrl,
        uiLocale: uiLocale,
        preferredContentLocale: preferredContentLocale,
        watchRegion: watchRegion,
        notificationsEnabled: notificationsEnabled,
        defaultProfileName: defaultProfileName,
      );
      return UserSettingsProfile.fromRecord(record);
    } on LibraryFailure {
      rethrow;
    } catch (error, stackTrace) {
      throw LibraryFailure(
        'Failed to ensure user and default profile.',
        error,
        stackTrace,
      );
    }
  }

  /// Watches the user profile document for [uid] as a real-time stream.
  Stream<UserSettingsProfile?> watchUserSettings(String uid) {
    return _firestoreLibraryClient
        .watchUserSettings(uid)
        .map(
          (record) =>
              record == null ? null : UserSettingsProfile.fromRecord(record),
        );
  }

  /// Fetches the user settings profile for [uid].
  Future<UserSettingsProfile?> getUserSettings(String uid) async {
    try {
      final record = await _firestoreLibraryClient.getUserProfile(uid);
      return record == null ? null : UserSettingsProfile.fromRecord(record);
    } on LibraryFailure {
      rethrow;
    } catch (error, stackTrace) {
      throw LibraryFailure('Failed to get user settings.', error, stackTrace);
    }
  }

  /// Updates mutable user settings for [uid].
  Future<void> updateUserSettings({
    required String uid,
    String? displayName,
    String? photoUrl,
    String? uiLocale,
    String? preferredContentLocale,
    String? watchRegion,
    bool? notificationsEnabled,
    String? activeProfileId,
  }) async {
    try {
      await _firestoreLibraryClient.updateUserSettings(
        uid: uid,
        displayName: displayName,
        photoUrl: photoUrl,
        uiLocale: uiLocale,
        preferredContentLocale: preferredContentLocale,
        watchRegion: watchRegion,
        notificationsEnabled: notificationsEnabled,
        activeProfileId: activeProfileId,
      );
    } on LibraryFailure {
      rethrow;
    } catch (error, stackTrace) {
      throw LibraryFailure(
        'Failed to update user settings.',
        error,
        stackTrace,
      );
    }
  }

  /// Sets the active household profile ID on the user record.
  Future<void> setActiveProfile({
    required String uid,
    required String profileId,
  }) async {
    try {
      await _firestoreLibraryClient.setActiveProfile(
        uid: uid,
        profileId: profileId,
      );
    } on LibraryFailure {
      rethrow;
    } catch (error, stackTrace) {
      throw LibraryFailure('Failed to set active profile.', error, stackTrace);
    }
  }

  // ===========================================================================
  // Household Profiles CRUD Operations
  // ===========================================================================

  /// Watches all household profiles belonging to [uid].
  Stream<List<HouseholdProfile>> watchHouseholdProfiles(String uid) {
    return _firestoreLibraryClient
        .watchHouseholdProfiles(uid)
        .map((records) => records.map(HouseholdProfile.fromRecord).toList());
  }

  /// Fetches all household profiles for [uid].
  Future<List<HouseholdProfile>> getHouseholdProfiles(String uid) async {
    try {
      final records = await _firestoreLibraryClient.getHouseholdProfiles(uid);
      return records.map(HouseholdProfile.fromRecord).toList();
    } on LibraryFailure {
      rethrow;
    } catch (error, stackTrace) {
      throw LibraryFailure(
        'Failed to get household profiles.',
        error,
        stackTrace,
      );
    }
  }

  /// Fetches a single household profile for [uid] and [profileId].
  Future<HouseholdProfile?> getHouseholdProfile({
    required String uid,
    required String profileId,
  }) async {
    try {
      final record = await _firestoreLibraryClient.getHouseholdProfile(
        uid: uid,
        profileId: profileId,
      );
      return record == null ? null : HouseholdProfile.fromRecord(record);
    } on LibraryFailure {
      rethrow;
    } catch (error, stackTrace) {
      throw LibraryFailure(
        'Failed to get household profile.',
        error,
        stackTrace,
      );
    }
  }

  /// Creates a new household profile document.
  Future<HouseholdProfile> createHouseholdProfile({
    required String uid,
    required String name,
    required String avatarColor,
    required String avatarIcon,
    bool isKids = false,
    String? profileId,
  }) async {
    try {
      final record = await _firestoreLibraryClient.createHouseholdProfile(
        uid: uid,
        name: name,
        avatarColor: avatarColor,
        avatarIcon: avatarIcon,
        isKids: isKids,
        profileId: profileId,
      );
      return HouseholdProfile.fromRecord(record);
    } on LibraryFailure {
      rethrow;
    } catch (error, stackTrace) {
      throw LibraryFailure(
        'Failed to create household profile.',
        error,
        stackTrace,
      );
    }
  }

  /// Updates an existing household profile's mutable fields.
  Future<void> updateHouseholdProfile({
    required String uid,
    required String profileId,
    String? name,
    String? avatarColor,
    String? avatarIcon,
    bool? isKids,
  }) async {
    try {
      await _firestoreLibraryClient.updateHouseholdProfile(
        uid: uid,
        profileId: profileId,
        name: name,
        avatarColor: avatarColor,
        avatarIcon: avatarIcon,
        isKids: isKids,
      );
    } on LibraryFailure {
      rethrow;
    } catch (error, stackTrace) {
      throw LibraryFailure(
        'Failed to update household profile.',
        error,
        stackTrace,
      );
    }
  }

  /// Deletes a household profile document.
  Future<void> deleteHouseholdProfile({
    required String uid,
    required String profileId,
  }) async {
    try {
      await _firestoreLibraryClient.deleteHouseholdProfile(
        uid: uid,
        profileId: profileId,
      );
    } on LibraryFailure {
      rethrow;
    } catch (error, stackTrace) {
      throw LibraryFailure(
        'Failed to delete household profile.',
        error,
        stackTrace,
      );
    }
  }

  // ===========================================================================
  // Library Tracking Operations
  // ===========================================================================

  /// Watches library entries for [uid] and [profileId].
  ///
  /// Optionally filtered by [status].
  Stream<List<LibraryEntry>> watchLibrary(
    String uid,
    String profileId, {
    WatchStatus? status,
  }) {
    return _firestoreLibraryClient
        .watchLibrary(uid: uid, profileId: profileId, watchStatus: status)
        .map((records) => records.map(LibraryEntry.fromRecord).toList());
  }

  /// Watches a single library entry for [seriesId] as a real-time stream.
  Stream<LibraryEntry?> watchLibraryEntry(
    String uid,
    String profileId,
    String seriesId,
  ) {
    return _firestoreLibraryClient
        .watchLibraryEntry(uid: uid, profileId: profileId, seriesId: seriesId)
        .map(
          (record) => record == null ? null : LibraryEntry.fromRecord(record),
        );
  }

  /// Fetches a single library entry for [seriesId].
  Future<LibraryEntry?> getLibraryEntry({
    required String uid,
    required String profileId,
    required String seriesId,
  }) async {
    try {
      final record = await _firestoreLibraryClient.getLibraryEntry(
        uid: uid,
        profileId: profileId,
        seriesId: seriesId,
      );
      return record == null ? null : LibraryEntry.fromRecord(record);
    } on LibraryFailure {
      rethrow;
    } catch (error, stackTrace) {
      throw LibraryFailure('Failed to get library entry.', error, stackTrace);
    }
  }

  /// Adds a new series to the library or updates an existing entry.
  Future<void> upsertLibraryEntry({
    required String uid,
    required String profileId,
    required LibraryEntry entry,
  }) async {
    try {
      await _firestoreLibraryClient.upsertLibraryEntry(
        uid: uid,
        profileId: profileId,
        entry: entry.toRecord(),
      );
    } on LibraryFailure {
      rethrow;
    } catch (error, stackTrace) {
      throw LibraryFailure(
        'Failed to upsert library entry.',
        error,
        stackTrace,
      );
    }
  }

  /// Updates the watch status of a library entry.
  Future<void> updateWatchStatus({
    required String uid,
    required String profileId,
    required String seriesId,
    required WatchStatus status,
  }) async {
    try {
      await _firestoreLibraryClient.updateWatchStatus(
        uid: uid,
        profileId: profileId,
        seriesId: seriesId,
        status: status,
      );
    } on LibraryFailure {
      rethrow;
    } catch (error, stackTrace) {
      throw LibraryFailure('Failed to update watch status.', error, stackTrace);
    }
  }

  /// Removes a series from the personal library.
  Future<void> removeLibraryEntry({
    required String uid,
    required String profileId,
    required String seriesId,
  }) async {
    try {
      await _firestoreLibraryClient.removeLibraryEntry(
        uid: uid,
        profileId: profileId,
        seriesId: seriesId,
      );
    } on LibraryFailure {
      rethrow;
    } catch (error, stackTrace) {
      throw LibraryFailure(
        'Failed to remove library entry.',
        error,
        stackTrace,
      );
    }
  }

  // ===========================================================================
  // Atomic Episode Tracking & Watch History Operations
  // ===========================================================================

  /// Watches append-only watch history events for [uid] and [profileId].
  Stream<List<WatchHistoryEvent>> watchHistory(
    String uid,
    String profileId, {
    int limit = 50,
  }) {
    return _firestoreLibraryClient
        .watchHistory(uid: uid, profileId: profileId, limit: limit)
        .map((records) => records.map(WatchHistoryEvent.fromRecord).toList());
  }

  /// Fetches a page of watch history events.
  Future<List<WatchHistoryEvent>> getWatchHistory({
    required String uid,
    required String profileId,
    int limit = 50,
  }) async {
    try {
      final records = await _firestoreLibraryClient.getWatchHistory(
        uid: uid,
        profileId: profileId,
        limit: limit,
      );
      return records.map(WatchHistoryEvent.fromRecord).toList();
    } on LibraryFailure {
      rethrow;
    } catch (error, stackTrace) {
      throw LibraryFailure('Failed to get watch history.', error, stackTrace);
    }
  }

  /// Marks an episode as watched atomically.
  Future<void> markEpisodeWatched({
    required String uid,
    required String profileId,
    required String seriesId,
    required String seriesTitle,
    required String episodeKey,
    String? posterPath,
    bool isAnime = false,
    int? seasonNumber,
    int? episodeNumber,
  }) async {
    try {
      await _firestoreLibraryClient.markEpisodeWatchedBatch(
        uid: uid,
        profileId: profileId,
        seriesId: seriesId,
        seriesTitle: seriesTitle,
        episodeKey: episodeKey,
        posterPath: posterPath,
        isAnime: isAnime,
        seasonNumber: seasonNumber,
        episodeNumber: episodeNumber,
      );
    } on LibraryFailure {
      rethrow;
    } catch (error, stackTrace) {
      throw LibraryFailure(
        'Failed to mark episode watched.',
        error,
        stackTrace,
      );
    }
  }

  /// Unmarks an episode as watched from `watchedEpisodes`.
  Future<void> unmarkEpisodeWatched({
    required String uid,
    required String profileId,
    required String seriesId,
    required String episodeKey,
  }) async {
    try {
      await _firestoreLibraryClient.unmarkEpisodeWatched(
        uid: uid,
        profileId: profileId,
        seriesId: seriesId,
        episodeKey: episodeKey,
      );
    } on LibraryFailure {
      rethrow;
    } catch (error, stackTrace) {
      throw LibraryFailure(
        'Failed to unmark episode watched.',
        error,
        stackTrace,
      );
    }
  }

  /// Marks an entire season as watched in a single atomic batch.
  Future<void> markSeasonWatched({
    required String uid,
    required String profileId,
    required String seriesId,
    required String seriesTitle,
    required String seasonNumber,
    required List<String> episodeKeys,
    String? posterPath,
    bool isAnime = false,
    String? lastEpisodeKey,
    int? lastSeasonNumber,
    int? lastEpisodeNumber,
  }) async {
    try {
      await _firestoreLibraryClient.markSeasonWatchedBatch(
        uid: uid,
        profileId: profileId,
        seriesId: seriesId,
        seriesTitle: seriesTitle,
        seasonNumber: seasonNumber,
        episodeKeys: episodeKeys,
        posterPath: posterPath,
        isAnime: isAnime,
        lastEpisodeKey: lastEpisodeKey,
        lastSeasonNumber: lastSeasonNumber,
        lastEpisodeNumber: lastEpisodeNumber,
      );
    } on LibraryFailure {
      rethrow;
    } catch (error, stackTrace) {
      throw LibraryFailure('Failed to mark season watched.', error, stackTrace);
    }
  }

  /// Marks all previous episodes up to a target as watched atomically.
  Future<void> markPreviousEpisodesWatched({
    required String uid,
    required String profileId,
    required String seriesId,
    required String seriesTitle,
    required String targetEpisodeKey,
    required List<String> previousEpisodeKeysToMark,
    String? posterPath,
    bool isAnime = false,
    int? targetSeasonNumber,
    int? targetEpisodeNumber,
  }) async {
    try {
      await _firestoreLibraryClient.markPreviousEpisodesWatchedBatch(
        uid: uid,
        profileId: profileId,
        seriesId: seriesId,
        seriesTitle: seriesTitle,
        targetEpisodeKey: targetEpisodeKey,
        previousEpisodeKeysToMark: previousEpisodeKeysToMark,
        posterPath: posterPath,
        isAnime: isAnime,
        targetSeasonNumber: targetSeasonNumber,
        targetEpisodeNumber: targetEpisodeNumber,
      );
    } on LibraryFailure {
      rethrow;
    } catch (error, stackTrace) {
      throw LibraryFailure(
        'Failed to mark previous episodes watched.',
        error,
        stackTrace,
      );
    }
  }
}
