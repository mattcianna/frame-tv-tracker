# Frame — TV Series & Anime Progress Tracker

**Frame** (`com.ciannavei.frame`) is an offline-first TV series and anime episode progress tracker for **Android** and **iOS**, built with **Flutter `3.47.9` / Dart `3.13.7`** using a **VGV 4-Layer Monorepo Architecture** (`Presentation → Bloc/Cubit → Repository → Data`).

---

## Features

- **Actionable Home & Countdown Rail**:
  - **Countdown**: Horizontal rail at the top of the Library home screen for `Watching` shows with an upcoming regular episode, season premiere, or AniList anime countdown, sorted soonest-first.
  - **Home Sections**: **To Watch** (with unwatched counts & 1-tap `Watch SxEy` actions), **Caught Up**, collapsible **Completed** (only for truly concluded series), and collapsible **On Hold / Dropped**.
- **3-State Broadcast Status Discrimination (`Ongoing` / `Unclear` / `Concluded`)**:
  - Combines **TMDB** (`status`, `type`, `in_production`), **AniList** (4-level recursive `SEQUEL` chain & manga/novel `ADAPTATION` relation), and **TVMaze** (`Running` / `To Be Determined` / `Ended`) so shows awaiting renewal show as **Unclear** (staying in *Caught Up* until confirmed) while confirmed upcoming sequels show as **Ongoing**.
- **First-Class Anime Tracking**:
  - Automatic anime detection (`Animation` genre `16` + `JP` / `ja`) enriched via **AniList GraphQL** with **Jikan v4** fallback.
  - Automatically splits TMDB single-season collapsed anime using TMDB Type-6 `"Seasons"` Episode Groups while preserving canonical TMDB keys under the hood.
  - Strictly excludes Season 0 Specials/OVAs from regular episode completion percentages and bulk regular-episode catch-up prompts.
- **Fast Series Detail & Bulk Catch-Up**:
  - Auto-expands the first regular season with unwatched episodes, blocks accidental marking of unaired episodes, displays streaming **Watch Providers** & **YouTube Trailers**, and supports atomic multi-episode **Bulk Catch-Up** (`WriteBatch`).
- **Multi-Account + Household Profiles**:
  - Saved-accounts switcher backed by SQLite (`Drift`) plus Netflix-style household profiles (`users/{uid}/profiles/{profileId}`) with independent watchlists, progress, watch history, avatars, and Kids Mode.
- **11-Language Localization (RTL-Safe) & Cinema Slate Design System**:
  - Localized across `en`, `zh`, `hi`, `es`, `fr`, `ar` (RTL), `bn`, `pt`, `ru`, `ja`, and `it`.
  - Material 3 **Cinema Slate & Electric Amber** light/dark themes in `packages/frame_ui`, targeting WCAG 2.2 Level AA contrast and `>= 48x48dp` touch targets.
- **Serverless Release Notifications**:
  - Node.js 22 Firebase Cloud Functions v2 (`checkDailyEpisodeReleases`, `deleteUserAccountData`, `onProfileDeleted`) with Firestore Security Rules and Firebase Secret Manager (`TMDB_READ_ACCESS_TOKEN`).

---

## Architecture (VGV 4-Layer Monorepo)

- **Presentation**: `lib/app/`, `lib/features/{auth,search,library,show_progress,history,settings}/`, `packages/frame_ui`
- **Repositories**: `packages/auth_repository`, `packages/shows_repository`, `packages/library_repository`, `packages/notifications_repository`
- **Data Clients**: `packages/tmdb_api_client`, `packages/anime_api_client`, `packages/frame_cache_client`, `packages/firebase_auth_client`, `packages/firestore_library_client`
- **Firebase Backend**: `firebase/firestore.rules`, `firebase/firestore.indexes.json`, `firebase/functions/`, `firebase/scripts/seed_emulator.ts`

---

## Configuration & Running Locally

All API keys and Firebase configurations are **externalized** — no personal credentials or `google-services.json` / `GoogleService-Info.plist` files are committed.

### Option A: Local Firebase Emulator Suite (Zero Firebase Setup)

Start the local Auth, Firestore, and Functions emulators with the sample seed script:

```bash
cd firebase
npm --prefix functions install && npm --prefix functions run build
npm --prefix scripts install
firebase emulators:start --only auth,firestore,functions --project demo-frame &
npx tsx scripts/seed_emulator.ts
cd ..

flutter pub get
flutter gen-l10n
flutter run --flavor development -t lib/main_development.dart \
  --dart-define=USE_FIREBASE_EMULATOR=true \
  --dart-define=TMDB_READ_ACCESS_TOKEN=YOUR_TMDB_V4_READ_ACCESS_TOKEN
```

### Option B: Connect Your Own Firebase Project & TMDB Account

1. **Create a Firebase project** with Email/Password Auth, Google Sign-In, Cloud Firestore, Cloud Messaging, and Cloud Functions v2 (Blaze plan required only for Cloud Functions deploys).
2. **Copy the template defines file** and fill in your credentials:
   ```bash
   cp .env.local.json.example .env.local.json
   ```
   Edit `.env.local.json` with your `TMDB_READ_ACCESS_TOKEN` / `TMDB_API_KEY` and Firebase app IDs/keys.
3. *(Optional)* Place platform config files in their gitignored paths (`android/app/google-services.json` is auto-detected by Gradle only if present; `ios/Runner/GoogleService-Info.plist` and `ios/Flutter/FirebaseLocal.xcconfig` for your Apple `DEVELOPMENT_TEAM` are also gitignored).
4. **Configure Firebase CLI & Cloud Functions secret**:
   ```bash
   cp firebase/.firebaserc.example firebase/.firebaserc
   # Replace YOUR_FIREBASE_PROJECT_ID inside firebase/.firebaserc

   cp firebase/functions/.secret.local.example firebase/functions/.secret.local
   # Add your TMDB_READ_ACCESS_TOKEN for local Functions emulation

   # For production Functions deployment:
   firebase functions:secrets:set TMDB_READ_ACCESS_TOKEN --project <your-firebase-project-id>
   ```
5. **Deploy Firestore rules, indexes, and Functions**:
   ```bash
   cd firebase
   npm --prefix functions run build
   firebase deploy --only firestore,functions --project <your-firebase-project-id>
   cd ..
   ```
6. **Run or build the Flutter app**:
   ```bash
   flutter pub get
   flutter gen-l10n
   flutter run --flavor production -t lib/main_production.dart --dart-define-from-file=.env.local.json
   ```

---

## Quality Gates

Every workspace package and the root application enforce strict formatting, static analysis (`very_good_analysis`), and automated tests:

```bash
# Root app
dart format --output=none --set-exit-if-changed lib test
dart analyze --fatal-infos --fatal-warnings
flutter test

# Example package check
(cd packages/shows_repository && dart analyze --fatal-infos --fatal-warnings && dart test)

# Cloud Functions
npm --prefix firebase/functions run build
```

---

## License

Released under the [MIT License](LICENSE).
