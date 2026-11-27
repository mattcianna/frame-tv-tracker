import 'package:drift/drift.dart';
import 'package:frame_cache_client/src/frame_cache_database.dart';
import 'package:frame_cache_client/src/models/cache_entry.dart';
import 'package:frame_cache_client/src/models/saved_account_record.dart';

/// Extension to map Drift [SavedAccountEntry] to [SavedAccountRecord].
extension SavedAccountEntryConversion on SavedAccountEntry {
  /// Converts a Drift [SavedAccountEntry] to a [SavedAccountRecord].
  SavedAccountRecord toRecord() {
    return SavedAccountRecord(
      uid: uid,
      email: email,
      displayName: displayName,
      photoUrl: photoUrl,
      providerId: providerId,
      lastSignedInAt: lastSignedInAt.toUtc(),
    );
  }
}

/// Client interface for Frame's local Drift SQLite caching layer.
///
/// Provides fast, offline-first access to TMDB show metadata, season details,
/// AniList enrichments, and saved accounts for multi-account switching.
class FrameCacheClient {
  /// Creates a [FrameCacheClient] backed by a new [FrameCacheDatabase]
  /// with the provided [executor].
  new(
    QueryExecutor executor, {
    DateTime Function()? clock,
    Duration showTtl = defaultShowTtl,
    Duration seasonTtl = defaultSeasonTtl,
    Duration animeTtl = defaultAnimeTtl,
  }) : this.fromDatabase(
         FrameCacheDatabase(executor, clock: clock),
         clock: clock,
         showTtl: showTtl,
         seasonTtl: seasonTtl,
         animeTtl: animeTtl,
       );

  /// Creates a [FrameCacheClient] using an existing [database] instance.
  new fromDatabase(
    FrameCacheDatabase database, {
    DateTime Function()? clock,
    this.showTtl = defaultShowTtl,
    this.seasonTtl = defaultSeasonTtl,
    this.animeTtl = defaultAnimeTtl,
  }) : _database = database,
       _clock = clock ?? database.clock;

  /// Default time-to-live for show metadata (24 hours).
  static const Duration defaultShowTtl = Duration(hours: 24);

  /// Default time-to-live for season details (30 minutes).
  static const Duration defaultSeasonTtl = Duration(minutes: 30);

  /// Default time-to-live for anime enrichments (24 hours).
  static const Duration defaultAnimeTtl = Duration(hours: 24);

  final FrameCacheDatabase _database;
  final DateTime Function() _clock;

  /// Time-to-live duration for cached show metadata entries.
  final Duration showTtl;

  /// Time-to-live duration for cached season detail entries.
  final Duration seasonTtl;

  /// Time-to-live duration for cached anime enrichment entries.
  final Duration animeTtl;

  /// The underlying Drift SQLite database.
  FrameCacheDatabase get database => _database;

  /// The clock provider returning the current timestamp.
  DateTime Function() get clock => _clock;

  // ===========================================================================
  // Cached Shows (24h TTL)
  // ===========================================================================

  /// Retrieves a cached show metadata entry by [seriesId].
  ///
  /// If [locale] is specified and differs from the cached entry's locale,
  /// returns `null` to avoid displaying mismatched language content.
  Future<CacheEntry<String>?> getShow(String seriesId, {String? locale}) async {
    final row = await (_database.select(
      _database.cachedShows,
    )..where((tbl) => tbl.seriesId.equals(seriesId))).getSingleOrNull();

    if (row == null) return null;
    if (locale != null && row.locale != locale) return null;

    final isExpired =
        _clock().toUtc().difference(row.cachedAt.toUtc()) >= showTtl;

    return CacheEntry<String>(
      payloadJson: row.payloadJson,
      cachedAt: row.cachedAt.toUtc(),
      isExpired: isExpired,
      data: row.payloadJson,
    );
  }

  /// Inserts or updates a show metadata entry in the cache.
  Future<void> upsertShow(
    String seriesId,
    String payloadJson, {
    String locale = 'en',
  }) async {
    final now = _clock().toUtc();
    await _database
        .into(_database.cachedShows)
        .insertOnConflictUpdate(
          CachedShowsCompanion.insert(
            seriesId: seriesId,
            locale: locale,
            payloadJson: payloadJson,
            cachedAt: now,
          ),
        );
  }

