import { Timestamp } from 'firebase-admin/firestore';

export type WatchStatus =
  | 'Watching'
  | 'Plan to Watch'
  | 'Completed'
  | 'On Hold'
  | 'Dropped';

export type SupportedLocale =
  | 'en'
  | 'zh'
  | 'hi'
  | 'es'
  | 'fr'
  | 'ar'
  | 'bn'
  | 'pt'
  | 'ru'
  | 'ja'
  | 'it';

export interface UserDocument {
  uid: string;
  email: string;
  displayName?: string | null;
  photoUrl?: string | null;
  uiLocale: SupportedLocale;
  preferredContentLocale: string;
  watchRegion: string;
  notificationsEnabled: boolean;
  activeProfileId: string;
  createdAt: Timestamp;
  updatedAt: Timestamp;
}

export interface ProfileDocument {
  profileId: string;
  uid: string;
  name: string;
  avatarColor: string;
  avatarIcon: string;
  isKids: boolean;
  createdAt: Timestamp;
  updatedAt: Timestamp;
}

export interface DeviceDocument {
  token: string;
  platform: 'android' | 'ios';
  uiLocale: SupportedLocale;
  updatedAt: Timestamp;
}

export interface LibraryDocument {
  seriesId: string;
  uid: string;
  profileId: string;
  title: string;
  originalTitle?: string | null;
  posterPath?: string | null;
  backdropPath?: string | null;
  isAnime: boolean;
  anilistId?: number | null;
  status: WatchStatus;
  preferredContentLocale: string;
  watchedEpisodes: string[];
  watchedSeasons: string[];
  lastWatchedEpisode?: string | null;
  lastWatchedSeasonNumber?: number | null;
  lastWatchedEpisodeNumber?: number | null;
  latestKnownEpisodeKey?: string | null;
  latestKnownEpisodeName?: string | null;
  totalAiredEpisodes?: number | null;
  nextAirDate?: string | null;
  addedAt: Timestamp;
  updatedAt: Timestamp;
}

export interface WatchHistoryDocument {
  eventId: string;
  uid: string;
  profileId: string;
  seriesId: string;
  seriesTitle: string;
  posterPath?: string | null;
  isAnime: boolean;
  actionType: 'episode_watched' | 'season_watched' | 'bulk_previous_watched';
  episodeKeys: string[];
  seasonNumber?: string | null;
  episodesCount: number;
  timestamp: Timestamp;
}
