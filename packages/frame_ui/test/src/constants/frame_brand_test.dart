import 'package:flutter_test/flutter_test.dart';
import 'package:frame_ui/frame_ui.dart';

void main() {
  group('FrameBrand', () {
    test('contains expected brand constants and can be customized', () {
      expect(FrameBrand.appName, equals('Frame'));
      expect(FrameBrand.packageId, equals('com.ciannavei.frame'));
      expect(
        FrameBrand.notificationChannelId,
        equals('frame_episode_releases'),
      );
      expect(FrameBrand.minTouchTarget, equals(48.0));
      expect(kFrameMinTouchTarget, equals(48.0));
      expect(kFrameUserAgentHeaders, isNotEmpty);
      expect(kFrameUserAgent, contains('Frame'));
    });
  });
}
