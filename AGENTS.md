# AGENTS.md — Frame (TV & Anime Tracker) Canonical Contract

## 1. Brand & Rebrand-Ready Identity
- **App Name**: `Frame` (centralized in `FrameBrand` in `packages/frame_ui/lib/src/constants/frame_brand.dart` and `appTitle` ARB key for instant rebranding)
- **Bundle / Application ID**: `com.ciannavei.frame` (flavors: `development` `.dev`, `staging` `.stg`, `production` base)
- **Theme ("Cinema Slate & Electric Amber")**:
  - Light (*Daylight Ticket Cream*): canvas `#FAF7F2`, surface `#FFFFFF`, container `#F3EFE6`, ink `#10131A`, primary Electric Amber `#B45309`, onPrimary `#FFFFFF`, tertiary Teal `#0F766E`.
  - Dark (*Theater OLED*): canvas `#0B0D12`, surface `#141821`, container `#1B202C`, ink `#F5F3EE`, primary Electric Amber `#FBBF24`, onPrimary `#271500`, tertiary Teal `#2DD4BF`.
  - Anime Accent Badge: `#DB2777` (light) / `#F472B6` (dark).
- **Target SDKs**: Flutter `3.47.9` / Dart `3.13.7` (`sdk: ^3.13.0`, `flutter: ">=3.47.9"`), `very_good_analysis: ^11.0.0`.
- **Lint Rules**: Use `.withValues(alpha: ...)` (never `.withOpacity`), `EdgeInsetsDirectional` / `BorderRadiusDirectional` / `AlignmentDirectional` (RTL-safe for Arabic `ar`!), `>= 48x48dp` interactive targets, WCAG 2.2 AA semantics.

## 2. VGV 4-Layer Monorepo Architecture
- Unidirectional dependencies: `Presentation -> Bloc/Cubit -> Repository -> Data`.
- Zero `flutter` imports in pure-Dart Data/Repository packages (`tmdb_api_client`, `anime_api_client`, `frame_cache_client`, `shows_repository`).
- Zero inter-repository imports.
- Barrel exports only (`package:<pkg>/<pkg>.dart`); never import `src/` externally.

## 3. Canonical Domain & Firestore Schema (Multi-Account + Household Profiles)
- **WatchStatus** enum & Firestore strings:
  - `WatchStatus.watching` -> `'Watching'`
  - `WatchStatus.planToWatch` -> `'Plan to Watch'`
  - `WatchStatus.completed` -> `'Completed'`
  - `WatchStatus.onHold` -> `'On Hold'`
  - `WatchStatus.dropped` -> `'Dropped'`
- **Episode Key Format**: `'S<seasonNumber>E<episodeNumber>'` (e.g., `'S1E1'`, `'S0E2'` for Specials/OVAs).
- **11 Supported UI Locales**: `['en', 'zh', 'hi', 'es', 'fr', 'ar', 'bn', 'pt', 'ru', 'ja', 'it']`.
- **Firestore Collections**:
  1. `users/{uid}`:
     `uid` (string, immutable, == uid), `email` (string), `displayName` (string?), `photoUrl` (string?), `uiLocale` (string in 11 locales), `preferredContentLocale` (string, e.g. `'en-US'`), `watchRegion` (string, 2-letter ISO e.g. `'US'`, `'IT'`), `notificationsEnabled` (bool), `activeProfileId` (string), `createdAt` (timestamp, immutable), `updatedAt` (timestamp).
  2. `users/{uid}/profiles/{profileId}` (Household Profiles):
     `profileId` (string, immutable, == profileId), `uid` (string, immutable, == uid), `name` (string, 1..40), `avatarColor` (string hex e.g. `'#B45309'`), `avatarIcon` (string key e.g. `'movie'`, `'tv'`, `'anime'`, `'star'`, `'bolt'`, `'face'`), `isKids` (bool), `createdAt` (timestamp, immutable), `updatedAt` (timestamp).
  3. `users/{uid}/devices/{deviceId}`:
     `token` (string, 32..500), `platform` (`'android' | 'ios'`), `uiLocale` (string in 11 locales), `updatedAt` (timestamp).
  4. `users/{uid}/profiles/{profileId}/library/{seriesId}`:
     `seriesId` (string, immutable, TMDB TV ID e.g. `'1396'`), `uid` (string, immutable), `profileId` (string, immutable), `title` (string, 1..300), `originalTitle` (string?), `posterPath` (string?), `backdropPath` (string?), `isAnime` (bool), `anilistId` (int?), `status` (`'Watching' | 'Plan to Watch' | 'Completed' | 'On Hold' | 'Dropped'`), `preferredContentLocale` (string, denormalized), `watchedEpisodes` (`list<string>`, max 5000, e.g. `['S1E1', 'S1E2']`), `watchedSeasons` (`list<string>`, max 200, e.g. `['1']`), `lastWatchedEpisode` (string? e.g. `'S1E2'`), `lastWatchedSeasonNumber` (int?), `lastWatchedEpisodeNumber` (int?), `latestKnownEpisodeKey` (string? e.g. `'S2E4'`), `latestKnownEpisodeName` (string?), `totalAiredEpisodes` (int?), `nextAirDate` (string?), `addedAt` (timestamp, immutable), `updatedAt` (timestamp).
  5. `users/{uid}/profiles/{profileId}/watch_history/{eventId}` (append-only immutable):
     `eventId` (string, immutable, == eventId), `uid` (string, immutable), `profileId` (string, immutable), `seriesId` (string, immutable), `seriesTitle` (string, immutable), `posterPath` (string?), `isAnime` (bool), `actionType` (`'episode_watched' | 'season_watched' | 'bulk_previous_watched'`), `episodeKeys` (`list<string>`, 1..500), `seasonNumber` (string?, required iff `season_watched`), `episodesCount` (int, 1..500, == `episodeKeys.size()`), `timestamp` (timestamp, immutable).

## 4. External APIs
- **TMDB v3/v4** (`https://api.themoviedb.org/3`, images `https://image.tmdb.org/t/p/`):
  - Auth via Bearer `TMDB_READ_ACCESS_TOKEN` (from `--dart-define` or Firebase Secret Manager; never committed).
  - Anime detection: genre `16` (Animation) AND (`origin_country` includes `'JP'` OR `original_language == 'ja'`).
- **AniList GraphQL** (`https://graphql.anilist.co`) + **Jikan v4** (`https://api.jikan.moe/v4`) fallback:
  - Enriches anime entries with `anilistId`, `malId`, `nativeTitle`, `romajiTitle`, `format`, `nextAiringEpisode`, `meanScore`, `studios`, `sequelIds`. Zero API key required.

## 5. Quality Gates
Every package & the root app must pass:
- `dart analyze --fatal-infos --fatal-warnings`
- `dart format --output=none --set-exit-if-changed .`
- `dart test` / `flutter test` (100% passing)
- `npm --prefix firebase/functions run build` (for Cloud Functions)
