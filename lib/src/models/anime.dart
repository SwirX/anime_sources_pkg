class Anime {
  final String title;
  final String url;
  final String? thumbnailUrl;
  final String? description;
  final String? status;
  final List<String>? genres;

  Anime({
    required this.title,
    required this.url,
    this.thumbnailUrl,
    this.description,
    this.status,
    this.genres,
  });

  @override
  String toString() => 'Anime(title: $title, url: $url)';
}

class Episode {
  final String name;
  final String url;
  final String? dateUpload;
  final double? number;

  Episode({
    required this.name,
    required this.url,
    this.dateUpload,
    this.number,
  });

  @override
  String toString() => 'Episode(name: $name, url: $url)';
}
