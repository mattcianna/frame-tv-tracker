import Bottleneck from 'bottleneck';
import { request } from 'undici';
import { defineSecret } from 'firebase-functions/params';
import * as logger from 'firebase-functions/logger';
import { CONFIG } from '../config';

export const tmdbSecret = defineSecret('TMDB_READ_ACCESS_TOKEN');

export interface TmdbEpisodeInfo {
  id: number;
  name: string;
  overview?: string;
  air_date: string; // YYYY-MM-DD
  episode_number: number;
  season_number: number;
  episode_type?: string;
  runtime?: number | null;
  still_path?: string | null;
  vote_average?: number;
}

export interface TmdbNextEpisodeInfo {
  id: number;
  name: string;
  air_date: string;
  episode_number: number;
  season_number: number;
}

export interface TmdbTvDetails {
  id: number;
  name: string;
  original_name?: string;
  status: string;
  number_of_episodes: number;
  number_of_seasons: number;
  last_episode_to_air: TmdbEpisodeInfo | null;
  next_episode_to_air: TmdbNextEpisodeInfo | null;
}

/**
 * Parses episode key 'S<season>E<episode>' into numeric season and episode numbers.
 */
export function parseEpisodeKey(key?: string | null): { season: number; episode: number } | null {
  if (!key) return null;
  const match = key.trim().match(/^[Ss](\d+)[Ee](\d+)$/);
  if (!match) return null;
  return {
    season: parseInt(match[1], 10),
    episode: parseInt(match[2], 10),
  };
}

/**
 * Natural comparison for episode keys 'S<season>E<episode>'.
 * Returns:
 *   negative if a < b
 *   positive if a > b
 *   0 if equal
 */
export function compareEpisodeKeys(a?: string | null, b?: string | null): number {
  if (!a && !b) return 0;
  if (!a) return -1;
  if (!b) return 1;

  const pa = parseEpisodeKey(a);
  const pb = parseEpisodeKey(b);

  if (pa && pb) {
    if (pa.season !== pb.season) return pa.season - pb.season;
    return pa.episode - pb.episode;
  }
  if (pa) return 1;
  if (pb) return -1;
  return a.localeCompare(b);
}

/**
 * Formats season and episode numbers to canonical 'S<season>E<episode>' key.
 */
export function formatEpisodeKey(seasonNumber: number, episodeNumber: number): string {
  return `S${seasonNumber}E${episodeNumber}`;
}

/**
 * Checks whether an episode with air_date (YYYY-MM-DD) aired within the lookback window.
 * Allows up to 36 hours into the future to account for worldwide timezone differences.
 */
export function isEpisodeWithinLookback(airDateStr?: string | null, lookbackHours: number = 24): boolean {
  if (!airDateStr || airDateStr.trim().length === 0) return false;

  const airEpoch = new Date(`${airDateStr.trim()}T00:00:00Z`).getTime();
  if (isNaN(airEpoch)) return false;

  const now = Date.now();
  const windowStart = now - lookbackHours * 3600 * 1000;
  const windowEnd = now + 36 * 3600 * 1000;

  return airEpoch >= windowStart && airEpoch <= windowEnd;
}

export class TmdbClient {
  private limiter: Bottleneck;

  constructor() {
    this.limiter = new Bottleneck({
      maxConcurrent: 5,
      minTime: CONFIG.tmdb.minTimeBetweenRequestsMs,
      reservoir: CONFIG.tmdb.maxRequestsPer10Seconds,
      reservoirRefreshInterval: 10 * 1000,
      reservoirRefreshAmount: CONFIG.tmdb.maxRequestsPer10Seconds,
    });

    this.limiter.on('failed', async (error, jobInfo) => {
      logger.warn(`TMDB request failed (attempt ${jobInfo.retryCount + 1}):`, error);
      if (jobInfo.retryCount < 3) {
        return 1000 * Math.pow(2, jobInfo.retryCount);
      }
      return undefined;
    });
  }

  /**
   * Resolves the TMDB Bearer access token from Secret Manager or environment fallback.
   */
  public getAccessToken(): string {
    try {
      const val = tmdbSecret.value();
      if (val && val.trim().length > 0) return val.trim();
    } catch {
      // Secret value may not be bound in local emulator
    }
    return process.env.TMDB_READ_ACCESS_TOKEN?.trim() || '';
  }

  /**
   * Fetches TV series details from TMDB /3/tv/{seriesId}?language={preferredContentLocale}.
   */
  public async getTvDetails(
    seriesId: string,
    preferredContentLocale: string = CONFIG.tmdb.defaultLanguage,
  ): Promise<TmdbTvDetails | null> {
    const token = this.getAccessToken();
    if (!token) {
      logger.warn('TMDB_READ_ACCESS_TOKEN is not configured. Skipping TMDB fetch.');
      return null;
    }

    const lang = preferredContentLocale || CONFIG.tmdb.defaultLanguage;
    const url = `${CONFIG.tmdb.baseUrl}/tv/${encodeURIComponent(seriesId)}?language=${encodeURIComponent(lang)}`;

    return this.limiter.schedule(async () => {
      logger.debug(`Fetching TMDB TV details for series ${seriesId} (lang: ${lang})`);
      const response = await request(url, {
        method: 'GET',
        headers: {
          Authorization: `Bearer ${token}`,
          Accept: 'application/json',
          'User-Agent': 'Frame/0.1.0 (https://github.com/mattcianna/frame)',
        },
      });

      if (response.statusCode === 404) {
        logger.info(`Series ID ${seriesId} not found on TMDB.`);
        return null;
      }

      if (response.statusCode !== 200) {
        const bodyText = await response.body.text();
        throw new Error(
          `TMDB API returned HTTP ${response.statusCode} for series ${seriesId}: ${bodyText}`,
        );
      }

      const data = (await response.body.json()) as TmdbTvDetails;
      return data;
    });
  }
}
