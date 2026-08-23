class Video {
  final String url;
  final String quality;
  final String? originalUrl;
  final Map<String, String>? headers;

  /// External subtitle tracks as `{lang, src, label}` maps (WebVTT).
  final List<Map<String, String>>? subtitles;

  Video({
    required this.url,
    required this.quality,
    this.originalUrl,
    this.headers,
    this.subtitles,
  });

  @override
  String toString() => 'Video(quality: $quality, url: $url)';
}
