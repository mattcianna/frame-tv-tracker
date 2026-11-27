export const CONFIG = {
  tmdb: {
    baseUrl: 'https://api.themoviedb.org/3',
    maxRequestsPer10Seconds: 35,
    minTimeBetweenRequestsMs: 286,
    defaultLanguage: 'en-US',
  },
  fcm: {
    maxMulticastBatchSize: 500,
    channelId: 'frame_episode_releases',
    accentColor: '#FBBF24', // Frame Electric Amber
  },
  firestore: {
    maxBatchWriteSize: 490, // Margin below Firestore 500-op ceiling
  },
  scheduler: {
    region: 'europe-west1' as const,
    timeZone: 'UTC',
    defaultCronSchedule: '0 */2 * * *', // Every 2 hours UTC
    timeoutSeconds: 540,
    memory: '512MiB' as const,
  },
};
