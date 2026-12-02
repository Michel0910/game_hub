import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import '../models/game_model.dart';
import '../models/game_detail_model.dart';

class GameService {
  static const String _baseUrl = 'https://www.freetogame.com/api';

  List<Uri> _buildCandidateUris(String endpoint, [Map<String, String>? queryParams]) {
    final targetUri = Uri.parse('$_baseUrl$endpoint').replace(queryParameters: queryParams);
    if (!kIsWeb) {
      return [targetUri];
    }

    final rawUrl = targetUri.toString();
    final encodedUrl = Uri.encodeComponent(rawUrl);

    return [
      // 1. Chamada direta (funciona quando --disable-web-security está ativo ou em apps nativos)
      targetUri,
      // 2. Proxies CORS alternativos
      Uri.parse('https://api.cors.lol/?url=$encodedUrl'),
      Uri.parse('https://thingproxy.freeboard.io/fetch/$rawUrl'),
      Uri.parse('https://api.allorigins.win/get?url=$encodedUrl'),
    ];
  }

  Future<String?> _tryFetchFromUris(List<Uri> uris) async {
    for (final uri in uris) {
      try {
        final response = await http.get(uri).timeout(const Duration(seconds: 8));
        if (response.statusCode == 200 && response.body.isNotEmpty) {
          // O endpoint /get do allorigins encapsula a resposta dentro do campo "contents"
          if (uri.host.contains('allorigins.win') && uri.path.endsWith('/get')) {
            final wrapper = json.decode(response.body);
            if (wrapper is Map && wrapper['contents'] != null) {
              return wrapper['contents'].toString();
            }
          }
          return response.body;
        }
      } catch (_) {
        // Ignora falha deste candidato e passa imediatamente para o próximo
      }
    }
    return null;
  }

  Future<List<GameModel>> fetchGames({
    String platform = 'all',
    String category = 'all',
    String sortBy = 'popularity',
  }) async {
    final Map<String, String> queryParams = {'sort-by': sortBy};

    if (platform != 'all') {
      queryParams['platform'] = platform;
    }
    if (category != 'all') {
      queryParams['category'] = category;
    }

    final uris = _buildCandidateUris('/games', queryParams);
    final body = await _tryFetchFromUris(uris);

    if (body != null) {
      final List<dynamic> data = json.decode(body);
      return data.map((json) => GameModel.fromJson(json)).toList();
    }

    // Fallback de segurança caso a rede ou proxies públicos bloqueiem o acesso no browser
    return _fallbackGames(platform: platform, category: category, sortBy: sortBy);
  }

  Future<GameDetailModel> fetchGameDetail(int id) async {
    final uris = _buildCandidateUris('/game', {'id': id.toString()});
    final body = await _tryFetchFromUris(uris);

    if (body != null) {
      final Map<String, dynamic> data = json.decode(body);
      return GameDetailModel.fromJson(data);
    }

    // Fallback para detalhes quando offline/bloqueado
    final fallbackList = _fallbackGames();
    final game = fallbackList.firstWhere(
      (g) => g.id == id,
      orElse: () => fallbackList.first,
    );

    return GameDetailModel.fromJson({
      'id': game.id,
      'title': game.title,
      'thumbnail': game.thumbnail,
      'status': 'Live',
      'short_description': game.shortDescription,
      'description': '${game.shortDescription}\n\nJogue gratuitamente agora mesmo através da plataforma oficial FreeToGame.',
      'game_url': 'https://www.freetogame.com',
      'genre': game.genre,
      'platform': game.platform,
      'publisher': 'FreeToGame',
      'developer': 'FreeToGame',
      'release_date': game.releaseDate,
      'freetogame_profile_url': 'https://www.freetogame.com',
    });
  }

