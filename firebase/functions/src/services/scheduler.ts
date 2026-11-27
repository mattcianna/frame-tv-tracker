import * as admin from 'firebase-admin';
import * as logger from 'firebase-functions/logger';
import { TmdbClient, formatEpisodeKey, compareEpisodeKeys, isEpisodeWithinLookback } from './tmdb';
import { NotificationService } from './notification';
import { LibraryDocument, UserDocument, DeviceDocument } from '../types/firestore';
import { CONFIG } from '../config';

interface Subscriber {
  uid: string;
  profileId: string;
  libraryRef: admin.firestore.DocumentReference;
  title: string;
  watchedEpisodes: Set<string>;
  lastWatchedEpisode?: string | null;
  latestKnownEpisodeKey?: string | null;
}

interface SeriesGroup {
  seriesId: string;
  preferredContentLocale: string;
  subscribers: Subscriber[];
}

interface NotificationBatchGroup {
  seriesId: string;
  seriesTitle: string;
  episodeKey: string;
  episodeName?: string | null;
  uiLocale: string;
  userTokens: Array<{ uid: string; token: string; deviceId: string }>;
}

export interface SchedulerExecutionResult {
  seriesChecked: number;
  episodesFound: number;
  notificationsSent: number;
  emulatorSimulated: number;
}

export class NotificationScheduler {
  private db: admin.firestore.Firestore;
  private tmdb: TmdbClient;
  private notifications: NotificationService;

  constructor(
    db: admin.firestore.Firestore,
    tmdb: TmdbClient,
    notifications: NotificationService,
  ) {
    this.db = db;
    this.tmdb = tmdb;
    this.notifications = notifications;
  }

