import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frame/app/bloc/app_bloc.dart';
import 'package:frame/app/bloc/app_event.dart';
import 'package:frame/app/view/app_shell_scaffold.dart';
import 'package:frame/features/auth/auth.dart';
import 'package:frame/features/history/history.dart';
import 'package:frame/features/library/library.dart';
import 'package:frame/features/search/search.dart';
import 'package:frame/features/settings/settings.dart';
import 'package:frame/features/show_progress/show_progress.dart';
import 'package:go_router/go_router.dart';

part 'app_router.g.dart';

/// {@template login_route}
/// Authentication page route.
/// {@endtemplate}
@TypedGoRoute<LoginRoute>(path: '/login')
class LoginRoute extends GoRouteData with $LoginRoute {
  /// {@macro login_route}
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return LoginPage(showDevQuickLogin: AppRouter.showDevQuickLogin);
  }
}

/// {@template app_shell_route_data}
/// Stateful shell route defining the four persistent bottom navigation
/// branches: Library, Discover, History, and Settings.
/// {@endtemplate}
@TypedStatefulShellRoute<AppShellRouteData>(
  branches: <TypedStatefulShellBranch<StatefulShellBranchData>>[
    TypedStatefulShellBranch<LibraryBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<LibraryRoute>(path: '/library'),
      ],
    ),
    TypedStatefulShellBranch<DiscoverBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<DiscoverRoute>(path: '/discover'),
      ],
    ),
    TypedStatefulShellBranch<HistoryBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<HistoryRoute>(path: '/history'),
      ],
    ),
    TypedStatefulShellBranch<SettingsBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<SettingsRoute>(path: '/settings'),
      ],
    ),
  ],
)
class AppShellRouteData extends StatefulShellRouteData {
  /// {@macro app_shell_route_data}
  const new();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) {
    return AppShellScaffold(navigationShell: navigationShell);
  }
}

/// {@template library_branch_data}
/// Branch definition for the Library tab.
/// {@endtemplate}
class LibraryBranchData extends StatefulShellBranchData {
  /// {@macro library_branch_data}
  const new();
}

/// {@template discover_branch_data}
/// Branch definition for the Discover tab.
/// {@endtemplate}
class DiscoverBranchData extends StatefulShellBranchData {
  /// {@macro discover_branch_data}
  const new();
}

/// {@template history_branch_data}
/// Branch definition for the History tab.
/// {@endtemplate}
class HistoryBranchData extends StatefulShellBranchData {
  /// {@macro history_branch_data}
  const new();
}

/// {@template settings_branch_data}
/// Branch definition for the Settings tab.
/// {@endtemplate}
class SettingsBranchData extends StatefulShellBranchData {
  /// {@macro settings_branch_data}
  const new();
}

/// {@template library_route}
/// Route displaying user's personal TV & Anime library, status filters,
/// and household profile switcher.
/// {@endtemplate}
class LibraryRoute extends GoRouteData with $LibraryRoute {
  /// {@macro library_route}
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final appBlocState = context.watch<AppBloc>().state;
    return LibraryPage(
      key: ValueKey(
        '${appBlocState.user.uid}_${appBlocState.activeProfileId}_'
        '${appBlocState.preferredContentLocale}_${appBlocState.watchRegion}',
      ),
      uid: appBlocState.user.uid,
      profileId: appBlocState.activeProfileId,
      preferredContentLocale: appBlocState.preferredContentLocale,
      watchRegion: appBlocState.watchRegion,
      profiles: appBlocState.householdProfiles,
      activeProfile: appBlocState.activeProfile,
      onProfileSelected: (profileId) =>
          context.read<AppBloc>().add(AppProfileSelected(profileId)),
      onManageProfilesTap: () => const SettingsRoute().go(context),
      onShowTap: (seriesId) =>
          unawaited(ShowDetailRoute(seriesId: seriesId).push<void>(context)),
      onDiscoverTap: () => const DiscoverRoute().go(context),
    );
  }
}

/// {@template discover_route}
/// Route displaying TMDB & AniList search and discovery feeds.
/// {@endtemplate}
class DiscoverRoute extends GoRouteData with $DiscoverRoute {
  /// {@macro discover_route}
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final appBlocState = context.watch<AppBloc>().state;
    final isKids = appBlocState.activeProfile?.isKids ?? false;
    return SearchPage(
      key: ValueKey(
        '${appBlocState.user.uid}_${appBlocState.activeProfileId}_'
        '${appBlocState.preferredContentLocale}_${appBlocState.watchRegion}_'
        '$isKids',
      ),
      preferredContentLocale: appBlocState.preferredContentLocale,
      watchRegion: appBlocState.watchRegion,
      isKidsProfile: isKids,
      onShowTap: (seriesId) =>
          unawaited(ShowDetailRoute(seriesId: seriesId).push<void>(context)),
    );
  }
}

