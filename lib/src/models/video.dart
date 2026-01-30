class Video {
  final String url;
  final String quality;
  final String? originalUrl;
  final Map<String, String>? headers;

  Video({
    required this.url,
    required this.quality,
    this.originalUrl,
    this.headers,
  });

  @override
  String toString() => 'Video(quality: $quality, url: $url)';
}
