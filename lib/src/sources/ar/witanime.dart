import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:beautiful_soup_dart/beautiful_soup.dart';
import '../../base/anime_source.dart';
import '../../models/anime.dart';
import '../../models/video.dart';

class WitAnime extends AnimeSource {
  @override
  String get name => 'WitAnime';

  @override
  String get baseUrl => 'https://witanime.com';

  @override
  String get lang => 'ar';

  final Map<String, String> _headers = {
    'User-Agent':
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
  };

  @override
  Future<List<Anime>> fetchLatestUpdates(int page) async {
    final url = page == 1 ? baseUrl : '$baseUrl/page/$page/';
    final response = await http.get(Uri.parse(url), headers: _headers);
    if (response.statusCode != 200) return [];

    final soup = BeautifulSoup(response.body);
    final items = soup.findAll('div', selector: '.anime-card-container');

    return items.map((element) {
      final a = element.find('div', selector: '.anime-card-title')?.find('a');
      final title = a?.text.trim() ?? '';
      final url = a?.attributes['href'] ?? '';
      final img = element.find('img')?.attributes['src'];

      return Anime(title: title, url: url, thumbnailUrl: img);
    }).toList();
  }

  @override
  Future<List<Anime>> fetchSearchAnime(int page, String query) async {
    final url = '$baseUrl/?search_query=$query';
    final response = await http.get(Uri.parse(url), headers: _headers);
    if (response.statusCode != 200) return [];

    final soup = BeautifulSoup(response.body);
    final items = soup.findAll('div', selector: '.anime-card-container');

    return items.map((element) {
      final a = element.find('div', selector: '.anime-card-title')?.find('a');
      final title = a?.text.trim() ?? '';
      final url = a?.attributes['href'] ?? '';
      final img = element.find('img')?.attributes['src'];

      return Anime(title: title, url: url, thumbnailUrl: img);
    }).toList();
  }

  @override
  Future<Anime> fetchAnimeDetails(Anime anime) async {
    final response = await http.get(Uri.parse(anime.url), headers: _headers);
    if (response.statusCode != 200) return anime;

    final soup = BeautifulSoup(response.body);
    final description = soup.find('p', selector: '.anime-story')?.text.trim();
    final status = soup
        .find('span', string: 'حالة الأنمي')
        ?.nextElement
        ?.text
        .trim();

    return Anime(
      title: anime.title,
      url: anime.url,
      thumbnailUrl: anime.thumbnailUrl,
      description: description,
      status: status,
    );
  }

  @override
  Future<List<Episode>> fetchEpisodeList(Anime anime) async {
    final response = await http.get(Uri.parse(anime.url), headers: _headers);
    if (response.statusCode != 200) return [];

    final soup = BeautifulSoup(response.body);
    final items = soup.findAll('div', selector: '.episodes-card-container');

    return items.map((element) {
      final a = element
          .find('div', selector: '.episodes-card-title')
          ?.find('a');
      final title = a?.text.trim() ?? '';
      final url = a?.attributes['href'] ?? '';

      return Episode(name: title, url: url);
    }).toList();
  }

  @override
  Future<List<Video>> fetchVideoList(Episode episode) async {
    final response = await http.get(Uri.parse(episode.url), headers: _headers);
    if (response.statusCode != 200) return [];

    final soup = BeautifulSoup(response.body);
    final serverList = soup.find('ul', id: 'episode-servers');
    final servers = serverList?.findAll('li') ?? [];

    List<Video> videos = [];
    for (var server in servers) {
      final a = server.find('a');
      final name = a?.text.trim() ?? 'Unknown';
      final encodedUrl = a?.attributes['data-url'];

      if (encodedUrl != null) {
        final decodedUrl = utf8.decode(base64.decode(encodedUrl));
        videos.add(Video(url: decodedUrl, quality: name));
      }
    }

    return videos;
  }
}