  /// Inserts or updates multiple show metadata entries in a single batch.
  Future<void> upsertShows(
    Map<String, String> entries, {
    String locale = 'en',
  }) async {
    if (entries.isEmpty) return;

    final now = _clock().toUtc();
    await _database.batch((batch) {
      for (final entry in entries.entries) {
        batch.insert(
          _database.cachedShows,
          CachedShowsCompanion.insert(
            seriesId: entry.key,
            locale: locale,
            payloadJson: entry.value,
            cachedAt: now,
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
  }

  /// Deletes a cached show metadata entry by [seriesId].
  Future<int> invalidateShow(String seriesId) async {
    return await (_database.delete(
      _database.cachedShows,
    )..where((tbl) => tbl.seriesId.equals(seriesId))).go();
  }

  // ===========================================================================
  // Cached Seasons (30m TTL)
  // ===========================================================================

  /// Formats the canonical primary key for [CachedSeasons].
  static String formatSeasonCacheKey(
    String seriesId,
    int seasonNumber, [
    String locale = 'en',
  ]) => '${seriesId}_S${seasonNumber}_$locale';

  /// Retrieves a cached season details entry.
  Future<CacheEntry<String>?> getSeason(
    String seriesId,
    int seasonNumber, {
    String locale = 'en',
  }) async {
    final cacheKey = formatSeasonCacheKey(seriesId, seasonNumber, locale);
    final row = await (_database.select(
      _database.cachedSeasons,
    )..where((tbl) => tbl.cacheKey.equals(cacheKey))).getSingleOrNull();

    if (row == null) return null;

    final isExpired =
        _clock().toUtc().difference(row.cachedAt.toUtc()) >= seasonTtl;

    return CacheEntry<String>(
      payloadJson: row.payloadJson,
      cachedAt: row.cachedAt.toUtc(),
      isExpired: isExpired,
      data: row.payloadJson,
    );
  }

  /// Inserts or updates a season details entry in the cache.
  Future<void> upsertSeason(
    String seriesId,
    int seasonNumber,
    String payloadJson, {
    String locale = 'en',
  }) async {
    final now = _clock().toUtc();
    final cacheKey = formatSeasonCacheKey(seriesId, seasonNumber, locale);
    await _database
        .into(_database.cachedSeasons)
        .insertOnConflictUpdate(
          CachedSeasonsCompanion.insert(
            cacheKey: cacheKey,
            seriesId: seriesId,
            seasonNumber: seasonNumber,
            payloadJson: payloadJson,
            cachedAt: now,
          ),
        );
  }

  /// Deletes a specific cached season entry.
  Future<int> invalidateSeason(
    String seriesId,
    int seasonNumber, {
    String locale = 'en',
  }) async {
    final cacheKey = formatSeasonCacheKey(seriesId, seasonNumber, locale);
    return await (_database.delete(
      _database.cachedSeasons,
    )..where((tbl) => tbl.cacheKey.equals(cacheKey))).go();
  }

  /// Deletes all cached seasons for a given [seriesId].
  Future<int> invalidateSeasonsForShow(String seriesId) async {
    return await (_database.delete(
      _database.cachedSeasons,
    )..where((tbl) => tbl.seriesId.equals(seriesId))).go();
  }

  // ===========================================================================
  // Cached Anime Enrichments (24h TTL)
  // ===========================================================================

  /// Retrieves a cached AniList enrichment entry by [seriesId].
  Future<CacheEntry<String>?> getAnimeEnrichment(String seriesId) async {
    final row = await (_database.select(
      _database.cachedAnimeEnrichments,
    )..where((tbl) => tbl.seriesId.equals(seriesId))).getSingleOrNull();

    if (row == null) return null;

    final isExpired =
        _clock().toUtc().difference(row.cachedAt.toUtc()) >= animeTtl;

    return CacheEntry<String>(
      payloadJson: row.payloadJson,
      cachedAt: row.cachedAt.toUtc(),
      isExpired: isExpired,
      data: row.payloadJson,
    );
  }

  /// Inserts or updates an anime enrichment entry in the cache.
  Future<void> upsertAnimeEnrichment(
    String seriesId,
    String payloadJson,
  ) async {
    final now = _clock().toUtc();
    await _database
        .into(_database.cachedAnimeEnrichments)
        .insertOnConflictUpdate(
          CachedAnimeEnrichmentsCompanion.insert(
            seriesId: seriesId,
            payloadJson: payloadJson,
            cachedAt: now,
          ),
        );
  }

  /// Deletes a cached anime enrichment entry by [seriesId].
  Future<int> invalidateAnimeEnrichment(String seriesId) async {
    return await (_database.delete(
      _database.cachedAnimeEnrichments,
    )..where((tbl) => tbl.seriesId.equals(seriesId))).go();
  }

  // ===========================================================================
  // Saved Accounts CRUD (Multi-Account Switcher)
  // ===========================================================================

  /// Returns all saved accounts ordered by most recently signed in first.
  Future<List<SavedAccountRecord>> getSavedAccounts() async {
    final query = _database.select(_database.savedAccounts)
      ..orderBy([
        (tbl) => OrderingTerm(
          expression: tbl.lastSignedInAt,
          mode: OrderingMode.desc,
        ),
      ]);
    final rows = await query.get();
    return rows.map((r) => r.toRecord()).toList();
  }

  /// Watches all saved accounts ordered by most recently signed in first.
  Stream<List<SavedAccountRecord>> watchSavedAccounts() {
    final query = _database.select(_database.savedAccounts)
      ..orderBy([
        (tbl) => OrderingTerm(
          expression: tbl.lastSignedInAt,
          mode: OrderingMode.desc,
        ),
      ]);
    return query.watch().map((rows) => rows.map((r) => r.toRecord()).toList());
  }

  /// Retrieves a specific saved account by [uid], or `null` if not found.
  Future<SavedAccountRecord?> getSavedAccount(String uid) async {
    final row = await (_database.select(
      _database.savedAccounts,
    )..where((tbl) => tbl.uid.equals(uid))).getSingleOrNull();
    return row?.toRecord();
  }

  /// Inserts or updates a saved account record.
  Future<void> upsertSavedAccount(SavedAccountRecord account) async {
    await _database
        .into(_database.savedAccounts)
        .insertOnConflictUpdate(
          SavedAccountsCompanion.insert(
            uid: account.uid,
            email: account.email,
            displayName: Value(account.displayName),
            photoUrl: Value(account.photoUrl),
            providerId: account.providerId,
            lastSignedInAt: account.lastSignedInAt.toUtc(),
          ),
        );
  }

  /// Removes a saved account by [uid].
  Future<int> removeSavedAccount(String uid) async {
    return await (_database.delete(
      _database.savedAccounts,
    )..where((tbl) => tbl.uid.equals(uid))).go();
  }

  // ===========================================================================
  // Pruning and Cleanup
  // ===========================================================================

  /// Deletes all cached show, season, and anime entries that have expired.
  ///
  /// Note: [SavedAccounts] entries are persistent credentials and are never
  /// pruned by this operation.
  Future<int> pruneExpired({
    Duration? showTtl,
    Duration? seasonTtl,
    Duration? animeTtl,
  }) async {
    final now = _clock().toUtc();
    final showCutoff = now.subtract(showTtl ?? this.showTtl);
    final seasonCutoff = now.subtract(seasonTtl ?? this.seasonTtl);
    final animeCutoff = now.subtract(animeTtl ?? this.animeTtl);

    final showsDeleted = await (_database.delete(
      _database.cachedShows,
    )..where((tbl) => tbl.cachedAt.isSmallerThanValue(showCutoff))).go();

    final seasonsDeleted = await (_database.delete(
      _database.cachedSeasons,
    )..where((tbl) => tbl.cachedAt.isSmallerThanValue(seasonCutoff))).go();

    final animeDeleted = await (_database.delete(
      _database.cachedAnimeEnrichments,
    )..where((tbl) => tbl.cachedAt.isSmallerThanValue(animeCutoff))).go();

    return showsDeleted + seasonsDeleted + animeDeleted;
  }

  /// Deletes all cached show, season, and anime enrichment rows.
  Future<void> clearCache() async {
    await _database.delete(_database.cachedShows).go();
    await _database.delete(_database.cachedSeasons).go();
    await _database.delete(_database.cachedAnimeEnrichments).go();
  }

  /// Deletes all rows across all tables, including saved accounts.
  Future<void> clearAll() async {
    await clearCache();
    await _database.delete(_database.savedAccounts).go();
  }

  /// Closes the underlying database connection.
  Future<void> close() => _database.close();
}
