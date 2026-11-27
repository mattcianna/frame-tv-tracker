import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frame/features/library/bloc/library_bloc.dart';
import 'package:frame/features/library/view/library_view.dart';
import 'package:library_repository/library_repository.dart';
import 'package:shows_repository/shows_repository.dart';

/// Top-level entry page for the user's personal TV & Anime library.
class LibraryPage extends StatelessWidget {
  /// Creates a [LibraryPage].
  const new({
    required this.uid,
    required this.profileId,
    this.preferredContentLocale = 'en-US',
    this.watchRegion = 'US',
    this.profiles = const [],
    this.activeProfile,
    this.onProfileSelected,
    this.onManageProfilesTap,
    this.onShowTap,
    this.onDiscoverTap,
    this.libraryRepository,
    this.showsRepository,
    super.key,
  });

  /// The active user ID.
  final String uid;

  /// The active household profile ID.
  final String profileId;

  /// Preferred content locale code (e.g. `'en-US'`).
  final String preferredContentLocale;

  /// Target watch region (e.g. `'US'`).
  final String watchRegion;

  /// Injected household profiles list.
  final List<HouseholdProfile> profiles;

  /// Injected active household profile.
  final HouseholdProfile? activeProfile;

  /// Callback when user selects another household profile.
  final ValueChanged<String>? onProfileSelected;

  /// Callback when user taps Manage Profiles in the profile switcher.
  final VoidCallback? onManageProfilesTap;

  /// Callback when a show card is tapped to open Show Detail.
  final ValueChanged<String>? onShowTap;

  /// Callback when discover action is tapped on empty state.
  final VoidCallback? onDiscoverTap;

  /// Optional [LibraryRepository] injection for hermetic testing.
  final LibraryRepository? libraryRepository;

  /// Optional [ShowsRepository] injection for hermetic testing.
  final ShowsRepository? showsRepository;

  @override
  Widget build(BuildContext context) {
    var resolvedShowsRepo = showsRepository;
    if (resolvedShowsRepo == null) {
      try {
        resolvedShowsRepo = context.read<ShowsRepository>();
      } on Object {
        resolvedShowsRepo = null;
      }
    }

    return BlocProvider(
      create: (context) =>
          LibraryBloc(
            libraryRepository:
                libraryRepository ?? context.read<LibraryRepository>(),
            showsRepository: resolvedShowsRepo,
          )..add(
            LibraryStarted(
              uid: uid,
              profileId: profileId,
              preferredContentLocale: preferredContentLocale,
              watchRegion: watchRegion,
            ),
          ),
      child: LibraryView(
        uid: uid,
        profileId: profileId,
        profiles: profiles,
        activeProfile: activeProfile,
        onProfileSelected: onProfileSelected,
        onManageProfilesTap: onManageProfilesTap,
        onShowTap: onShowTap,
        onDiscoverTap: onDiscoverTap,
      ),
    );
  }
}
