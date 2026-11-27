import * as admin from 'firebase-admin';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { onRequest, onCall, HttpsError } from 'firebase-functions/v2/https';
import { onDocumentDeleted } from 'firebase-functions/v2/firestore';
import * as logger from 'firebase-functions/logger';

import { CONFIG } from './config';
import { TmdbClient, tmdbSecret } from './services/tmdb';
import { NotificationService } from './services/notification';
import { NotificationScheduler } from './services/scheduler';

// Initialize Firebase Admin SDK
admin.initializeApp();
const db = admin.firestore();
const messaging = admin.messaging();

const tmdbClient = new TmdbClient();
const notificationService = new NotificationService(messaging, db);
const scheduler = new NotificationScheduler(db, tmdbClient, notificationService);

/**
 * Scheduled Cloud Function v2: Runs every 2 hours UTC.
 * Scans for new TV & Anime episode releases across all watching series and dispatches FCM notifications.
 */
export const checkDailyEpisodeReleases = onSchedule(
  {
    region: CONFIG.scheduler.region,
    schedule: CONFIG.scheduler.defaultCronSchedule,
    timeZone: CONFIG.scheduler.timeZone,
    timeoutSeconds: CONFIG.scheduler.timeoutSeconds,
    memory: CONFIG.scheduler.memory,
    secrets: [tmdbSecret],
  },
  async (event) => {
    logger.info('Scheduled episode release check triggered.', {
      scheduleTime: event.scheduleTime,
    });

    try {
      const stats = await scheduler.executeDailyCheck({ lookbackHours: 24, dryRun: false });
      logger.info('checkDailyEpisodeReleases completed successfully:', stats);
    } catch (error) {
      logger.error('Fatal error during checkDailyEpisodeReleases execution:', error);
      throw error;
    }
  },
);

/**
 * Manual HTTP Trigger for Local Emulator & Integration Testing.
 * Allows triggering the episode release check on demand with custom parameters.
 *
 * Query parameters:
 *  - lookbackHours: number (default: 24)
 *  - dryRun: boolean (default: false)
 */
export const triggerDailyCheckManual =
  process.env.FUNCTIONS_EMULATOR === 'true'
    ? onRequest(
        {
          region: CONFIG.scheduler.region,
          timeoutSeconds: 300,
          memory: '512MiB',
          secrets: [tmdbSecret],
        },
        async (req, res) => {
          logger.info('triggerDailyCheckManual invoked via HTTP.', { query: req.query });

          try {
            const lookbackHours = req.query.lookbackHours
              ? parseInt(req.query.lookbackHours as string, 10)
              : 24;
            const dryRun = req.query.dryRun === 'true';

            const stats = await scheduler.executeDailyCheck({ lookbackHours, dryRun });

            res.status(200).json({
              status: 'ok',
              seriesChecked: stats.seriesChecked,
              episodesFound: stats.episodesFound,
              notificationsSent: stats.notificationsSent,
              emulatorSimulated: stats.emulatorSimulated,
              timestamp: new Date().toISOString(),
              lookbackHours,
              dryRun,
            });
          } catch (error: any) {
            logger.error('Manual trigger failed:', error);
            res.status(500).json({
              status: 'error',
              message: error.message || 'Internal Server Error',
            });
          }
        },
      )
    : undefined;

/**
 * Callable Function v2: Permanently deletes all user account data across subcollections & Firebase Auth.
 * GDPR & App Store compliant account erasure.
 */
