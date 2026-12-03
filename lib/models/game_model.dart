import 'package:flutter/foundation.dart' show kIsWeb;

class GameModel {
  final int id;
  final String title;
  final String thumbnail;
  final String shortDescription;
  final String genre;
  final String platform;
  final String releaseDate;

  GameModel({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.shortDescription,
    required this.genre,
    required this.platform,
    required this.releaseDate,
  });

  factory GameModel.fromJson(Map<String, dynamic> json) {
    final rawThumb = (json['thumbnail'] ?? '').toString();
    final formattedThumb = (kIsWeb && rawThumb.startsWith('http'))
        ? 'https://wsrv.nl/?url=${Uri.encodeComponent(rawThumb)}'
        : rawThumb;

    return GameModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Sem título',
      thumbnail: formattedThumb,
      shortDescription: json['short_description'] ?? '',
      genre: json['genre'] ?? '',
      platform: json['platform'] ?? '',
      releaseDate: json['release_date'] ?? '',
    );
  }
}