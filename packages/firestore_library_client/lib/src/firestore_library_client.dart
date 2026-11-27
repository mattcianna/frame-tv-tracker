import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firestore_library_client/src/models/models.dart';

/// {@template firestore_library_client}
/// Cloud Firestore client managing Frame user profiles, household profiles,
/// devices, library, and watch history records.
/// {@endtemplate}
class FirestoreLibraryClient {
  /// {@macro firestore_library_client}
  new({FirebaseFirestore? firestore}) : _customFirestore = firestore;

  final FirebaseFirestore? _customFirestore;

  FirebaseFirestore get _firestore =>
      _customFirestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _usersCollection.doc(uid);

  CollectionReference<Map<String, dynamic>> _profilesCollection(String uid) =>
      _userDoc(uid).collection('profiles');

  DocumentReference<Map<String, dynamic>> _profileDoc(
    String uid,
    String profileId,
  ) => _profilesCollection(uid).doc(profileId);

  CollectionReference<Map<String, dynamic>> _devicesCollection(String uid) =>
      _userDoc(uid).collection('devices');

  DocumentReference<Map<String, dynamic>> _deviceDoc(
    String uid,
    String deviceId,
  ) => _devicesCollection(uid).doc(deviceId);

  CollectionReference<Map<String, dynamic>> _libraryCollection(
    String uid,
    String profileId,
  ) => _profileDoc(uid, profileId).collection('library');

  DocumentReference<Map<String, dynamic>> _libraryDoc(
    String uid,
    String profileId,
    String seriesId,
  ) => _libraryCollection(uid, profileId).doc(seriesId);

  CollectionReference<Map<String, dynamic>> _historyCollection(
    String uid,
    String profileId,
  ) => _profileDoc(uid, profileId).collection('watch_history');

  // ===========================================================================
  // User Profile & Settings Operations
  // ===========================================================================