export const deleteUserAccountData = onCall(
  {
    region: CONFIG.scheduler.region,
  },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError(
        'unauthenticated',
        'Authentication is required to delete an account.',
      );
    }

    const uid = request.auth.uid;
    logger.info(`Starting permanent account data deletion for user: ${uid}`);

    try {
      // 1. Delete all device documents under users/{uid}/devices
      const devicesSnap = await db.collection(`users/${uid}/devices`).get();
      if (!devicesSnap.empty) {
        const batch = db.batch();
        devicesSnap.docs.forEach((doc) => batch.delete(doc.ref));
        await batch.commit();
        logger.info(`Deleted ${devicesSnap.size} device tokens for user ${uid}`);
      }

      // 2. Query and delete all profiles and their subcollections
      const profilesSnap = await db.collection(`users/${uid}/profiles`).get();
      for (const profileDoc of profilesSnap.docs) {
        const profileId = profileDoc.id;

        // Delete library subcollection
        const librarySnap = await db
          .collection(`users/${uid}/profiles/${profileId}/library`)
          .get();
        if (!librarySnap.empty) {
          for (let i = 0; i < librarySnap.docs.length; i += CONFIG.firestore.maxBatchWriteSize) {
            const chunk = librarySnap.docs.slice(i, i + CONFIG.firestore.maxBatchWriteSize);
            const batch = db.batch();
            chunk.forEach((d) => batch.delete(d.ref));
            await batch.commit();
          }
          logger.info(
            `Deleted ${librarySnap.size} library entries for profile ${profileId}`,
          );
        }

        // Delete watch_history subcollection
        const historySnap = await db
          .collection(`users/${uid}/profiles/${profileId}/watch_history`)
          .get();
        if (!historySnap.empty) {
          for (let i = 0; i < historySnap.docs.length; i += CONFIG.firestore.maxBatchWriteSize) {
            const chunk = historySnap.docs.slice(i, i + CONFIG.firestore.maxBatchWriteSize);
            const batch = db.batch();
            chunk.forEach((d) => batch.delete(d.ref));
            await batch.commit();
          }
          logger.info(
            `Deleted ${historySnap.size} watch history events for profile ${profileId}`,
          );
        }

        // Delete the profile document itself
        await profileDoc.ref.delete();
      }

      // 3. Delete the root user document
      await db.doc(`users/${uid}`).delete();
      logger.info(`Deleted root user document for ${uid}`);

      // 4. Delete the user from Firebase Auth
      try {
        await admin.auth().deleteUser(uid);
        logger.info(`Deleted Firebase Auth user: ${uid}`);
      } catch (authErr: any) {
        if (authErr.code !== 'auth/user-not-found') {
          logger.warn(`Failed to delete Firebase Auth user ${uid}:`, authErr);
        }
      }

      return {
        success: true,
        message: `Account and associated data for user ${uid} have been permanently deleted.`,
      };
    } catch (error: any) {
      logger.error(`Error deleting user data for ${uid}:`, error);
      throw new HttpsError(
        'internal',
        `Failed to delete user account: ${error.message || error}`,
      );
    }
  },
);

/**
 * Firestore Trigger v2: Automatically cascade-deletes library and watch_history subcollections
 * whenever a household profile document is deleted.
 */
export const onProfileDeleted = onDocumentDeleted(
  {
    document: 'users/{uid}/profiles/{profileId}',
    region: CONFIG.scheduler.region,
  },
  async (event) => {
    const { uid, profileId } = event.params;
    logger.info(
      `Profile deleted: users/${uid}/profiles/${profileId}. Cascade cleaning subcollections...`,
    );

    try {
      // 1. Delete library subcollection
      const librarySnap = await db
        .collection(`users/${uid}/profiles/${profileId}/library`)
        .get();
      if (!librarySnap.empty) {
        for (let i = 0; i < librarySnap.docs.length; i += CONFIG.firestore.maxBatchWriteSize) {
          const chunk = librarySnap.docs.slice(i, i + CONFIG.firestore.maxBatchWriteSize);
          const batch = db.batch();
          chunk.forEach((d) => batch.delete(d.ref));
          await batch.commit();
        }
        logger.info(
          `Cascade-deleted ${librarySnap.size} library entries for profile ${profileId}`,
        );
      }

      // 2. Delete watch_history subcollection
      const historySnap = await db
        .collection(`users/${uid}/profiles/${profileId}/watch_history`)
        .get();
      if (!historySnap.empty) {
        for (let i = 0; i < historySnap.docs.length; i += CONFIG.firestore.maxBatchWriteSize) {
          const chunk = historySnap.docs.slice(i, i + CONFIG.firestore.maxBatchWriteSize);
          const batch = db.batch();
          chunk.forEach((d) => batch.delete(d.ref));
          await batch.commit();
        }
        logger.info(
          `Cascade-deleted ${historySnap.size} watch history events for profile ${profileId}`,
        );
      }
    } catch (error) {
      logger.error(`Error during cascade cleanup for profile ${profileId}:`, error);
    }
  },
);

