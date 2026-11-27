import 'dart:async';

import 'package:auth_repository/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frame/app/bloc/app_bloc.dart';
import 'package:frame/app/bloc/app_state.dart';
import 'package:frame/app/router/app_router.dart';
import 'package:frame/l10n/l10n.dart';
import 'package:frame_ui/frame_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:library_repository/library_repository.dart';
import 'package:notifications_repository/notifications_repository.dart';
import 'package:shows_repository/shows_repository.dart';

/// {@template frame_app}
/// Root application widget configuring dependency injection, Cinema Slate &
/// Electric Amber themes, 11-locale localizations, and GoRouter navigation.
/// {@endtemplate}
class FrameApp extends StatefulWidget {
  /// {@macro frame_app}
  const new({
    required this.authRepository,
    required this.showsRepository,
    required this.libraryRepository,
    required this.notificationsRepository,
    this.appBloc,
    this.router,
    this.isEmulatorMode = false,
    this.showDevQuickLogin = false,
    this.initialLocation,
    super.key,
  });

  /// The repository managing user authentication state and saved accounts.
  final AuthRepository authRepository;

  /// The repository managing TMDB & AniList show catalog and offline cache.
  final ShowsRepository showsRepository;

  /// The repository managing Cloud Firestore user library, household profiles,
  /// and watch history.
  final LibraryRepository libraryRepository;

  /// The repository managing push notification device tokens.
  final NotificationsRepository notificationsRepository;

  /// Optional injected [AppBloc] for testing.
  final AppBloc? appBloc;

  /// Optional injected [GoRouter] for testing.
  final GoRouter? router;

  /// Whether running against local Firebase emulators.
  final bool isEmulatorMode;

  /// Whether to display QA quick login button.
  final bool showDevQuickLogin;

  /// Optional initial navigation location.
  final String? initialLocation;

  @override
  State<FrameApp> createState() => _FrameAppState();
}

class _FrameAppState extends State<FrameApp> {
  late final AppBloc _appBloc;
  late final GoRouter _router;
  late final bool _ownsBloc;

  @override
  void initState() {
    super.initState();
    _ownsBloc = widget.appBloc == null;
    _appBloc =
        widget.appBloc ??
        AppBloc(
          authRepository: widget.authRepository,
          libraryRepository: widget.libraryRepository,
          notificationsRepository: widget.notificationsRepository,
          isEmulatorMode: widget.isEmulatorMode,
        );

    _router =
        widget.router ??
        AppRouter.createRouter(
          appBloc: _appBloc,
          showDevQuickLogin: widget.showDevQuickLogin,
          isEmulatorMode: widget.isEmulatorMode,
          initialLocation: widget.initialLocation,
        );
  }

  @override
  void dispose() {
    if (_ownsBloc) {
      unawaited(_appBloc.close());
    }
    if (widget.router == null) {
      _router.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: widget.authRepository),
        RepositoryProvider.value(value: widget.showsRepository),
        RepositoryProvider.value(value: widget.libraryRepository),
        RepositoryProvider.value(value: widget.notificationsRepository),
      ],
      child: BlocProvider.value(
        value: _appBloc,
        child: BlocBuilder<AppBloc, AppState>(
          buildWhen: (previous, current) =>
              previous.uiLocale != current.uiLocale,
          builder: (context, state) {
            return MaterialApp.router(
              title: FrameBrand.appName,
              onGenerateTitle: (context) => context.l10n.appTitle,
              theme: FrameTheme.light,
              darkTheme: FrameTheme.dark,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: kFrameSupportedLocales,
              locale: Locale(state.uiLocale),
              routerConfig: _router,
              debugShowCheckedModeBanner: false,
            );
          },
        ),
      ),
    );
  }
}
