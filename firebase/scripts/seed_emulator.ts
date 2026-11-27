import admin from 'firebase-admin';

// Point strictly to local emulators when running seed script
process.env.FIREBASE_AUTH_EMULATOR_HOST =
  process.env.FIREBASE_AUTH_EMULATOR_HOST || '127.0.0.1:9099';
process.env.FIRESTORE_EMULATOR_HOST =
  process.env.FIRESTORE_EMULATOR_HOST || '127.0.0.1:8080';

const TEST_UID = 'frame-test-uid-001';
const TEST_EMAIL = 'test@tvtracker.local';
const TEST_PASSWORD = 'FrameTest!2026#Dev';
const TEST_DISPLAY_NAME = 'Matteo Ciannavei';
const PROJECT_ID = process.env.GCLOUD_PROJECT || process.env.FIREBASE_PROJECT || 'demo-frame';

admin.initializeApp({
  projectId: PROJECT_ID,
});

const auth = admin.auth();
const db = admin.firestore();

async function seedAuthUser(): Promise<void> {
  console.log(`\n[1/6] Seeding Firebase Auth user: ${TEST_EMAIL}...`);

  try {
    const existing = await auth.getUser(TEST_UID);
    console.log(`User already exists with UID: ${existing.uid}. Updating password...`);
    await auth.updateUser(TEST_UID, {
      email: TEST_EMAIL,
      password: TEST_PASSWORD,
      displayName: TEST_DISPLAY_NAME,
      emailVerified: true,
    });
  } catch (err: any) {
    if (err.code === 'auth/user-not-found') {
      console.log(`Creating fresh user ${TEST_EMAIL} with UID: ${TEST_UID}...`);
      await auth.createUser({
        uid: TEST_UID,
        email: TEST_EMAIL,
        password: TEST_PASSWORD,
        displayName: TEST_DISPLAY_NAME,
        emailVerified: true,
      });
    } else {
      throw err;
    }
  }
  console.log('✅ Auth user ready.');
}

