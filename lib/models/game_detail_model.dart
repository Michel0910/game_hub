class MinimumSystemRequirements {
  final String? os;
  final String? processor;
  final String? memory;
  final String? graphics;
  final String? storage;

  MinimumSystemRequirements({
    this.os,
    this.processor,
    this.memory,
    this.graphics,
    this.storage,
  });

  factory MinimumSystemRequirements.fromJson(Map<String, dynamic> json) {
    return MinimumSystemRequirements(
      os: json['os'],
      processor: json['processor'],
      memory: json['memory'],
      graphics: json['graphics'],
      storage: json['storage'],
    );
  }
}

class GameDetailModel {
  final int id;
  final String title;
  final String thumbnail;
  final String description;
  final String gameUrl;
  final String genre;
  final String platform;
  final String publisher;
  final String developer;
  final String releaseDate;
  final MinimumSystemRequirements? minimumSystemRequirements;

  GameDetailModel({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.description,
    required this.gameUrl,
    required this.genre,
    required this.platform,
    required this.publisher,
    required this.developer,
    required this.releaseDate,
    this.minimumSystemRequirements,
  });

  factory GameDetailModel.fromJson(Map<String, dynamic> json) {
    return GameDetailModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Título indisponível',
      thumbnail: json['thumbnail'] ?? '',
      description: json['description'] ?? 'Sem descrição disponível.',
      gameUrl: json['game_url'] ?? 'https://www.freetogame.com',
      genre: json['genre'] ?? 'Não informado',
      platform: json['platform'] ?? 'Não informado',
      publisher: json['publisher'] ?? 'Não informado',
      developer: json['developer'] ?? 'Não informado',
      releaseDate: json['release_date'] ?? 'Data desconhecida',
      minimumSystemRequirements: json['minimum_system_requirements'] != null
          ? MinimumSystemRequirements.fromJson(json['minimum_system_requirements'])
          : null,
    );
  }
}