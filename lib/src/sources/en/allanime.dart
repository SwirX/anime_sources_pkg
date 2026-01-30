import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../base/anime_source.dart';
import '../../models/anime.dart';
import '../../models/video.dart';

class AllAnime extends AnimeSource {
  @override
  String get name => 'AllAnime';

  @override
  String get baseUrl => 'https://allmanga.to'; // Corrected site domain

  @override
  String get lang => 'en';

  final String _apiUrl = 'https://api.allanime.day/api';

  final Map<String, String> _headers = {
    'User-Agent':
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
    'Referer': 'https://allmanga.to/',
    'Content-Type': 'application/json',
  };

  Future<dynamic> _gqlRequest(
    String query,
    Map<String, dynamic> variables,
  ) async {
    final response = await http.post(
      Uri.parse(_apiUrl),
      headers: _headers,
      body: jsonEncode({'query': query, 'variables': variables}),
    );
    if (response.statusCode != 200) return null;
    return jsonDecode(response.body);
  }

  @override
  Future<List<Anime>> fetchLatestUpdates(int page) async {
    // Using Popular Query for "Latest" or matching the Search query with specific sorting if needed
    // In AllAnime Kotlin, latest is SEARCH_QUERY without query string
    const query = r'''
      query(
        $search: SearchInput
        $limit: Int
        $page: Int
        $translationType: VaildTranslationTypeEnumType
        $countryOrigin: VaildCountryOriginEnumType
      ) {
        shows(
          search: $search
          limit: $limit
          page: $page
          translationType: $translationType
          countryOrigin: $countryOrigin
        ) {
          edges {
            _id
            name
            thumbnail
            slugTime
          }
        }
      }
    ''';
    final variables = {
      'search': {'allowAdult': true, 'allowUnknown': true},
      'limit': 26,
      'page': page,
      'translationType': 'sub',
      'countryOrigin': 'ALL',
    };

    final data = await _gqlRequest(query, variables);
    final List edges = data?['data']?['shows']?['edges'] ?? [];

    return edges.map((item) {
      return Anime(
        title: item['name'] ?? '',
        url: '$baseUrl/anime/${item['_id']}',
        thumbnailUrl: item['thumbnail'],
      );
    }).toList();
  }

  @override
  Future<List<Anime>> fetchSearchAnime(int page, String queryStr) async {
    const query = r'''
      query(
        $search: SearchInput
        $limit: Int
        $page: Int
        $translationType: VaildTranslationTypeEnumType
        $countryOrigin: VaildCountryOriginEnumType
      ) {
        shows(
          search: $search
          limit: $limit
          page: $page
          translationType: $translationType
          countryOrigin: $countryOrigin
        ) {
          edges {
            _id
            name
            thumbnail
            slugTime
          }
        }
      }
    ''';
    final variables = {
      'search': {'query': queryStr, 'allowAdult': true, 'allowUnknown': true},
      'limit': 26,
      'page': page,
      'translationType': 'sub',
      'countryOrigin': 'ALL',
    };

    final data = await _gqlRequest(query, variables);
    final List edges = data?['data']?['shows']?['edges'] ?? [];

    return edges.map((item) {
      return Anime(
        title: item['name'] ?? '',
        url: '$baseUrl/anime/${item['_id']}',
        thumbnailUrl: item['thumbnail'],
      );
    }).toList();
  }

  @override
  Future<Anime> fetchAnimeDetails(Anime anime) async {
    final id = anime.url.split('/').last;
    const query = r'''
      query ($_id: String!) {
        show(_id: $_id) {
          name
          description
          thumbnail
          status
        }
      }
    ''';
    final variables = {'_id': id};

    final data = await _gqlRequest(query, variables);
    final item = data?['data']?['show'];

    if (item == null) return anime;

    return Anime(
      title: item['name'] ?? anime.title,
      url: anime.url,
      thumbnailUrl: item['thumbnail'] ?? anime.thumbnailUrl,
      description: item['description'],
      status: item['status'],
    );
  }

  @override
  Future<List<Episode>> fetchEpisodeList(Anime anime) async {
    final id = anime.url.split('/').last;
    const query = r'''
      query ($_id: String!) {
        show(_id: $_id) {
          _id
          availableEpisodesDetail
        }
      }
    ''';
    final variables = {'_id': id};

    final data = await _gqlRequest(query, variables);
    final details = data?['data']?['show']?['availableEpisodesDetail'] ?? {};
    final List subEps = details['sub'] ?? [];

    return subEps.map((ep) {
      return Episode(
        name: 'Episode $ep',
        url: '$baseUrl/anime/$id/episodes/sub/$ep',
        number: double.tryParse(ep.toString()),
      );
    }).toList();
  }

  @override
  Future<List<Video>> fetchVideoList(Episode episode) async {
    return [Video(url: episode.url, quality: 'Multi')];
  }
}
