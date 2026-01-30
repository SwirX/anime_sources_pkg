import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:beautiful_soup_dart/beautiful_soup.dart';
import '../../base/anime_source.dart';
import '../../models/anime.dart';
import '../../models/video.dart';

class AnimePahe extends AnimeSource {
  @override
  String get name => 'AnimePahe';

  @override
  String get baseUrl => 'https://animepahe.si';

  @override
  String get lang => 'en';

  final Map<String, String> _headers = {
    'User-Agent':
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
  };

  @override
  Future<List<Anime>> fetchLatestUpdates(int page) async {
    final url = '$baseUrl/api?m=airing&page=$page';
    final response = await http.get(Uri.parse(url), headers: _headers);
    if (response.statusCode != 200) return [];

    final data = jsonDecode(response.body);
    final List results = data['data'] ?? [];

    return results.map((item) {
      return Anime(
        title: item['anime_title'] ?? '',
        url: '$baseUrl/anime/${item['anime_session']}',
        thumbnailUrl: item['snapshot'],
      );
    }).toList();
  }

  @override
  Future<List<Anime>> fetchSearchAnime(int page, String query) async {
    final url = '$baseUrl/api?m=search&q=$query';
    final response = await http.get(Uri.parse(url), headers: _headers);
    if (response.statusCode != 200) return [];

    final data = jsonDecode(response.body);
    final List results = data['data'] ?? [];

    return results.map((item) {
      return Anime(
        title: item['title'] ?? '',
        url: '$baseUrl/anime/${item['session']}',
        thumbnailUrl: item['poster'],
        status: item['status'],
      );
    }).toList();
  }

  @override
  Future<Anime> fetchAnimeDetails(Anime anime) async {
    final response = await http.get(Uri.parse(anime.url), headers: _headers);
    if (response.statusCode != 200) return anime;

    final soup = BeautifulSoup(response.body);
    final description = soup
        .find('div', selector: '.anime-synopsis')
        ?.text
        .trim();

    return Anime(
      title: anime.title,
      url: anime.url,
      thumbnailUrl: anime.thumbnailUrl,
      description: description,
      status: anime.status,
    );
  }

  @override
  Future<List<Episode>> fetchEpisodeList(Anime anime) async {
    final session = anime.url.split('/').last;
    final url = '$baseUrl/api?m=release&id=$session&sort=episode_asc&page=1';
    final response = await http.get(Uri.parse(url), headers: _headers);
    if (response.statusCode != 200) return [];

    final data = jsonDecode(response.body);
    final List results = data['data'] ?? [];

    return results.map((item) {
      return Episode(
        name: 'Episode ${item['episode']}',
        url: '$baseUrl/play/$session/${item['session']}',
        number: (item['episode'] as num).toDouble(),
      );
    }).toList();
  }

  @override
  Future<List<Video>> fetchVideoList(Episode episode) async {
    final response = await http.get(Uri.parse(episode.url), headers: _headers);
    if (response.statusCode != 200) return [];

    final soup = BeautifulSoup(response.body);
    final buttons = soup.findAll('button', selector: '.dropdown-item');

    List<Video> videos = [];
    for (var btn in buttons) {
      final kwikUrl = btn.attributes['data-src'] ?? '';
      final quality = btn.text.trim();
      if (kwikUrl.isNotEmpty) {
        videos.add(Video(url: kwikUrl, quality: quality));
      }
    }
    return videos;
  }
}
