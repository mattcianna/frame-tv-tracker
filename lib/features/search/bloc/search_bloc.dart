import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:frame/features/search/bloc/search_event.dart';
import 'package:frame/features/search/bloc/search_state.dart';
import 'package:shows_repository/shows_repository.dart';

/// {@template search_bloc}
/// Bloc coordinating TV show & anime discovery feeds, debounced searches,
/// category switching, anime-only filtering, and infinite pagination.
/// {@endtemplate}
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  /// {@macro search_bloc}
  new({
    required this.showsRepository,
    Duration debounceDuration = const Duration(milliseconds: 300),
    String preferredContentLocale = 'en-US',
    String watchRegion = 'US',
    bool isKidsProfile = false,
  }) : super(
         SearchState(
           preferredContentLocale: preferredContentLocale,
           watchRegion: watchRegion,
           isKidsProfile: isKidsProfile,
         ),
       ) {
    on<SearchStarted>(_onStarted);
    on<SearchQueryChanged>(
      _onQueryChanged,
      transformer: _debounce(debounceDuration),
    );
    on<SearchCategoryChanged>(_onCategoryChanged);
    on<SearchAnimeOnlyToggled>(_onAnimeOnlyToggled);
    on<SearchAnimeOnlyChanged>(_onAnimeOnlyChanged);
    on<SearchRefreshed>(_onRefreshed);
    on<SearchLoadMore>(_onLoadMore);
    on<SearchLocaleUpdated>(_onLocaleUpdated);
  }

  /// The underlying shows repository.
  final ShowsRepository showsRepository;

  static EventTransformer<Event> _debounce<Event>(Duration duration) {
    if (duration == Duration.zero) {
      return (events, mapper) => events.asyncExpand(mapper);
    }
    return (events, mapper) {
      return _DebounceStreamTransformer<Event>(duration)
          .bind(events)
          .asyncExpand(mapper);
    };
  }

  Future<void> _onStarted(
    SearchStarted event,
    Emitter<SearchState> emit,
  ) async {
    await _fetchInitial(
      emit,
      query: state.query,
      category: state.category,
      animeOnly: state.animeOnly,
    );
  }

  Future<void> _onQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    if (event.query == state.query && state.status == SearchStatus.success) {
      return;
    }
    await _fetchInitial(
      emit,
      query: event.query,
      category: state.category,
      animeOnly: state.animeOnly,
    );
  }

  Future<void> _onCategoryChanged(
    SearchCategoryChanged event,
    Emitter<SearchState> emit,
  ) async {
    if (event.category == state.category && !state.isSearching) {
      return;
    }
    // Switching category clears search query to return to discover feeds.
    await _fetchInitial(
      emit,
      query: '',
      category: event.category,
      animeOnly: state.animeOnly,
    );
  }

  Future<void> _onAnimeOnlyToggled(
    SearchAnimeOnlyToggled event,
    Emitter<SearchState> emit,
  ) async {
    await _fetchInitial(
      emit,
      query: state.query,
      category: state.category,
      animeOnly: !state.animeOnly,
    );
  }

  Future<void> _onAnimeOnlyChanged(
    SearchAnimeOnlyChanged event,
    Emitter<SearchState> emit,
  ) async {
    if (event.animeOnly == state.animeOnly) return;
    await _fetchInitial(
      emit,
      query: state.query,
      category: state.category,
      animeOnly: event.animeOnly,
    );
  }

  Future<void> _onRefreshed(
    SearchRefreshed event,
    Emitter<SearchState> emit,
  ) async {
    await _fetchInitial(
      emit,
      query: state.query,
      category: state.category,
      animeOnly: state.animeOnly,
    );
  }

  Future<void> _onLocaleUpdated(
    SearchLocaleUpdated event,
    Emitter<SearchState> emit,
  ) async {
    emit(
      state.copyWith(
        preferredContentLocale: event.preferredContentLocale,
        watchRegion: event.watchRegion,
        isKidsProfile: event.isKidsProfile,
      ),
    );
    await _fetchInitial(
      emit,
      query: state.query,
      category: state.category,
      animeOnly: state.animeOnly,
    );
  }

  Future<void> _fetchInitial(
    Emitter<SearchState> emit, {
    required String query,
    required DiscoverCategory category,
    required bool animeOnly,
  }) async {
    emit(
      state.copyWith(
        status: SearchStatus.loading,
        query: query,
        category: category,
        animeOnly: animeOnly,
        results: const [],
        page: 1,
        errorKind: () => null,
      ),
    );

    try {
      final pageData = await _fetchPage(
        query: query,
        category: category,
        animeOnly: animeOnly,
        page: 1,
      );
      final enrichedPage = await _enrichStatuses(
        pageData,
        state.preferredContentLocale,
      );

      emit(
        state.copyWith(
          status: SearchStatus.success,
          results: enrichedPage.shows,
          page: enrichedPage.page,
          totalPages: enrichedPage.totalPages,
          hasMore: enrichedPage.page < enrichedPage.totalPages,
          errorKind: () => null,
        ),
      );
    } on ShowsRateLimitException {
      emit(
        state.copyWith(
          status: SearchStatus.failure,
          errorKind: () => SearchErrorKind.rateLimit,
        ),
      );
    } on ShowsNetworkException {
      emit(
        state.copyWith(
          status: SearchStatus.failure,
          errorKind: () => SearchErrorKind.network,
        ),
      );
    } on Object {
      emit(
        state.copyWith(
          status: SearchStatus.failure,
          errorKind: () => SearchErrorKind.generic,
        ),
      );
    }
  }

  Future<void> _onLoadMore(
    SearchLoadMore event,
    Emitter<SearchState> emit,
  ) async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.status != SearchStatus.success) {
      return;
    }

    emit(state.copyWith(isLoadingMore: true));

    try {
      final nextPage = state.page + 1;
      final pageData = await _fetchPage(
        query: state.query,
        category: state.category,
        animeOnly: state.animeOnly,
        page: nextPage,
      );
      final enrichedPage = await _enrichStatuses(
        pageData,
        state.preferredContentLocale,
      );

      final combined = [...state.results, ...enrichedPage.shows];
      emit(
        state.copyWith(
          isLoadingMore: false,
          results: combined,
          page: enrichedPage.page,
          totalPages: enrichedPage.totalPages,
          hasMore: enrichedPage.page < enrichedPage.totalPages,
        ),
      );
    } on Object {
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  Future<ShowsPage> _enrichStatuses(ShowsPage pageData, String locale) async {
    final missingStatusIds = pageData.shows
        .where((s) => s.status == null || s.status!.isEmpty)
        .map((s) => s.seriesId)
        .toList();
    if (missingStatusIds.isEmpty) return pageData;

    try {
      final statusMap = await showsRepository.resolveShowStatuses(
        missingStatusIds,
        language: locale,
      );
      if (statusMap.isEmpty) return pageData;

      final updatedShows = pageData.shows.map((show) {
        final status = statusMap[show.seriesId];
        return (status != null && status.isNotEmpty)
            ? show.copyWith(status: status)
            : show;
      }).toList();

      return ShowsPage(
        page: pageData.page,
        shows: updatedShows,
        totalPages: pageData.totalPages,
        totalResults: pageData.totalResults,
      );
    } on Object catch (_) {
      return pageData;
    }
  }

  Future<ShowsPage> _fetchPage({
    required String query,
    required DiscoverCategory category,
    required bool animeOnly,
    required int page,
  }) {
    final trimmed = query.trim();
    final locale = state.preferredContentLocale;

    if (trimmed.isNotEmpty) {
      return showsRepository.searchShows(
        trimmed,
        page: page,
        language: locale,
        animeOnly: animeOnly,
      );
    }

    switch (category) {
      case DiscoverCategory.trending:
        return showsRepository.getTrendingShows(page: page, language: locale);
      case DiscoverCategory.popular:
        return showsRepository.getPopularShows(page: page, language: locale);
      case DiscoverCategory.onTheAir:
        return showsRepository.getOnTheAirShows(page: page, language: locale);
      case DiscoverCategory.anime:
        return showsRepository.discoverAnime(page: page, language: locale);
    }
  }
}

class _DebounceStreamTransformer<T> extends StreamTransformerBase<T, T> {
  const new(this.duration);

  final Duration duration;

  @override
  Stream<T> bind(Stream<T> stream) {
    Timer? timer;
    StreamController<T>? controller;
    StreamSubscription<T>? subscription;

    controller = StreamController<T>(
      onListen: () {
        subscription = stream.listen(
          (data) {
            timer?.cancel();
            timer = Timer(duration, () {
              if (controller != null && !controller.isClosed) {
                controller.add(data);
              }
            });
          },
          onError: (Object error, StackTrace stackTrace) {
            controller?.addError(error, stackTrace);
          },
          onDone: () {
            timer?.cancel();
            unawaited(controller?.close());
          },
        );
      },
      onPause: () => subscription?.pause(),
      onResume: () => subscription?.resume(),
      onCancel: () {
        timer?.cancel();
        return subscription?.cancel();
      },
    );

    return controller.stream;
  }
}
