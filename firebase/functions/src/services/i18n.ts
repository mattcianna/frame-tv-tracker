export interface EpisodeNotificationText {
  title: string;
  body: string;
}

type NotificationFormatter = (
  seriesTitle: string,
  episodeKey: string,
  episodeName?: string | null,
) => EpisodeNotificationText;

const formatters: Record<string, NotificationFormatter> = {
  en: (seriesTitle, episodeKey, episodeName) => ({
    title: 'Frame · New Episode Alert',
    body: episodeName && episodeName.trim().length > 0
      ? `${seriesTitle} ${episodeKey} "${episodeName}" is now streaming!`
      : `${seriesTitle} ${episodeKey} is now streaming!`,
  }),
  it: (seriesTitle, episodeKey, episodeName) => ({
    title: 'Frame · Nuovo Episodio',
    body: episodeName && episodeName.trim().length > 0
      ? `${seriesTitle} ${episodeKey} "${episodeName}" è ora disponibile!`
      : `${seriesTitle} ${episodeKey} è ora disponibile!`,
  }),
  es: (seriesTitle, episodeKey, episodeName) => ({
    title: 'Frame · Nuevo Episodio',
    body: episodeName && episodeName.trim().length > 0
      ? `¡${seriesTitle} ${episodeKey} "${episodeName}" ya está disponible!`
      : `¡${seriesTitle} ${episodeKey} ya está disponible!`,
  }),
  fr: (seriesTitle, episodeKey, episodeName) => ({
    title: 'Frame · Nouvel Épisode',
    body: episodeName && episodeName.trim().length > 0
      ? `${seriesTitle} ${episodeKey} « ${episodeName} » est maintenant disponible !`
      : `${seriesTitle} ${episodeKey} est maintenant disponible !`,
  }),
  pt: (seriesTitle, episodeKey, episodeName) => ({
    title: 'Frame · Novo Episódio',
    body: episodeName && episodeName.trim().length > 0
      ? `${seriesTitle} ${episodeKey} "${episodeName}" já está disponível!`
      : `${seriesTitle} ${episodeKey} já está disponível!`,
  }),
  ru: (seriesTitle, episodeKey, episodeName) => ({
    title: 'Frame · Новая серия',
    body: episodeName && episodeName.trim().length > 0
      ? `${seriesTitle} ${episodeKey} «${episodeName}» уже доступна!`
      : `${seriesTitle} ${episodeKey} уже доступна!`,
  }),
  zh: (seriesTitle, episodeKey, episodeName) => ({
    title: 'Frame · 新剧集提醒',
    body: episodeName && episodeName.trim().length > 0
      ? `《${seriesTitle}》${episodeKey} “${episodeName}” 现已上线！`
      : `《${seriesTitle}》${episodeKey} 现已上线！`,
  }),
  ja: (seriesTitle, episodeKey, episodeName) => ({
    title: 'Frame · 最新エピソード配信',
    body: episodeName && episodeName.trim().length > 0
      ? `『${seriesTitle}』${episodeKey}「${episodeName}」が配信開始されました！`
      : `『${seriesTitle}』${episodeKey}が配信開始されました！`,
  }),
  hi: (seriesTitle, episodeKey, episodeName) => ({
    title: 'Frame · नया एपिसोड अलर्ट',
    body: episodeName && episodeName.trim().length > 0
      ? `${seriesTitle} ${episodeKey} "${episodeName}" अब उपलब्ध है!`
      : `${seriesTitle} ${episodeKey} अब उपलब्ध है!`,
  }),
  bn: (seriesTitle, episodeKey, episodeName) => ({
    title: 'Frame · নতুন পর্বের বিজ্ঞপ্তি',
    body: episodeName && episodeName.trim().length > 0
      ? `${seriesTitle} ${episodeKey} "${episodeName}" এখন উপলব্ধ!`
      : `${seriesTitle} ${episodeKey} এখন উপলব্ধ!`,
  }),
  ar: (seriesTitle, episodeKey, episodeName) => ({
    title: 'Frame · حلقة جديدة متاحة',
    body: episodeName && episodeName.trim().length > 0
      ? `الحلقة ${episodeKey} من ${seriesTitle} "${episodeName}" متاحة الآن للمشاهدة!`
      : `الحلقة ${episodeKey} من ${seriesTitle} متاحة الآن للمشاهدة!`,
  }),
};

export function formatEpisodeNotification(
  locale: string,
  seriesTitle: string,
  episodeKey: string,
  episodeName?: string | null,
): EpisodeNotificationText {
  const normalized = (locale || 'en').split(/[-_]/)[0].toLowerCase();
  const formatter = formatters[normalized] ?? formatters.en;
  return formatter(seriesTitle, episodeKey, episodeName);
}
