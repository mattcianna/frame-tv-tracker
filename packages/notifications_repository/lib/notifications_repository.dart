/// Domain repository synchronizing FCM device tokens with Cloud Firestore.
library;

export 'package:firebase_messaging/firebase_messaging.dart'
    show AuthorizationStatus, NotificationSettings;

export 'src/notifications_failure.dart';
export 'src/notifications_repository.dart';
