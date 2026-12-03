import 'package:flutter/foundation.dart' show kIsWeb;

class MinimumSystemRequirements {
  final String os;
  final String processor;
  final String memory;
  final String graphics;
  final String storage;

  MinimumSystemRequirements({
    required this.os,
    required this.processor,
    required this.memory,
    required this.graphics,
    required this.storage,
  });

  factory MinimumSystemRequirements.fromJson(Map<String, dynamic> json) {
    return MinimumSystemRequirements(
      os: (json['os'] ?? 'Não informado').toString(),
      processor: (json['processor'] ?? 'Não informado').toString(),
      memory: (json['memory'] ?? 'Não informado').toString(),
      graphics: (json['graphics'] ?? 'Não informado').toString(),
      storage: (json['storage'] ?? 'Não informado').toString(),
    );
  }
}

class GameDetailModel {
  final int id;
  final String title;
  final String thumbnail;
  final String status;
  final String shortDescription;
  final String description;
  final String gameUrl;
  final String genre;
  final String platform;
  final String publisher;
  final String developer;
  final String releaseDate;
  final String freetogameProfileUrl;
  final MinimumSystemRequirements? minimumSystemRequirements;
  final List<String> screenshots;

  GameDetailModel({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.status,
    required this.shortDescription,
    required this.description,
    required this.gameUrl,
    required this.genre,
    required this.platform,
    required this.publisher,
    required this.developer,
    required this.releaseDate,
    required this.freetogameProfileUrl,
    this.minimumSystemRequirements,
    this.screenshots = const [],
  });

  static String _proxyImage(String url) {
    if (kIsWeb && url.startsWith('http')) {
      return 'https://wsrv.nl/?url=${Uri.encodeComponent(url)}';
    }
    return url;
  }

  factory GameDetailModel.fromJson(Map<String, dynamic> json) {
    final rawScreenshots = json['screenshots'] as List<dynamic>? ?? [];
    final parsedScreenshots = rawScreenshots
        .map((item) => _proxyImage((item['image'] ?? '').toString()))
        .where((url) => url.isNotEmpty)
        .toList();

    final reqMap = json['minimum_system_requirements'];

    return GameDetailModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Sem título',
      thumbnail: _proxyImage((json['thumbnail'] ?? '').toString()),
      status: json['status'] ?? 'Live',
      shortDescription: json['short_description'] ?? '',
      description: json['description'] ?? '',
      gameUrl: json['game_url'] ?? 'https://www.freetogame.com',
      genre: json['genre'] ?? '',
      platform: json['platform'] ?? '',
      publisher: json['publisher'] ?? '',
      developer: json['developer'] ?? '',
      releaseDate: json['release_date'] ?? '',
      freetogameProfileUrl:
          json['freetogame_profile_url'] ?? 'https://www.freetogame.com',
      minimumSystemRequirements: reqMap is Map<String, dynamic>
          ? MinimumSystemRequirements.fromJson(reqMap)
          : null,
      screenshots: parsedScreenshots,
    );
  }
}