async function seedUserDocument(): Promise<void> {
  console.log(`\n[2/6] Seeding Firestore document: users/${TEST_UID}...`);

  const userRef = db.doc(`users/${TEST_UID}`);
  await userRef.set({
    uid: TEST_UID,
    email: TEST_EMAIL,
    displayName: TEST_DISPLAY_NAME,
    photoUrl: null,
    uiLocale: 'en',
    preferredContentLocale: 'en-US',
    watchRegion: 'US',
    notificationsEnabled: true,
    activeProfileId: 'profile-matteo-01',
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  console.log('✅ User document seeded.');
}

async function seedHouseholdProfiles(): Promise<void> {
  console.log(`\n[3/6] Seeding Household Profiles under users/${TEST_UID}/profiles/...`);

  // Profile 1: Matteo
  const matteoRef = db.doc(`users/${TEST_UID}/profiles/profile-matteo-01`);
  await matteoRef.set({
    profileId: 'profile-matteo-01',
    uid: TEST_UID,
    name: 'Matteo',
    avatarColor: '#B45309', // Frame Electric Amber
    avatarIcon: 'star',
    isKids: false,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  // Profile 2: Partner
  const partnerRef = db.doc(`users/${TEST_UID}/profiles/profile-partner-02`);
  await partnerRef.set({
    profileId: 'profile-partner-02',
    uid: TEST_UID,
    name: 'Partner',
    avatarColor: '#0F766E', // Frame Cinema Teal
    avatarIcon: 'movie',
    isKids: false,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  console.log('✅ Household profiles seeded (Matteo & Partner).');
}

async function seedDeviceTokens(): Promise<void> {
  console.log(`\n[4/6] Seeding test FCM device token...`);

  const deviceRef = db.doc(`users/${TEST_UID}/devices/pixel9_emulator_device_001`);
  await deviceRef.set({
    token: 'fcm-fake-test-token-pixel-9-frame-emulator-token-1234567890',
    platform: 'android',
    uiLocale: 'en',
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  console.log('✅ FCM device token seeded.');
}

async function seedLibraryDocuments(): Promise<void> {
  console.log(`\n[5/6] Seeding TV & Anime library entries across all 5 watch statuses...`);

  // 1. Severance (TMDB 95396) - TV - Status: Watching
  const severanceEpisodes = Array.from({ length: 9 }, (_, i) => `S1E${i + 1}`);
  const severanceRef = db.doc(
    `users/${TEST_UID}/profiles/profile-matteo-01/library/95396`,
  );
  await severanceRef.set({
    seriesId: '95396',
    uid: TEST_UID,
    profileId: 'profile-matteo-01',
    title: 'Severance',
    originalTitle: 'Severance',
    posterPath: '/42b45Ecrf2xV2dK4xU0R7KzXbKx.jpg',
    backdropPath: '/9xxLWtn8UzbD116Q7dD174y40.jpg',
    isAnime: false,
    anilistId: null,
    status: 'Watching',
    preferredContentLocale: 'en-US',
    watchedEpisodes: severanceEpisodes,
    watchedSeasons: ['1'],
    lastWatchedEpisode: 'S1E9',
    lastWatchedSeasonNumber: 1,
    lastWatchedEpisodeNumber: 9,
    latestKnownEpisodeKey: 'S2E1',
    latestKnownEpisodeName: 'Hello Ms. Cobel',
    totalAiredEpisodes: 19,
    nextAirDate: '2025-01-17',
    addedAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  // 2. Frieren: Beyond Journey's End (TMDB 209867) - Anime - Status: On Hold
  const frierenEpisodes = Array.from({ length: 16 }, (_, i) => `S1E${i + 1}`);
  const frierenRef = db.doc(
    `users/${TEST_UID}/profiles/profile-matteo-01/library/209867`,
  );
  await frierenRef.set({
    seriesId: '209867',
    uid: TEST_UID,
    profileId: 'profile-matteo-01',
    title: "Frieren: Beyond Journey's End",
    originalTitle: '葬送のフリーレン',
    posterPath: '/dqph0wJ1fT0Z86Kk1oE2d7i8r5P.jpg',
    backdropPath: '/20HgipaeOiN5b2bJvG8rUv2m9mN.jpg',
    isAnime: true,
    anilistId: 154587,
    status: 'On Hold',
    preferredContentLocale: 'en-US',
    watchedEpisodes: frierenEpisodes,
    watchedSeasons: ['1'],
    lastWatchedEpisode: 'S1E16',
    lastWatchedSeasonNumber: 1,
    lastWatchedEpisodeNumber: 16,
    latestKnownEpisodeKey: 'S1E28',
    latestKnownEpisodeName: 'It Would Be Embarrassing When We Met Again',
    totalAiredEpisodes: 28,
    nextAirDate: null,
    addedAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  // 3. Breaking Bad (TMDB 1396) - TV - Status: Completed
  const bbEpisodes: string[] = [];
  const bbSeasonCounts = [7, 13, 13, 13, 16];
  bbSeasonCounts.forEach((count, sIdx) => {
    const s = sIdx + 1;
    for (let e = 1; e <= count; e++) {
      bbEpisodes.push(`S${s}E${e}`);
    }
  });
  const bbRef = db.doc(
    `users/${TEST_UID}/profiles/profile-matteo-01/library/1396`,
  );
  await bbRef.set({
    seriesId: '1396',
    uid: TEST_UID,
    profileId: 'profile-matteo-01',
    title: 'Breaking Bad',
    originalTitle: 'Breaking Bad',
    posterPath: '/ztkUQFLlC19CCMYHW9o1zWhJRNq.jpg',
    backdropPath: '/9faGSFi5jam6pDWGNd0ip80ioSO.jpg',
    isAnime: false,
    anilistId: null,
    status: 'Completed',
    preferredContentLocale: 'en-US',
    watchedEpisodes: bbEpisodes,
    watchedSeasons: ['1', '2', '3', '4', '5'],
    lastWatchedEpisode: 'S5E16',
    lastWatchedSeasonNumber: 5,
    lastWatchedEpisodeNumber: 16,
    latestKnownEpisodeKey: 'S5E16',
    latestKnownEpisodeName: 'Felina',
    totalAiredEpisodes: 62,
    nextAirDate: null,
    addedAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  // 4. Dandadan (TMDB 240411) - Anime - Status: Plan to Watch
  const dandadanRef = db.doc(
    `users/${TEST_UID}/profiles/profile-matteo-01/library/240411`,
  );
  await dandadanRef.set({
    seriesId: '240411',
    uid: TEST_UID,
    profileId: 'profile-matteo-01',
    title: 'Dandadan',
    originalTitle: 'ダンダダン',
    posterPath: '/6DEjKsfqE2d5dG2gB0P3e4q8yKz.jpg',
    backdropPath: '/1884qB1Xv3Rk4mK1M3T5w7Y8p.jpg',
    isAnime: true,
    anilistId: 171018,
    status: 'Plan to Watch',
    preferredContentLocale: 'en-US',
    watchedEpisodes: [],
    watchedSeasons: [],
    lastWatchedEpisode: null,
    lastWatchedSeasonNumber: null,
    lastWatchedEpisodeNumber: null,
    latestKnownEpisodeKey: 'S1E12',
    latestKnownEpisodeName: 'Episode 12',
    totalAiredEpisodes: 12,
    nextAirDate: null,
    addedAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  // 5. Attack on Titan (TMDB 1429) - Anime - Status: Dropped
  const aotEpisodes = Array.from({ length: 25 }, (_, i) => `S1E${i + 1}`);
  const aotRef = db.doc(
    `users/${TEST_UID}/profiles/profile-matteo-01/library/1429`,
  );
  await aotRef.set({
    seriesId: '1429',
    uid: TEST_UID,
    profileId: 'profile-matteo-01',
    title: 'Attack on Titan',
    originalTitle: '進撃の巨人',
    posterPath: '/hTP1DtLGFamjfu8WqjnuQdP1n4i.jpg',
    backdropPath: '/8p22u2v4a3YgLqM0p5T9X7e5kR0.jpg',
    isAnime: true,
    anilistId: 16498,
    status: 'Dropped',
    preferredContentLocale: 'en-US',
    watchedEpisodes: aotEpisodes,
    watchedSeasons: ['1'],
    lastWatchedEpisode: 'S1E25',
    lastWatchedSeasonNumber: 1,
    lastWatchedEpisodeNumber: 25,
    latestKnownEpisodeKey: 'S4E28',
    latestKnownEpisodeName: 'The Dawn of Humanity',
    totalAiredEpisodes: 89,
    nextAirDate: null,
    addedAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  // Partner's library: Severance (Watching)
  const partnerSeveranceRef = db.doc(
    `users/${TEST_UID}/profiles/profile-partner-02/library/95396`,
  );
  await partnerSeveranceRef.set({
    seriesId: '95396',
    uid: TEST_UID,
    profileId: 'profile-partner-02',
    title: 'Severance',
    originalTitle: 'Severance',
    posterPath: '/42b45Ecrf2xV2dK4xU0R7KzXbKx.jpg',
    backdropPath: '/9xxLWtn8UzbD116Q7dD174y40.jpg',
    isAnime: false,
    anilistId: null,
    status: 'Watching',
    preferredContentLocale: 'en-US',
    watchedEpisodes: ['S1E1', 'S1E2', 'S1E3', 'S1E4'],
    watchedSeasons: [],
    lastWatchedEpisode: 'S1E4',
    lastWatchedSeasonNumber: 1,
    lastWatchedEpisodeNumber: 4,
    latestKnownEpisodeKey: 'S2E1',
    latestKnownEpisodeName: 'Hello Ms. Cobel',
    totalAiredEpisodes: 19,
    nextAirDate: '2025-01-17',
    addedAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  console.log('✅ Library entries seeded with 5 statuses (Watching, On Hold, Completed, Plan to Watch, Dropped).');
}

async function seedWatchHistoryEvents(): Promise<void> {
  console.log(`\n[6/6] Seeding Watch History append-only events...`);

  // Event 1: Single episode watched
  const event1Ref = db.doc(
    `users/${TEST_UID}/profiles/profile-matteo-01/watch_history/hist_event_001`,
  );
  await event1Ref.set({
    eventId: 'hist_event_001',
    uid: TEST_UID,
    profileId: 'profile-matteo-01',
    seriesId: '95396',
    seriesTitle: 'Severance',
    posterPath: '/42b45Ecrf2xV2dK4xU0R7KzXbKx.jpg',
    isAnime: false,
    actionType: 'episode_watched',
    episodeKeys: ['S1E9'],
    seasonNumber: null,
    episodesCount: 1,
    timestamp: admin.firestore.Timestamp.fromDate(new Date('2026-11-20T21:30:00Z')),
  });

  // Event 2: Whole season watched
  const event2Episodes = Array.from({ length: 16 }, (_, i) => `S5E${i + 1}`);
  const event2Ref = db.doc(
    `users/${TEST_UID}/profiles/profile-matteo-01/watch_history/hist_event_002`,
  );
  await event2Ref.set({
    eventId: 'hist_event_002',
    uid: TEST_UID,
    profileId: 'profile-matteo-01',
    seriesId: '1396',
    seriesTitle: 'Breaking Bad',
    posterPath: '/ztkUQFLlC19CCMYHW9o1zWhJRNq.jpg',
    isAnime: false,
    actionType: 'season_watched',
    episodeKeys: event2Episodes,
    seasonNumber: '5',
    episodesCount: 16,
    timestamp: admin.firestore.Timestamp.fromDate(new Date('2026-11-15T18:00:00Z')),
  });

  // Event 3: Bulk previous watched
  const event3Episodes = Array.from({ length: 10 }, (_, i) => `S1E${i + 1}`);
  const event3Ref = db.doc(
    `users/${TEST_UID}/profiles/profile-matteo-01/watch_history/hist_event_003`,
  );
  await event3Ref.set({
    eventId: 'hist_event_003',
    uid: TEST_UID,
    profileId: 'profile-matteo-01',
    seriesId: '209867',
    seriesTitle: "Frieren: Beyond Journey's End",
    posterPath: '/dqph0wJ1fT0Z86Kk1oE2d7i8r5P.jpg',
    isAnime: true,
    actionType: 'bulk_previous_watched',
    episodeKeys: event3Episodes,
    seasonNumber: null,
    episodesCount: 10,
    timestamp: admin.firestore.Timestamp.fromDate(new Date('2026-11-10T14:15:00Z')),
  });

  console.log('✅ Watch history events seeded.');
}

async function main(): Promise<void> {
  console.log('===============================================================');
  console.log('Frame Emulator Database Seeding Script');
  console.log(`Target Project: ${PROJECT_ID}`);
  console.log(`Auth Emulator: ${process.env.FIREBASE_AUTH_EMULATOR_HOST}`);
  console.log(`Firestore Emulator: ${process.env.FIRESTORE_EMULATOR_HOST}`);
  console.log('===============================================================');

  try {
    await seedAuthUser();
    await seedUserDocument();
    await seedHouseholdProfiles();
    await seedDeviceTokens();
    await seedLibraryDocuments();
    await seedWatchHistoryEvents();
    console.log('\n🎉 Emulator database seeding completed successfully!\n');
    process.exit(0);
  } catch (error) {
    console.error('\n❌ Seeding failed with error:', error);
    process.exit(1);
  }
}

main();