  /// Ensures that a [UserProfileRecord] and its default household profile
  /// exist.
  ///
  /// If the user document does not exist, creates it with `activeProfileId =
  /// 'default'` and creates the default household profile.
  /// Returns the loaded or created [UserProfileRecord].
  Future<UserProfileRecord> ensureUserAndDefaultProfile({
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
    final userRef = _userDoc(uid);
    final userSnapshot = await userRef.get();

    final now = DateTime.now();
    UserProfileRecord profile;

    if (userSnapshot.exists && userSnapshot.data() != null) {
      profile = UserProfileRecord.fromMap(
        userSnapshot.data()!,
        uid: userSnapshot.id,
      );
    } else {
      profile = UserProfileRecord(
        uid: uid,
        email: email,
        displayName: displayName,
        photoUrl: photoUrl,
        uiLocale: uiLocale,
        preferredContentLocale: preferredContentLocale,
        watchRegion: watchRegion,
        notificationsEnabled: notificationsEnabled,
        createdAt: now,
        updatedAt: now,
      );

      await userRef.set(<String, dynamic>{
        'uid': uid,
        'email': email,
        'displayName': displayName,
        'photoUrl': photoUrl,
        'uiLocale': uiLocale,
        'preferredContentLocale': preferredContentLocale,
        'watchRegion': watchRegion,
        'notificationsEnabled': notificationsEnabled,
        'activeProfileId': 'default',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    final defaultProfileRef = _profileDoc(uid, 'default');
    final defaultProfileSnapshot = await defaultProfileRef.get();
    if (!defaultProfileSnapshot.exists ||
        defaultProfileSnapshot.data() == null) {
      await defaultProfileRef.set(<String, dynamic>{
        'profileId': 'default',
        'uid': uid,
        'name': defaultProfileName,
        'avatarColor': '#B45309',
        'avatarIcon': 'movie',
        'isKids': false,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    return profile;
  }

  /// Fetches the [UserProfileRecord] for the specified [uid].
  ///
  /// Returns `null` if no profile document exists.
  Future<UserProfileRecord?> getUserProfile(String uid) async {
    final snapshot = await _userDoc(uid).get();
    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }
    return UserProfileRecord.fromMap(snapshot.data()!, uid: snapshot.id);
  }

  /// Watches the user profile document for [uid] as a real-time stream.
  Stream<UserProfileRecord?> watchUserSettings(String uid) {
    return _userDoc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }
      return UserProfileRecord.fromMap(snapshot.data()!, uid: snapshot.id);
    });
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
    final updates = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (displayName != null) updates['displayName'] = displayName;
    if (photoUrl != null) updates['photoUrl'] = photoUrl;
    if (uiLocale != null) updates['uiLocale'] = uiLocale;
    if (preferredContentLocale != null) {
      updates['preferredContentLocale'] = preferredContentLocale;
    }
    if (watchRegion != null) updates['watchRegion'] = watchRegion;
    if (notificationsEnabled != null) {
      updates['notificationsEnabled'] = notificationsEnabled;
    }
    if (activeProfileId != null) updates['activeProfileId'] = activeProfileId;

    await _userDoc(uid).update(updates);
  }

  /// Sets the active household profile ID on the user record.
  Future<void> setActiveProfile({
    required String uid,
    required String profileId,
  }) async {
    await updateUserSettings(uid: uid, activeProfileId: profileId);
  }

  // ===========================================================================
  // Household Profiles CRUD Operations
  // ===========================================================================

  /// Watches all household profiles belonging to [uid].
  Stream<List<HouseholdProfileRecord>> watchHouseholdProfiles(String uid) {
    return _profilesCollection(uid).snapshots().map((snapshot) {
      return snapshot.docs.map(HouseholdProfileRecord.fromDocument).toList();
    });
  }

  /// Fetches all household profiles for [uid].
  Future<List<HouseholdProfileRecord>> getHouseholdProfiles(String uid) async {
    final snapshot = await _profilesCollection(uid).get();
    return snapshot.docs.map(HouseholdProfileRecord.fromDocument).toList();
  }

  /// Fetches a single household profile for [uid] and [profileId].
  Future<HouseholdProfileRecord?> getHouseholdProfile({
    required String uid,
    required String profileId,
  }) async {
    final snapshot = await _profileDoc(uid, profileId).get();
    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }
    return HouseholdProfileRecord.fromDocument(snapshot);
  }

  /// Creates a new household profile document.
  Future<HouseholdProfileRecord> createHouseholdProfile({
    required String uid,
    required String name,
    required String avatarColor,
    required String avatarIcon,
    bool isKids = false,
    String? profileId,
  }) async {
    final docRef = profileId != null
        ? _profileDoc(uid, profileId)
        : _profilesCollection(uid).doc();

    final now = DateTime.now();
    final profile = HouseholdProfileRecord(
      profileId: docRef.id,
      uid: uid,
      name: name,
      avatarColor: avatarColor,
      avatarIcon: avatarIcon,
      isKids: isKids,
      createdAt: now,
      updatedAt: now,
    );

    await docRef.set(<String, dynamic>{
      'profileId': docRef.id,
      'uid': uid,
      'name': name,
      'avatarColor': avatarColor,
      'avatarIcon': avatarIcon,
      'isKids': isKids,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return profile;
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
    final updates = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (name != null) updates['name'] = name;
    if (avatarColor != null) updates['avatarColor'] = avatarColor;
    if (avatarIcon != null) updates['avatarIcon'] = avatarIcon;
    if (isKids != null) updates['isKids'] = isKids;

    await _profileDoc(uid, profileId).update(updates);
  }

  /// Deletes a household profile document.
  Future<void> deleteHouseholdProfile({
    required String uid,
    required String profileId,
  }) async {
    await _profileDoc(uid, profileId).delete();
  }

  // ===========================================================================
  // Device Token Operations
  // ===========================================================================

  /// Registers or updates an FCM push token for a specific device.
  Future<void> upsertDeviceToken({
    required String uid,
    required String deviceId,
    required String token,
    required String platform,
    String uiLocale = 'en',
  }) async {
    await _deviceDoc(uid, deviceId).set({
      'token': token,
      'platform': platform,
      'uiLocale': uiLocale,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Removes a registered device token when logging out.
  Future<void> deleteDeviceToken({
    required String uid,
    required String deviceId,
  }) async {
    await _deviceDoc(uid, deviceId).delete();
  }

  // ===========================================================================
  // Library Operations
  // ===========================================================================

  /// Watches library entries for [uid] and [profileId].
  ///
  /// Can be filtered by string [status] or typed [watchStatus].
  Stream<List<LibrarySeriesRecord>> watchLibrary({
    required String uid,
    required String profileId,
    String? status,
    WatchStatus? watchStatus,
  }) {
    Query<Map<String, dynamic>> query = _libraryCollection(uid, profileId);
    final filterStatus = watchStatus?.firestoreValue ?? status;
    if (filterStatus != null) {
      query = query.where('status', isEqualTo: filterStatus);
    }
    return query.snapshots().map(
      (snapshot) =>
          snapshot.docs.map(LibrarySeriesRecord.fromDocument).toList(),
    );
  }

  /// Watches a single library entry for [seriesId] as a real-time stream.
  Stream<LibrarySeriesRecord?> watchLibraryEntry({
    required String uid,
    required String profileId,
    required String seriesId,
  }) {
    return _libraryDoc(uid, profileId, seriesId).snapshots().map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }
      return LibrarySeriesRecord.fromDocument(snapshot);
    });
  }

  /// Fetches a single library entry for [seriesId].
  Future<LibrarySeriesRecord?> getLibraryEntry({
    required String uid,
    required String profileId,
    required String seriesId,
  }) async {
    final snapshot = await _libraryDoc(uid, profileId, seriesId).get();
    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }
    return LibrarySeriesRecord.fromDocument(snapshot);
  }

  /// Adds a new series to the library or updates an existing entry.
  ///
  /// Preserves immutable fields (`addedAt`, `uid`, `profileId`, `seriesId`).
  Future<void> upsertLibraryEntry({
    required String uid,
    required String profileId,
    required LibrarySeriesRecord entry,
  }) async {
    final docRef = _libraryDoc(uid, profileId, entry.seriesId);
    final snapshot = await docRef.get();
    final now = FieldValue.serverTimestamp();

    if (!snapshot.exists) {
      await docRef.set(<String, dynamic>{
        'seriesId': entry.seriesId,
        'uid': uid,
        'profileId': profileId,
        'title': entry.title,
        'originalTitle': entry.originalTitle,
        'posterPath': entry.posterPath,
        'backdropPath': entry.backdropPath,
        'isAnime': entry.isAnime,
        'anilistId': entry.anilistId,
        'seriesStatus': entry.seriesStatus,
        'status': entry.status,
        'preferredContentLocale': entry.preferredContentLocale,
        'watchedEpisodes': entry.watchedEpisodes,
        'watchedSeasons': entry.watchedSeasons,
        'lastWatchedEpisode': entry.lastWatchedEpisode,
        'lastWatchedSeasonNumber': entry.lastWatchedSeasonNumber,
        'lastWatchedEpisodeNumber': entry.lastWatchedEpisodeNumber,
        'latestKnownEpisodeKey': entry.latestKnownEpisodeKey,
        'latestKnownEpisodeName': entry.latestKnownEpisodeName,
        'totalAiredEpisodes': entry.totalAiredEpisodes,
        'nextAirDate': entry.nextAirDate,
        'nextAirLabel': entry.nextAirLabel,
        'addedAt': now,
        'updatedAt': now,
      });
    } else {
      await docRef.update(<String, dynamic>{
        'title': entry.title,
        'originalTitle': entry.originalTitle,
        'posterPath': entry.posterPath,
        'backdropPath': entry.backdropPath,
        'isAnime': entry.isAnime,
        'anilistId': entry.anilistId,
        'seriesStatus': entry.seriesStatus,
        'status': entry.status,
        'preferredContentLocale': entry.preferredContentLocale,
        'watchedEpisodes': entry.watchedEpisodes,
        'watchedSeasons': entry.watchedSeasons,
        'lastWatchedEpisode': entry.lastWatchedEpisode,
        'lastWatchedSeasonNumber': entry.lastWatchedSeasonNumber,
        'lastWatchedEpisodeNumber': entry.lastWatchedEpisodeNumber,
        'latestKnownEpisodeKey': entry.latestKnownEpisodeKey,
        'latestKnownEpisodeName': entry.latestKnownEpisodeName,
        'totalAiredEpisodes': entry.totalAiredEpisodes,
        'nextAirDate': entry.nextAirDate,
        'nextAirLabel': entry.nextAirLabel,
        'updatedAt': now,
      });
    }
  }

  /// Updates the watch status of a library entry.
  Future<void> updateWatchStatus({
    required String uid,
    required String profileId,
    required String seriesId,
    required WatchStatus status,
  }) async {
    await _libraryDoc(uid, profileId, seriesId).update(<String, dynamic>{
      'status': status.firestoreValue,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Deletes a series from the user's library.
  Future<void> removeLibraryEntry({
    required String uid,
    required String profileId,
    required String seriesId,
  }) async {
    await _libraryDoc(uid, profileId, seriesId).delete();
  }

  // ===========================================================================
  // Atomic Episode Tracking & Watch History Operations
  // ===========================================================================

  /// Watches append-only watch history events for [uid] and [profileId].
  Stream<List<WatchHistoryRecord>> watchHistory({
    required String uid,
    required String profileId,
    int limit = 50,
  }) {
    return _historyCollection(uid, profileId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map(WatchHistoryRecord.fromDocument).toList(),
        );
  }

  /// Fetches a page of watch history events.
  Future<List<WatchHistoryRecord>> getWatchHistory({
    required String uid,
    required String profileId,
    int limit = 50,
  }) async {
    final snapshot = await _historyCollection(
      uid,
      profileId,
    ).orderBy('timestamp', descending: true).limit(limit).get();
    return snapshot.docs.map(WatchHistoryRecord.fromDocument).toList();
  }

  /// Marks an episode as watched atomically using [WriteBatch].
  ///
  /// Updates `watchedEpisodes` via `FieldValue.arrayUnion`, updates
  /// last watched pointers, and appends an immutable `watch_history`
  /// record (`'episode_watched'`).
  Future<void> markEpisodeWatchedBatch({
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
    final batch = _firestore.batch();
    final now = FieldValue.serverTimestamp();
    final libRef = _libraryDoc(uid, profileId, seriesId);

    final libUpdates = <String, dynamic>{
      'watchedEpisodes': FieldValue.arrayUnion([episodeKey]),
      'lastWatchedEpisode': episodeKey,
      'updatedAt': now,
    };
    if (seasonNumber != null) {
      libUpdates['lastWatchedSeasonNumber'] = seasonNumber;
    }
    if (episodeNumber != null) {
      libUpdates['lastWatchedEpisodeNumber'] = episodeNumber;
    }
    batch.update(libRef, libUpdates);

    final histRef = _historyCollection(uid, profileId).doc();
    batch.set(histRef, <String, dynamic>{
      'eventId': histRef.id,
      'uid': uid,
      'profileId': profileId,
      'seriesId': seriesId,
      'seriesTitle': seriesTitle,
      'posterPath': posterPath,
      'isAnime': isAnime,
      'actionType': WatchHistoryActionType.episodeWatched.value,
      'episodeKeys': [episodeKey],
      'seasonNumber': null,
      'episodesCount': 1,
      'timestamp': now,
    });

    await batch.commit();
  }

  /// Unmarks an episode as watched from `watchedEpisodes`.
  Future<void> unmarkEpisodeWatched({
    required String uid,
    required String profileId,
    required String seriesId,
    required String episodeKey,
  }) async {
    await _libraryDoc(uid, profileId, seriesId).update(<String, dynamic>{
      'watchedEpisodes': FieldValue.arrayRemove([episodeKey]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Marks an entire season as watched in a single atomic [WriteBatch].
  ///
  /// Chunks `episodeKeys` at 450 items per `watch_history` event document
  /// to satisfy Firestore limits, and updates `watchedSeasons` and
  /// `watchedEpisodes` via `FieldValue.arrayUnion`.
  Future<void> markSeasonWatchedBatch({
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
    if (episodeKeys.isEmpty) return;

    final batch = _firestore.batch();
    final now = FieldValue.serverTimestamp();
    final libRef = _libraryDoc(uid, profileId, seriesId);

    final libUpdates = <String, dynamic>{
      'watchedSeasons': FieldValue.arrayUnion([seasonNumber]),
      'watchedEpisodes': FieldValue.arrayUnion(episodeKeys),
      'updatedAt': now,
    };
    if (lastEpisodeKey != null) {
      libUpdates['lastWatchedEpisode'] = lastEpisodeKey;
    }
    if (lastSeasonNumber != null) {
      libUpdates['lastWatchedSeasonNumber'] = lastSeasonNumber;
    }
    if (lastEpisodeNumber != null) {
      libUpdates['lastWatchedEpisodeNumber'] = lastEpisodeNumber;
    }
    batch.update(libRef, libUpdates);

    const maxEpisodesPerHistoryDoc = 450;
    final chunks = <List<String>>[];
    for (var i = 0; i < episodeKeys.length; i += maxEpisodesPerHistoryDoc) {
      final end = (i + maxEpisodesPerHistoryDoc < episodeKeys.length)
          ? i + maxEpisodesPerHistoryDoc
          : episodeKeys.length;
      chunks.add(episodeKeys.sublist(i, end));
    }

    assert(
      chunks.length + 1 <= 500,
      'Total WriteBatch operations (${chunks.length + 1}) cannot exceed 500.',
    );

    for (final chunk in chunks) {
      final histRef = _historyCollection(uid, profileId).doc();
      batch.set(histRef, <String, dynamic>{
        'eventId': histRef.id,
        'uid': uid,
        'profileId': profileId,
        'seriesId': seriesId,
        'seriesTitle': seriesTitle,
        'posterPath': posterPath,
        'isAnime': isAnime,
        'actionType': WatchHistoryActionType.seasonWatched.value,
        'episodeKeys': chunk,
        'seasonNumber': seasonNumber,
        'episodesCount': chunk.length,
        'timestamp': now,
      });
    }

    await batch.commit();
  }

  /// Marks all previous episodes up to a target as watched atomically.
  ///
  /// Chunks `previousEpisodeKeysToMark` at 450 items per `watch_history` event
  /// doc (`actionType: 'bulk_previous_watched'`).
  Future<void> markPreviousEpisodesWatchedBatch({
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
    if (previousEpisodeKeysToMark.isEmpty) return;

    const maxEpisodesPerHistoryDoc = 450;
    final chunks = <List<String>>[];
    for (
      var i = 0;
      i < previousEpisodeKeysToMark.length;
      i += maxEpisodesPerHistoryDoc
    ) {
      final end =
          (i + maxEpisodesPerHistoryDoc < previousEpisodeKeysToMark.length)
          ? i + maxEpisodesPerHistoryDoc
          : previousEpisodeKeysToMark.length;
      chunks.add(previousEpisodeKeysToMark.sublist(i, end));
    }

    assert(
      chunks.length + 1 <= 500,
      'Total WriteBatch operations (${chunks.length + 1}) cannot exceed 500.',
    );

    final batch = _firestore.batch();
    final now = FieldValue.serverTimestamp();
    final libRef = _libraryDoc(uid, profileId, seriesId);

    final libUpdates = <String, dynamic>{
      'watchedEpisodes': FieldValue.arrayUnion(previousEpisodeKeysToMark),
      'lastWatchedEpisode': targetEpisodeKey,
      'updatedAt': now,
    };
    if (targetSeasonNumber != null) {
      libUpdates['lastWatchedSeasonNumber'] = targetSeasonNumber;
    }
    if (targetEpisodeNumber != null) {
      libUpdates['lastWatchedEpisodeNumber'] = targetEpisodeNumber;
    }
    batch.update(libRef, libUpdates);

    for (final chunk in chunks) {
      final histRef = _historyCollection(uid, profileId).doc();
      batch.set(histRef, <String, dynamic>{
        'eventId': histRef.id,
        'uid': uid,
        'profileId': profileId,
        'seriesId': seriesId,
        'seriesTitle': seriesTitle,
        'posterPath': posterPath,
        'isAnime': isAnime,
        'actionType': WatchHistoryActionType.bulkPreviousWatched.value,
        'episodeKeys': chunk,
        'seasonNumber': null,
        'episodesCount': chunk.length,
        'timestamp': now,
      });
    }

    await batch.commit();
  }
}
