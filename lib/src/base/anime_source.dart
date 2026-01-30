import '../models/anime.dart';
import '../models/video.dart';

abstract class AnimeSource {
  String get name;
  String get baseUrl;
  String get lang;

  /// Fetch the latest added anime
  Future<List<Anime>> fetchLatestUpdates(int page);

  /// Search for anime by query
  Future<List<Anime>> fetchSearchAnime(int page, String query);

  /// Get anime details (description, genres, etc.)
  Future<Anime> fetchAnimeDetails(Anime anime);

  /// Get list of episodes for an anime
  Future<List<Episode>> fetchEpisodeList(Anime anime);

  /// Get video links for a specific episode
  Future<List<Video>> fetchVideoList(Episode episode);
}