  /**
   * Primary entry point to scan watching series and notify users of newly aired episodes.
   */
  public async executeDailyCheck(options?: {
    lookbackHours?: number;
    dryRun?: boolean;
  }): Promise<SchedulerExecutionResult> {
    const lookbackHours = options?.lookbackHours ?? 24;
    const dryRun = options?.dryRun ?? false;

    logger.info(
      `Starting TV episode release check. Lookback: ${lookbackHours}h, dryRun: ${dryRun}`,
    );

    // 1. Query all library items where status == 'Watching' across all household profiles
    const librarySnapshot = await this.db
      .collectionGroup('library')
      .where('status', '==', 'Watching')
      .get();

    logger.info(`Found ${librarySnapshot.size} total active 'Watching' library entries.`);

    if (librarySnapshot.empty) {
      return { seriesChecked: 0, episodesFound: 0, notificationsSent: 0, emulatorSimulated: 0 };
    }

    // 2. Aggregate and deduplicate by (seriesId, preferredContentLocale)
    const seriesGroups = new Map<string, SeriesGroup>();

    for (const doc of librarySnapshot.docs) {
      const data = doc.data() as LibraryDocument;
      const seriesId = data.seriesId;
      const preferredContentLocale = data.preferredContentLocale || CONFIG.tmdb.defaultLanguage;
      const groupKey = `${seriesId}__${preferredContentLocale}`;

      let group = seriesGroups.get(groupKey);
      if (!group) {
        group = {
          seriesId,
          preferredContentLocale,
          subscribers: [],
        };
        seriesGroups.set(groupKey, group);
      }

      group.subscribers.push({
        uid: data.uid,
        profileId: data.profileId,
        libraryRef: doc.ref,
        title: data.title,
        watchedEpisodes: new Set(data.watchedEpisodes || []),
        lastWatchedEpisode: data.lastWatchedEpisode,
        latestKnownEpisodeKey: data.latestKnownEpisodeKey,
      });
    }

    logger.info(
      `Deduplicated ${librarySnapshot.size} library entries into ${seriesGroups.size} unique (series, locale) group(s).`,
    );

    let totalEpisodesFound = 0;
    let totalNotificationsSent = 0;
    let totalEmulatorSimulated = 0;

    const userProfiles = new Map<string, UserDocument | null>();
    const userDevices = new Map<string, Array<{ deviceId: string; token: string; uiLocale?: string }>>();
    const notificationGroups = new Map<string, NotificationBatchGroup>();
    const pendingLibraryUpdates: Array<{
      ref: admin.firestore.DocumentReference;
      episodeKey: string;
      episodeName?: string | null;
      totalAiredEpisodes?: number | null;
      nextAirDate?: string | null;
    }> = [];

    // 3. Process each series group
    for (const group of seriesGroups.values()) {
      try {
        const showDetails = await this.tmdb.getTvDetails(
          group.seriesId,
          group.preferredContentLocale,
        );

        if (!showDetails || !showDetails.last_episode_to_air) {
          continue;
        }

        const lastEpisode = showDetails.last_episode_to_air;
        const airedRecently = isEpisodeWithinLookback(lastEpisode.air_date, lookbackHours);

        if (!airedRecently) {
          continue;
        }

        totalEpisodesFound++;
        const episodeKey = formatEpisodeKey(lastEpisode.season_number, lastEpisode.episode_number);
        const episodeName = lastEpisode.name || null;

        logger.info(
          `New episode detected for series "${showDetails.name}" (${group.seriesId}): ${episodeKey} "${episodeName}" aired on ${lastEpisode.air_date}`,
        );

        // 4. Identify eligible subscribers
        for (const sub of group.subscribers) {
          // If already watched, skip notification
          if (sub.watchedEpisodes.has(episodeKey)) {
            continue;
          }

          // If watched beyond or at this episode, skip notification
          if (sub.lastWatchedEpisode && compareEpisodeKeys(sub.lastWatchedEpisode, episodeKey) >= 0) {
            continue;
          }

          // If latest known episode already matches or exceeds this episode, skip notification
          if (
            sub.latestKnownEpisodeKey &&
            compareEpisodeKeys(sub.latestKnownEpisodeKey, episodeKey) >= 0
          ) {
            continue;
          }

          // Fetch user profile if not cached
          let profile = userProfiles.get(sub.uid);
          if (profile === undefined) {
            const userSnap = await this.db.doc(`users/${sub.uid}`).get();
            if (userSnap.exists) {
              profile = userSnap.data() as UserDocument;
              userProfiles.set(sub.uid, profile);
            } else {
              profile = null;
              userProfiles.set(sub.uid, null);
            }
          }

          const notificationsEnabled = profile?.notificationsEnabled ?? true;
          const userUiLocale = profile?.uiLocale ?? 'en';

          if (notificationsEnabled && !dryRun) {
            // Fetch devices if not cached
            let devices = userDevices.get(sub.uid);
            if (!devices) {
              const devicesSnap = await this.db.collection(`users/${sub.uid}/devices`).get();
              devices = devicesSnap.docs.map((d) => {
                const devData = d.data() as DeviceDocument;
                return {
                  deviceId: d.id,
                  token: devData.token,
                  uiLocale: devData.uiLocale,
                };
              });
              userDevices.set(sub.uid, devices);
            }

            if (devices.length > 0) {
              for (const device of devices) {
                const targetLocale = device.uiLocale || userUiLocale || 'en';
                const notifGroupKey = `${group.seriesId}__${episodeKey}__${targetLocale}`;

                let notifGroup = notificationGroups.get(notifGroupKey);
                if (!notifGroup) {
                  notifGroup = {
                    seriesId: group.seriesId,
                    seriesTitle: sub.title || showDetails.name,
                    episodeKey,
                    episodeName,
                    uiLocale: targetLocale,
                    userTokens: [],
                  };
                  notificationGroups.set(notifGroupKey, notifGroup);
                }

                notifGroup.userTokens.push({
                  uid: sub.uid,
                  token: device.token,
                  deviceId: device.deviceId,
                });
              }
            }
          }

          // Queue library document update
          if (!dryRun) {
            pendingLibraryUpdates.push({
              ref: sub.libraryRef,
              episodeKey,
              episodeName,
              totalAiredEpisodes: showDetails.number_of_episodes || null,
              nextAirDate: showDetails.next_episode_to_air?.air_date || null,
            });
          }
        }
      } catch (seriesErr) {
        logger.error(`Error processing series ${group.seriesId}:`, seriesErr);
      }
    }

    // 5. Dispatch batched multicast notifications
    if (!dryRun && notificationGroups.size > 0) {
      logger.info(`Dispatching ${notificationGroups.size} aggregated notification groups via FCM.`);

      for (const group of notificationGroups.values()) {
        const result = await this.notifications.sendMulticastNotification(group.userTokens, {
          seriesId: group.seriesId,
          seriesTitle: group.seriesTitle,
          episodeKey: group.episodeKey,
          episodeName: group.episodeName,
          uiLocale: group.uiLocale,
        });

        totalNotificationsSent += result.successCount;
        totalEmulatorSimulated += result.emulatorSimulated;

        // Evict pruned tokens from userDevices cache
        if (result.prunedTokens.length > 0) {
          for (const pruned of result.prunedTokens) {
            const cached = userDevices.get(pruned.uid);
            if (cached) {
              userDevices.set(
                pruned.uid,
                cached.filter((d) => d.deviceId !== pruned.deviceId),
              );
            }
          }
        }
      }
    }

    // 6. Batch commit library updates (<= 490 ops per WriteBatch)
    if (!dryRun && pendingLibraryUpdates.length > 0) {
      logger.info(
        `Committing ${pendingLibraryUpdates.length} library progress updates in WriteBatch chunks.`,
      );

      for (let i = 0; i < pendingLibraryUpdates.length; i += CONFIG.firestore.maxBatchWriteSize) {
        const chunk = pendingLibraryUpdates.slice(i, i + CONFIG.firestore.maxBatchWriteSize);
        const batch = this.db.batch();

        for (const update of chunk) {
          batch.update(update.ref, {
            latestKnownEpisodeKey: update.episodeKey,
            latestKnownEpisodeName: update.episodeName,
            ...(update.totalAiredEpisodes !== null && update.totalAiredEpisodes !== undefined
              ? { totalAiredEpisodes: update.totalAiredEpisodes }
              : {}),
            ...(update.nextAirDate !== null && update.nextAirDate !== undefined
              ? { nextAirDate: update.nextAirDate }
              : {}),
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          });
        }

        await batch.commit();
      }
    }

    logger.info(
      `Daily check finished. Series checked: ${seriesGroups.size}, Episodes found: ${totalEpisodesFound}, Notifications sent: ${totalNotificationsSent}, Simulated in emulator: ${totalEmulatorSimulated}`,
    );

    return {
      seriesChecked: seriesGroups.size,
      episodesFound: totalEpisodesFound,
      notificationsSent: totalNotificationsSent,
      emulatorSimulated: totalEmulatorSimulated,
    };
  }
}
