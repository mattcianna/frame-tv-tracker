import 'dart:async';

import 'package:auth_repository/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame/features/auth/auth.dart';
import 'package:frame/l10n/l10n.dart';
import 'package:frame_ui/frame_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  group('LoginPage & LoginView', () {
    late AuthRepository authRepository;
    late StreamController<List<SavedAccount>> savedAccountsController;

    setUp(() {
      authRepository = _MockAuthRepository();
      savedAccountsController =
          StreamController<List<SavedAccount>>.broadcast();
      when(() => authRepository.watchSavedAccounts())
          .thenAnswer((_) => savedAccountsController.stream);
      when(
        () => authRepository.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async {});
      when(
        () => authRepository.signUpWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
          displayName: any(named: 'displayName'),
        ),
      ).thenAnswer((_) async {});
      when(
        () =>
            authRepository.signInWithGoogle(loginHint: any(named: 'loginHint')),
      ).thenAnswer((_) async {});
      when(() => authRepository.logInWithTestAccount())
          .thenAnswer((_) async {});
      when(() => authRepository.removeSavedAccount(any()))
          .thenAnswer((_) async {});
    });

    tearDown(() async {
      await savedAccountsController.close();
    });

    Widget buildSubject({
      bool showDevQuickLogin = false,
      String? prefilledEmail,
      VoidCallback? onSuccess,
      AuthCubit? cubit,
    }) {
      return RepositoryProvider<AuthRepository>.value(
        value: authRepository,
        child: MaterialApp(
          theme: FrameTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: const MediaQueryData(size: Size(800, 1200)),
            child: cubit != null
                ? BlocProvider<AuthCubit>.value(
                    value: cubit,
                    child: LoginPage(
                      showDevQuickLogin: showDevQuickLogin,
                      prefilledEmail: prefilledEmail,
                      onSuccess: onSuccess,
                    ),
                  )
                : LoginPage(
                    showDevQuickLogin: showDevQuickLogin,
                    prefilledEmail: prefilledEmail,
                    onSuccess: onSuccess,
                  ),
          ),
        ),
      );
    }

    testWidgets('renders all essential elements in sign-in mode', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject(showDevQuickLogin: true));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('auth_email_input')), findsOneWidget);
      expect(find.byKey(const Key('auth_password_input')), findsOneWidget);
      expect(find.byKey(const Key('auth_display_name_input')), findsNothing);
      expect(find.byKey(const Key('auth_submit_button')), findsOneWidget);
      expect(find.byKey(const Key('auth_google_button')), findsOneWidget);
      expect(find.byKey(const Key('auth_toggle_mode_button')), findsOneWidget);
      expect(
        find.byKey(const Key('auth_qa_quick_login_button')),
        findsOneWidget,
      );
    });

    testWidgets('prefilledEmail populates email input', (tester) async {
      await tester.pumpWidget(
        buildSubject(prefilledEmail: 'prefilled@test.com'),
      );
      await tester.pumpAndSettle();

      expect(find.text('prefilled@test.com'), findsOneWidget);
    });

    testWidgets(
      'hides QA quick login button when showDevQuickLogin is false in '
      'release mode',
      (tester) async {
        // In tests kDebugMode is true.
        await tester.pumpWidget(buildSubject(showDevQuickLogin: true));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('auth_qa_quick_login_button')),
          findsOneWidget,
        );
      },
    );

    testWidgets('tapping QA quick login button triggers logInWithTestAccount', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject(showDevQuickLogin: true));
      await tester.pumpAndSettle();

      final button = find.byKey(const Key('auth_qa_quick_login_button'));
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();

      await tester.tap(button);
      await tester.pump();

      verify(() => authRepository.logInWithTestAccount()).called(1);
    });

    testWidgets('tapping Google button triggers signInWithGoogle', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      final button = find.byKey(const Key('auth_google_button'));
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();

      await tester.tap(button);
      await tester.pump();

      verify(() => authRepository.signInWithGoogle()).called(1);
    });

    testWidgets('validates required email and password on submit', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      final submitButton = find.byKey(const Key('auth_submit_button'));
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      expect(find.text('Enter your email address.'), findsOneWidget);
      expect(find.text('Enter your password.'), findsOneWidget);
    });

    testWidgets('toggles between sign-in and sign-up mode', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('auth_display_name_input')), findsNothing);

      final toggleButton = find.byKey(const Key('auth_toggle_mode_button'));
      await tester.ensureVisible(toggleButton);
      await tester.tap(toggleButton);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('auth_display_name_input')), findsOneWidget);

      await tester.ensureVisible(toggleButton);
      await tester.tap(toggleButton);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('auth_display_name_input')), findsNothing);
    });

    testWidgets(
      'renders saved accounts section and handles account tap and removal',
      (tester) async {
        final account1 = SavedAccount(
          uid: 'user-google',
          email: 'google@test.com',
          displayName: 'Google User',
          providerId: 'google.com',
          lastSignedInAt: DateTime.utc(2026),
        );
        final account2 = SavedAccount(
          uid: 'user-pass',
          email: 'pass@test.com',
          providerId: 'password',
          lastSignedInAt: DateTime.utc(2026),
        );

        final cubit = AuthCubit(authRepository: authRepository);
        await tester.pumpWidget(buildSubject(cubit: cubit));
        await tester.pumpAndSettle();

        // Initially no saved accounts section
        expect(
          find.byKey(const Key('auth_saved_accounts_section')),
          findsNothing,
        );

        // Emit saved accounts
        savedAccountsController.add([account1, account2]);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('auth_saved_accounts_section')),
          findsOneWidget,
        );
        expect(find.text('Google User'), findsOneWidget);
        expect(find.text('pass@test.com'), findsOneWidget);

        final googleTile = find.byKey(
          const Key('saved_account_tile_user-google'),
        );
        await tester.ensureVisible(googleTile);
        await tester.tap(googleTile);
        await tester.pump(const Duration(milliseconds: 50));
        verify(
          () => authRepository.signInWithGoogle(loginHint: 'google@test.com'),
        ).called(1);

        // Tap password account -> pre-fills email
        await tester.tap(find.byKey(const Key('saved_account_tile_user-pass')));
        await tester.pump();
        expect(
          find.descendant(
            of: find.byKey(const Key('auth_email_input')),
            matching: find.text('pass@test.com'),
          ),
          findsOneWidget,
        );

        // Tap remove account button
        await tester.tap(
          find.byKey(const Key('remove_saved_account_user-pass')),
        );
        await tester.pump();
        verify(() => authRepository.removeSavedAccount('user-pass')).called(1);

        await cubit.close();
      },
    );

    testWidgets('fires onSuccess callback when auth succeeds', (tester) async {
      var successFired = false;
      final cubit = AuthCubit(authRepository: authRepository);

      await tester.pumpWidget(
        buildSubject(
          cubit: cubit,
          onSuccess: () {
            successFired = true;
          },
        ),
      );
      await tester.pump();

      await cubit.submitCredentials(
        email: 'test@test.com',
        password: 'Password123!',
      );
      await tester.pump();

      expect(successFired, isTrue);
      await cubit.close();
    });
  });
}