  List<GameModel> _fallbackGames({
    String platform = 'all',
    String category = 'all',
    String sortBy = 'popularity',
  }) {
    final samples = [
      {
        'id': 540,
        'title': 'Overwatch 2',
        'thumbnail': 'https://www.freetogame.com/g/540/thumbnail.jpg',
        'short_description': 'Um jogo de tiro em equipa gratuito ambientado num futuro otimista.',
        'game_url': 'https://www.freetogame.com/open/overwatch-2',
        'genre': 'Shooter',
        'platform': 'PC (Windows)',
        'publisher': 'Activision Blizzard',
        'developer': 'Blizzard Entertainment',
        'release_date': '2022-10-04',
        'freetogame_profile_url': 'https://www.freetogame.com/overwatch-2',
      },
      {
        'id': 516,
        'title': 'PUBG: BATTLEGROUNDS',
        'thumbnail': 'https://www.freetogame.com/g/516/thumbnail.jpg',
        'short_description': 'Entre no campo de batalha e lute para ser o último sobrevivente.',
        'game_url': 'https://www.freetogame.com/open/pubg',
        'genre': 'Shooter',
        'platform': 'PC (Windows)',
        'publisher': 'KRAFTON, Inc.',
        'developer': 'KRAFTON, Inc.',
        'release_date': '2022-01-12',
        'freetogame_profile_url': 'https://www.freetogame.com/pubg',
      },
      {
        'id': 508,
        'title': 'Enlisted',
        'thumbnail': 'https://www.freetogame.com/g/508/thumbnail.jpg',
        'short_description': 'FPS MMO baseado em esquadrões nas principais batalhas da Segunda Guerra Mundial.',
        'game_url': 'https://www.freetogame.com/open/enlisted',
        'genre': 'Shooter',
        'platform': 'PC (Windows)',
        'publisher': 'Gaijin Entertainment',
        'developer': 'Darkflow Software',
        'release_date': '2021-04-08',
        'freetogame_profile_url': 'https://www.freetogame.com/enlisted',
      },
      {
        'id': 475,
        'title': 'Genshin Impact',
        'thumbnail': 'https://www.freetogame.com/g/475/thumbnail.jpg',
        'short_description': 'Explore um vasto mundo aberto de fantasia elemental em Teyvat.',
        'game_url': 'https://www.freetogame.com/open/genshin-impact',
        'genre': 'Action RPG',
        'platform': 'PC (Windows)',
        'publisher': 'miHoYo',
        'developer': 'miHoYo',
        'release_date': '2020-09-28',
        'freetogame_profile_url': 'https://www.freetogame.com/genshin-impact',
      },
      {
        'id': 523,
        'title': 'Fall Guys',
        'thumbnail': 'https://www.freetogame.com/g/523/thumbnail.jpg',
        'short_description': 'Participe em corridas caóticas e divertidas contra dezenas de jogadores online.',
        'game_url': 'https://www.freetogame.com/open/fall-guys',
        'genre': 'Battle Royale',
        'platform': 'PC (Windows)',
        'publisher': 'Mediatonic',
        'developer': 'Mediatonic',
        'release_date': '2020-08-04',
        'freetogame_profile_url': 'https://www.freetogame.com/fall-guys',
      },
      {
        'id': 345,
        'title': 'Forge of Empires',
        'thumbnail': 'https://www.freetogame.com/g/345/thumbnail.jpg',
        'short_description': 'Construa uma cidade e evolua o seu império através das eras da história.',
        'game_url': 'https://www.freetogame.com/open/forge-of-empires',
        'genre': 'Strategy',
        'platform': 'Web Browser',
        'publisher': 'InnoGames',
        'developer': 'InnoGames',
        'release_date': '2012-04-17',
        'freetogame_profile_url': 'https://www.freetogame.com/forge-of-empires',
      },
      {
        'id': 11,
        'title': 'Neverwinter',
        'thumbnail': 'https://www.freetogame.com/g/11/thumbnail.jpg',
        'short_description': 'MMORPG de ação baseado no universo clássico de Dungeons & Dragons.',
        'game_url': 'https://www.freetogame.com/open/neverwinter',
        'genre': 'MMORPG',
        'platform': 'PC (Windows)',
        'publisher': 'Perfect World Entertainment',
        'developer': 'Cryptic Studios',
        'release_date': '2013-12-06',
        'freetogame_profile_url': 'https://www.freetogame.com/neverwinter',
      },
      {
        'id': 57,
        'title': 'Fortnite',
        'thumbnail': 'https://www.freetogame.com/g/57/thumbnail.jpg',
        'short_description': 'Construa, lute e sobreviva no Battle Royale mais popular do mundo.',
        'game_url': 'https://www.freetogame.com/open/fortnite',
        'genre': 'Shooter',
        'platform': 'PC (Windows)',
        'publisher': 'Epic Games',
        'developer': 'Epic Games',
        'release_date': '2017-09-26',
        'freetogame_profile_url': 'https://www.freetogame.com/fortnite',
      },
    ];

    var list = samples.map((json) => GameModel.fromJson(json)).toList();

    if (platform == 'windows') {
      list = list.where((g) => g.platform.toLowerCase().contains('windows')).toList();
    } else if (platform == 'browser') {
      list = list.where((g) => g.platform.toLowerCase().contains('browser')).toList();
    }

    if (category != 'all') {
      list = list.where((g) => g.genre.toLowerCase().contains(category.toLowerCase())).toList();
    }

    if (sortBy == 'alphabetical') {
      list.sort((a, b) => a.title.compareTo(b.title));
    } else if (sortBy == 'release-date') {
      list.sort((a, b) => b.releaseDate.compareTo(a.releaseDate));
    }

    return list;
  }
}