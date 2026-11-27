import 'package:flutter_test/flutter_test.dart';
import 'package:frame/features/search/bloc/search_event.dart';

void main() {
  group('SearchEvent', () {
    test('SearchStarted supports value equality', () {
      expect(const SearchStarted(), equals(const SearchStarted()));
      expect(const SearchStarted().props, isEmpty);
    });

    test('SearchQueryChanged supports value equality', () {
      expect(
        const SearchQueryChanged('breaking bad'),
        equals(const SearchQueryChanged('breaking bad')),
      );
      expect(
        const SearchQueryChanged('breaking bad').props,
        equals(['breaking bad']),
      );
    });

    test('SearchCategoryChanged supports value equality', () {
      expect(
        const SearchCategoryChanged(DiscoverCategory.popular),
        equals(const SearchCategoryChanged(DiscoverCategory.popular)),
      );
      expect(
        const SearchCategoryChanged(DiscoverCategory.popular).props,
        equals([DiscoverCategory.popular]),
      );
    });

    test('SearchAnimeOnlyToggled supports value equality', () {
      expect(
        const SearchAnimeOnlyToggled(),
        equals(const SearchAnimeOnlyToggled()),
      );
      expect(const SearchAnimeOnlyToggled().props, isEmpty);
    });

    test('SearchAnimeOnlyChanged supports value equality', () {
      expect(
        const SearchAnimeOnlyChanged(animeOnly: true),
        equals(const SearchAnimeOnlyChanged(animeOnly: true)),
      );
      expect(
        const SearchAnimeOnlyChanged(animeOnly: true).props,
        equals([true]),
      );
    });

    test('SearchRefreshed supports value equality', () {
      expect(const SearchRefreshed(), equals(const SearchRefreshed()));
      expect(const SearchRefreshed().props, isEmpty);
    });

    test('SearchLoadMore supports value equality', () {
      expect(const SearchLoadMore(), equals(const SearchLoadMore()));
      expect(const SearchLoadMore().props, isEmpty);
    });

    test('SearchLocaleUpdated supports value equality', () {
      expect(
        const SearchLocaleUpdated(
          preferredContentLocale: 'it-IT',
          watchRegion: 'IT',
          isKidsProfile: false,
        ),
        equals(
          const SearchLocaleUpdated(
            preferredContentLocale: 'it-IT',
            watchRegion: 'IT',
            isKidsProfile: false,
          ),
        ),
      );
      expect(
        const SearchLocaleUpdated(preferredContentLocale: 'it-IT').props,
        equals(['it-IT', null, null]),
      );
    });
  });
}
