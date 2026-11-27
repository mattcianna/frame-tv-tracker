/// Centralized brand and design system constants for Frame.
library;

/// Rebrand-ready configuration and global brand constants for Frame.
///
/// Modifying these values allows instant white-labeling or rebranding
/// of the application.
abstract class FrameBrand {
  /// The canonical application name.
  static const String appName = 'Frame';

  /// The application / bundle identifier.
  static const String packageId = 'com.ciannavei.frame';

  /// Android FCM notification channel ID for new episode releases.
  static const String notificationChannelId = 'frame_episode_releases';

  /// Android FCM notification channel user-visible name.
  static const String notificationChannelName = 'Episode Releases';

  /// Android FCM notification channel description.
  static const String notificationChannelDescription =
      'Notifications for newly released TV & Anime episodes in your library.';

  /// Minimum interactive touch target dimension (in dp) per WCAG 2.2 AA.
  static const double minTouchTarget = 48;

  /// Default HTTP headers for network image requests.
  static const Map<String, String> defaultUserAgentHeaders = <String, String>{
    'User-Agent': 'Frame/0.1.0 (https://github.com/mattcianna/frame)',
  };

  /// Canonical User-Agent header value for Frame.
  static const String userAgent =
      'Frame/0.1.0 (https://github.com/mattcianna/frame)';
}

/// Minimum interactive touch target dimension (in dp) per WCAG 2.2 AA.
const double kFrameMinTouchTarget = FrameBrand.minTouchTarget;

/// Standard HTTP headers for network requests.
const Map<String, String> kFrameUserAgentHeaders =
    FrameBrand.defaultUserAgentHeaders;

/// Canonical User-Agent header value for Frame.
const String kFrameUserAgent = FrameBrand.userAgent;
