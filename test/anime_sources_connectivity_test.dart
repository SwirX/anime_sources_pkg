import 'package:test/test.dart';
import 'package:anime_sources_pkg/src/sources/en/animepahe.dart';
import 'package:anime_sources_pkg/src/sources/en/allanime.dart';
import 'package:anime_sources_pkg/src/sources/fr/animesama.dart';
import 'package:anime_sources_pkg/src/sources/ar/witanime.dart';

void main() {
  group('Anime Sources Connectivity Tests', () {
    final sources = [AnimePahe(), AllAnime(), AnimeSama(), WitAnime()];

    for (var source in sources) {
      test(
        'Fetching latest updates from ${source.name} (${source.lang})',
        () async {
          print('Testing ${source.name}...');
          final updates = await source.fetchLatestUpdates(1);

          expect(
            updates,
            isNotEmpty,
            reason: '${source.name} returned empty updates list',
          );
          print('Found ${updates.length} updates for ${source.name}');

          final first = updates.first;
          expect(first.title, isNotEmpty);
          expect(first.url, contains('http'));
        },
      );
    }
  });
}
