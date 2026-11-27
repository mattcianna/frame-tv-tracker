import 'package:auth_repository/auth_repository.dart';
import 'package:firebase_auth_client/firebase_auth_client.dart' as client;
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthFailure', () {
    test('maps InvalidCredentialsAuthFailure', () {
      const ex = client.InvalidCredentialsAuthFailure('bad creds');
      final failure = AuthFailure.fromAuthClientException(ex);
      expect(failure, isA<InvalidCredentialsFailure>());
      expect(failure.error, equals('bad creds'));
      expect(failure.toString(), contains('InvalidCredentialsFailure'));
    });

    test('maps EmailAlreadyInUseAuthFailure', () {
      const ex = client.EmailAlreadyInUseAuthFailure('exists');
      final failure = AuthFailure.fromAuthClientException(ex);
      expect(failure, isA<EmailAlreadyInUseFailure>());
    });

    test('maps WeakPasswordAuthFailure', () {
      const ex = client.WeakPasswordAuthFailure('weak');
      final failure = AuthFailure.fromAuthClientException(ex);
      expect(failure, isA<WeakPasswordFailure>());
    });

    test('maps GoogleSignInCancelledAuthFailure', () {
      const ex = client.GoogleSignInCancelledAuthFailure('cancelled');
      final failure = AuthFailure.fromAuthClientException(ex);
      expect(failure, isA<GoogleSignInCancelledFailure>());
    });

    test('maps GoogleSignInAuthFailure', () {
      const ex = client.GoogleSignInAuthFailure('google error');
      final failure = AuthFailure.fromAuthClientException(ex);
      expect(failure, isA<GoogleSignInFailure>());
    });

    test('maps NetworkAuthFailure', () {
      const ex = client.NetworkAuthFailure('offline');
      final failure = AuthFailure.fromAuthClientException(ex);
      expect(failure, isA<NetworkFailure>());
    });

    test('maps UnknownAuthFailure', () {
      const ex = client.UnknownAuthFailure('unknown');
      final failure = AuthFailure.fromAuthClientException(ex);
      expect(failure, isA<UnknownAuthFailure>());
    });
  });
}
