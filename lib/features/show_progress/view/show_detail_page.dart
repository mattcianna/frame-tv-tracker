import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frame/features/show_progress/bloc/show_detail_bloc.dart';
import 'package:frame/features/show_progress/view/show_detail_view.dart';
import 'package:library_repository/library_repository.dart';
import 'package:shows_repository/shows_repository.dart';

/// Top-level entry page for TV & Anime show detail and watch progress.
class ShowDetailPage extends StatelessWidget {
  /// Creates a [ShowDetailPage].
  const new({
    required this.seriesId,
    required this.uid,
    required this.profileId,
    this.preferredContentLocale = 'en-US',
    this.watchRegion = 'US',
    this.highlightEpisode,
    this.onBackFallback,
    this.showsRepository,
    this.libraryRepository,
    super.key,
  });

  /// The TMDB TV show identifier.
  final String seriesId;

  /// The active user ID.
  final String uid;

  /// The active household profile ID.
  final String profileId;

  /// Preferred content language code (e.g. `'en-US'`).
  final String preferredContentLocale;

  /// Target watch provider region code (e.g. `'US'`).
  final String watchRegion;

  /// Optional episode key to visually emphasize or scroll to.
  final String? highlightEpisode;

  /// Callback when back button is pressed if navigator cannot pop.
  final VoidCallback? onBackFallback;

  /// Optional [ShowsRepository] injection for hermetic testing.
  final ShowsRepository? showsRepository;

  /// Optional [LibraryRepository] injection for hermetic testing.
  final LibraryRepository? libraryRepository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ShowDetailBloc(
            showsRepository: showsRepository ?? context.read<ShowsRepository>(),
            libraryRepository:
                libraryRepository ?? context.read<LibraryRepository>(),
          )..add(
            ShowDetailStarted(
              seriesId: seriesId,
              uid: uid,
              profileId: profileId,
              preferredContentLocale: preferredContentLocale,
              watchRegion: watchRegion,
            ),
          ),
      child: ShowDetailView(
        highlightEpisode: highlightEpisode,
        onBackFallback: onBackFallback,
      ),
    );
  }
}
