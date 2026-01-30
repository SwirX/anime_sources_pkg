import 'package:http/http.dart' as http;
import 'package:beautiful_soup_dart/beautiful_soup.dart';
import '../../base/anime_source.dart';
import '../../models/anime.dart';
import '../../models/video.dart';

class AnimeSama extends AnimeSource {
  @override
  String get name => 'AnimeSama';

  @override
  String get baseUrl => 'https://anime-sama.si';

  @override
  String get lang => 'fr';

  @override
  Future<List<Anime>> fetchLatestUpdates(int page) async {
    final response = await http.get(
      Uri.parse(baseUrl),
      headers: {'User-Agent': 'Mozilla/5.0'},
    );
    if (response.statusCode != 200) return [];

    final soup = BeautifulSoup(response.body);
    final items = soup.findAll('div', selector: '#containerAjoutsAnimes > div');

    return items.map((element) {
      final a = element.find('a');
      final title = a?.text.trim() ?? 'Unknown';
      var url = a?.attributes['href'] ?? '';
      final img = element.find('img')?.attributes['src'];

      return Anime(
        title: title,
        url: url.startsWith('http') ? url : '$baseUrl$url',
        thumbnailUrl: img,
      );
    }).toList();
  }

  @override
  Future<List<Anime>> fetchSearchAnime(int page, String query) async {
    final url = '$baseUrl/catalogue/?search=$query';
    final response = await http.get(
      Uri.parse(url),
      headers: {'User-Agent': 'Mozilla/5.0'},
    );
    if (response.statusCode != 200) return [];

    final soup = BeautifulSoup(response.body);
    final results = soup.findAll('div', selector: '#list_catalog > div');

    return results.map((element) {
      final a = element.find('a');
      final title =
          a?.find('div', selector: '.flex-grow')?.text.trim() ?? 'Unknown';
      final href = a?.attributes['href'] ?? '';
      final img = element.find('img')?.attributes['src'];

      return Anime(
        title: title,
        url: href.startsWith('http') ? href : '$baseUrl$href',
        thumbnailUrl: img,
      );
    }).toList();
  }

  @override
  Future<Anime> fetchAnimeDetails(Anime anime) async {
    final response = await http.get(
      Uri.parse(anime.url),
      headers: {'User-Agent': 'Mozilla/5.0'},
    );
    if (response.statusCode != 200) return anime;

    final soup = BeautifulSoup(response.body);
    final title = soup.find('h1', id: 'titreOeuvre')?.text.trim();
    final img = soup.find('img', id: 'coverOeuvre')?.attributes['src'];

    final description = soup
        .find('h2', string: 'Synopsis')
        ?.nextElement
        ?.text
        .trim();

    return Anime(
      title: title ?? anime.title,
      url: anime.url,
      thumbnailUrl: img ?? anime.thumbnailUrl,
      description: description,
    );
  }

  @override
  Future<List<Episode>> fetchEpisodeList(Anime anime) async {
    final response = await http.get(
      Uri.parse(anime.url),
      headers: {'User-Agent': 'Mozilla/5.0'},
    );
    if (response.statusCode != 200) return [];

    final soup = BeautifulSoup(response.body);

    final scripts = soup.findAll('script');
    String? versionPath;
    for (var script in scripts) {
      if (script.text.contains('panneauAnime')) {
        final match = RegExp(
          r'''panneauAnime\(\s*['"].*?['"]\s*,\s*['"](.*?)['"]\s*\)''',
        ).firstMatch(script.text);
        if (match != null) {
          versionPath = match.group(1);
          break;
        }
      }
    }

    versionPath ??= 'vostfr';
    if (!versionPath.endsWith('/')) versionPath += '/';

    final episodesJsUrl =
        '${anime.url.endsWith('/') ? anime.url : '${anime.url}/'}$versionPath/episodes.js';
    final jsResponse = await http.get(Uri.parse(episodesJsUrl));
    if (jsResponse.statusCode != 200) return [];

    final regExp = RegExp(r'eps\d+\s*=\s*\[(.*?)\]', dotAll: true);
    final matches = regExp.allMatches(jsResponse.body);

    List<Episode> episodes = [];
    int index = 1;
    for (var match in matches) {
      final linksString = match.group(1) ?? '';
      final links = linksString
          .split(',')
          .map((e) => e.trim().replaceAll('"', ''))
          .toList();
      if (links.isNotEmpty) {
        episodes.add(
          Episode(
            name: 'Episode $index',
            url: links[0],
            number: index.toDouble(),
          ),
        );
        index++;
      }
    }

    return episodes;
  }

  @override
  Future<List<Video>> fetchVideoList(Episode episode) async {
    return [Video(url: episode.url, quality: 'Default')];
  }
}
