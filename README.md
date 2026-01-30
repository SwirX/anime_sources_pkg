# Anime Sources Package (`anime_sources_pkg`)

Dart-based port of anime extensions from the Aniyomi ecosystem for use in Flutter projects.

## Getting Started

Add this package to your `pubspec.yaml` using the git path:

```yaml
dependencies:
  anime_sources_pkg:
    git:
      url: https://github.com/SwirX/anime_sources_pkg.git
```

## Architecture

The package uses a standard interface for all scrapers to maintain consistency.

### Models
- **`Anime`**: Title, URL, thumbnail, and metadata.
- **`Episode`**: Episode name, URL, and number.
- **`Video`**: Direct stream URL, quality, and required headers.

### Base Class (`AnimeSource`)
Abstract class defining the core methods for all scrapers:
- `fetchLatestUpdates(int page)`
- `fetchSearchAnime(int page, String query)`
- `fetchAnimeDetails(Anime anime)`
- `fetchEpisodeList(Anime anime)`
- `fetchVideoList(Episode episode)`

## Available Sources

### English (EN)
- **AnimePahe**: API-based scraping.
- **AllAnime**: GraphQL-based API.

### French (FR)
- **AnimeSama**: HTML scraping and JavaScript parsing.

### Arabic (AR)
- **WitAnime**: HTML scraping and link decoding.

## Usage

```dart
import 'package:anime_sources_pkg/src/sources/fr/animesama.dart';

void main() async {
  final source = AnimeSama();

  // Fetch latest updates
  final updates = await source.fetchLatestUpdates(1);
  final anime = updates.first;

  // Get episode list
  final episodes = await source.fetchEpisodeList(anime);
  
  // Extract video links
  final videos = await source.fetchVideoList(episodes.first);
  
  print("Video URL: ${videos.first.url}");
}
```

## Testing

Connectivity tests for all sources:

```bash
dart test test/anime_sources_connectivity_test.dart
```
