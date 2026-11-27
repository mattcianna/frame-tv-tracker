import * as admin from 'firebase-admin';
import * as logger from 'firebase-functions/logger';
import { CONFIG } from '../config';
import { formatEpisodeNotification } from './i18n';

export interface EpisodeNotificationPayload {
  seriesId: string;
  seriesTitle: string;
  episodeKey: string;
  episodeName?: string | null;
  uiLocale: string;
}

export interface MulticastResult {
  successCount: number;
  failureCount: number;
  emulatorSimulated: number;
  prunedTokens: Array<{ uid: string; deviceId: string }>;
}

export class NotificationService {
  private messaging: admin.messaging.Messaging;
  private db: admin.firestore.Firestore;

  constructor(messaging: admin.messaging.Messaging, db: admin.firestore.Firestore) {
    this.messaging = messaging;
    this.db = db;
  }

  /**
   * Dispatches FCM multicast notification to registered devices and cleans up invalid tokens.
   */
  public async sendMulticastNotification(
    userTokens: Array<{ uid: string; token: string; deviceId: string }>,
    payload: EpisodeNotificationPayload,
  ): Promise<MulticastResult> {
    if (userTokens.length === 0) {
      return { successCount: 0, failureCount: 0, emulatorSimulated: 0, prunedTokens: [] };
    }

    const { title, body } = formatEpisodeNotification(
      payload.uiLocale,
      payload.seriesTitle,
      payload.episodeKey,
      payload.episodeName,
    );

    const deepLinkRoute = `/series/${payload.seriesId}`;
    const tokens = userTokens.map((t) => t.token);
    let totalSuccess = 0;
    let totalFailure = 0;
    let totalSimulated = 0;
    const tokensToDelete: Array<{ uid: string; deviceId: string }> = [];

    // Chunk tokens into batches of <= 500 for FCM sendEachForMulticast
    for (let i = 0; i < tokens.length; i += CONFIG.fcm.maxMulticastBatchSize) {
      const chunkTokens = tokens.slice(i, i + CONFIG.fcm.maxMulticastBatchSize);
      const chunkRefs = userTokens.slice(i, i + CONFIG.fcm.maxMulticastBatchSize);

      const message: admin.messaging.MulticastMessage = {
        tokens: chunkTokens,
        notification: {
          title,
          body,
        },
        data: {
          seriesId: payload.seriesId,
          episodeKey: payload.episodeKey,
          episodeName: payload.episodeName || '',
          route: deepLinkRoute,
          click_action: 'FLUTTER_NOTIFICATION_CLICK',
        },
        android: {
          priority: 'high',
          notification: {
            channelId: CONFIG.fcm.channelId,
            color: CONFIG.fcm.accentColor, // #FBBF24 Frame Electric Amber
            clickAction: 'FLUTTER_NOTIFICATION_CLICK',
          },
        },
        apns: {
          payload: {
            aps: {
              alert: { title, body },
              sound: 'default',
              badge: 1,
            },
          },
        },
      };

      try {
        const response = await this.messaging.sendEachForMulticast(message);
        totalSuccess += response.successCount;
        totalFailure += response.failureCount;

        response.responses.forEach((resp, index) => {
          if (!resp.success) {
            const error = resp.error;
            const ref = chunkRefs[index];
            logger.warn(
              `FCM delivery failure for user ${ref.uid}, device ${ref.deviceId}: ${error?.code}`,
            );

            // Check for invalid or unregistered registration tokens
            if (
              error?.code === 'messaging/registration-token-not-registered' ||
              error?.code === 'messaging/invalid-registration-token' ||
              error?.code === 'messaging/invalid-argument'
            ) {
              tokensToDelete.push({ uid: ref.uid, deviceId: ref.deviceId });
            }
          }
        });
      } catch (err: any) {
        const isEmulator =
          process.env.FUNCTIONS_EMULATOR === 'true' ||
          Boolean(process.env.FIRESTORE_EMULATOR_HOST);
        const isInvalidArgument =
          err?.code === 'messaging/invalid-argument' ||
          err?.code === 'messaging/authentication-error' ||
          err?.message?.includes('credential') ||
          err?.message?.includes('project');

        if (isEmulator && isInvalidArgument) {
          logger.info(
            `FCM sendEachForMulticast simulated in emulator mode for ${chunkTokens.length} token(s). Payload: "${title}" - "${body}"`,
          );
          totalSimulated += chunkTokens.length;
        } else {
          logger.error('Unexpected FCM multicast dispatch failure:', err);
          totalFailure += chunkTokens.length;
        }
      }
    }

    // Prune stale device tokens from Firestore
    if (tokensToDelete.length > 0) {
      logger.info(`Pruning ${tokensToDelete.length} stale FCM device tokens from Firestore...`);
      for (const item of tokensToDelete) {
        try {
          await this.db.doc(`users/${item.uid}/devices/${item.deviceId}`).delete();
          logger.debug(`Deleted stale device token users/${item.uid}/devices/${item.deviceId}`);
        } catch (delErr) {
          logger.warn(`Failed to delete stale device token for ${item.uid}/${item.deviceId}:`, delErr);
        }
      }
    }

    return {
      successCount: totalSuccess,
      failureCount: totalFailure,
      emulatorSimulated: totalSimulated,
      prunedTokens: tokensToDelete,
    };
  }
}
