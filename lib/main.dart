import 'dart:async';

import 'package:frame/bootstrap.dart';
import 'package:frame/firebase_options.dart';

void main() {
  unawaited(
    bootstrap(defaultUseFirebaseEmulator: !DefaultFirebaseOptions.isConfigured),
  );
}
