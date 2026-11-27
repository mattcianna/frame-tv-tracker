import 'package:drift/drift.dart';

part 'frame_cache_database.g.dart';

// coverage:ignore-start

/// Table definition for caching TMDB show metadata payloads.
///
/// Stores raw JSON payloads mapped to their unique TMDB [seriesId].
/// Canonical TTL is 24 hours.
class CachedShows extends Table {
  /// Unique TMDB series ID (e.g. `'1396'`).
  TextColumn get seriesId => text()();

  /// Language code / locale of the cached payload (e.g. `'en-US'`).
  TextColumn get locale => text()();

  /// Raw JSON string representing the show details payload.
  TextColumn get payloadJson => text()();

  /// Timestamp when this entry was written or refreshed.
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {seriesId};
}

/// Table definition for caching TMDB season metadata and episode lists.
///
/// Partitioned by primary key [cacheKey]
/// (e.g. `'${seriesId}_S${seasonNumber}_$locale'`).
/// Canonical TTL is 30 minutes.
class CachedSeasons extends Table {
  /// Unique cache key formatted as `'${seriesId}_S${seasonNumber}_$locale'`.
  TextColumn get cacheKey => text()();

  /// TMDB series ID (e.g. `'1396'`).
  TextColumn get seriesId => text()();

  /// Season number (e.g. `1`, `0` for Specials).
  IntColumn get seasonNumber => integer()();

  /// Raw JSON string representing the season details payload.
  TextColumn get payloadJson => text()();

  /// Timestamp when this entry was written or refreshed.
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {cacheKey};
}

/// Table definition for caching AniList anime enrichment payloads.
///
/// Stores raw JSON payloads mapped to their unique TMDB [seriesId].
/// Canonical TTL is 24 hours.
class CachedAnimeEnrichments extends Table {
  /// Unique TMDB series ID.
  TextColumn get seriesId => text()();

  /// Raw JSON string representing AniList enrichment payload.
  TextColumn get payloadJson => text()();

  /// Timestamp when this entry was written or refreshed.
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {seriesId};
}

/// Table definition for locally stored accounts enabling instant
/// multi-account switching.
@DataClassName('SavedAccountEntry')
class SavedAccounts extends Table {
  /// Unique Firebase Auth user ID.
  TextColumn get uid => text()();

  /// User's email address.
  TextColumn get email => text()();

  /// User's display name.
  TextColumn get displayName => text().nullable()();

  /// URL pointing to the user's avatar.
  TextColumn get photoUrl => text().nullable()();

  /// Firebase Auth provider ID (e.g. `'password'`, `'google.com'`).
  TextColumn get providerId => text()();

  /// Timestamp of the last successful sign-in on this device.
  DateTimeColumn get lastSignedInAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {uid};
}

// coverage:ignore-end

/// The Drift SQLite database powering Frame's local offline-first cache.
@DriftDatabase(
  tables: [CachedShows, CachedSeasons, CachedAnimeEnrichments, SavedAccounts],
)
class FrameCacheDatabase extends _$FrameCacheDatabase {
  /// Creates a [FrameCacheDatabase] using the provided [e] executor and
  /// an optional [clock] for deterministic testing.
  new(super.e, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  /// The clock provider returning the current timestamp.
  DateTime Function() get clock => _clock;

  @override
  int get schemaVersion => 1;
}