/// {@template history_route}
/// Route displaying the chronological episode watch history timeline.
/// {@endtemplate}
class HistoryRoute extends GoRouteData with $HistoryRoute {
  /// {@macro history_route}
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final appBlocState = context.watch<AppBloc>().state;
    return HistoryPage(
      key: ValueKey('${appBlocState.user.uid}_${appBlocState.activeProfileId}'),
      uid: appBlocState.user.uid,
      profileId: appBlocState.activeProfileId,
      onShowTap: (seriesId) =>
          unawaited(ShowDetailRoute(seriesId: seriesId).push<void>(context)),
    );
  }
}

/// {@template settings_route}
/// Route displaying preferences, household profiles, language, and account
/// options.
/// {@endtemplate}
class SettingsRoute extends GoRouteData with $SettingsRoute {
  /// {@macro settings_route}
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final appBlocState = context.watch<AppBloc>().state;
    return SettingsPage(
      key: ValueKey(appBlocState.user.uid),
      uid: appBlocState.user.uid,
      userEmail: appBlocState.user.email,
      displayName: appBlocState.user.displayName,
      photoUrl: appBlocState.user.photoUrl,
      isEmulatorMode: AppRouter.isEmulatorMode,
      onSwitchAccountTap: () {
        context.read<AppBloc>().add(const AppLogoutRequested());
        const LoginRoute().go(context);
      },
    );
  }
}

/// {@template show_detail_route}
/// Route to view TV or Anime details, seasons, episodes, and track progress.
/// {@endtemplate}
@TypedGoRoute<ShowDetailRoute>(path: '/show/:seriesId')
class ShowDetailRoute extends GoRouteData with $ShowDetailRoute {
  /// {@macro show_detail_route}
  const new({required this.seriesId, this.highlightEpisode});

  /// Canonical TMDB TV series ID.
  final String seriesId;

  /// Optional episode key (e.g. `'S1E2'`) to highlight upon opening.
  final String? highlightEpisode;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final appBlocState = context.watch<AppBloc>().state;
    return ShowDetailPage(
      key: ValueKey(
        '${appBlocState.user.uid}_${appBlocState.activeProfileId}_$seriesId',
      ),
      seriesId: seriesId,
      uid: appBlocState.user.uid,
      profileId: appBlocState.activeProfileId,
      preferredContentLocale: appBlocState.preferredContentLocale,
      watchRegion: appBlocState.watchRegion,
      highlightEpisode: highlightEpisode,
      onBackFallback: () => const LibraryRoute().go(context),
    );
  }
}

/// {@template app_router}
/// Application router managing routes, deep links, and authentication guards.
/// {@endtemplate}
abstract final class AppRouter {
  /// Explicit flag to display QA quick login button.
  static bool showDevQuickLogin = false;

  /// Whether the app is operating against local Firebase emulators.
  static bool isEmulatorMode = false;

  /// Creates and configures the [GoRouter] instance.
  static GoRouter createRouter({
    required AppBloc appBloc,
    Stream<dynamic>? refreshStream,
    bool showDevQuickLogin = false,
    bool isEmulatorMode = false,
    String? initialLocation,
  }) {
    AppRouter.showDevQuickLogin = showDevQuickLogin;
    AppRouter.isEmulatorMode = isEmulatorMode;

    return GoRouter(
      initialLocation: initialLocation ?? '/library',
      debugLogDiagnostics: kDebugMode,
      refreshListenable: GoRouterRefreshStream(refreshStream ?? appBloc.stream),
      redirect: (context, state) {
        final isAuthenticated = appBloc.state.isAuthenticated;
        final matchedLocation = state.matchedLocation;
        final isLoggingIn = matchedLocation == '/login';

        if (!isAuthenticated) {
          return isLoggingIn ? null : '/login';
        }

        if (isLoggingIn || matchedLocation == '/') {
          return '/library';
        }

        return null;
      },
      routes: $appRoutes,
    );
  }
}

/// {@template go_router_refresh_stream}
/// Converts a [Stream] to a [ChangeNotifier] for `GoRouter.refreshListenable`.
/// {@endtemplate}
class GoRouterRefreshStream extends ChangeNotifier {
  /// {@macro go_router_refresh_stream}
  new(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
