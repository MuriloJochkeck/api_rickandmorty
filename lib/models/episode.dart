// Conversão entre texto JSON e estruturas Dart.
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:api_rickandmorty/models/character.dart';

// Entidade que representa um episódio.
class Episode {
  int id;
  String name;
  String airDate;
  String episode;
  List<String> characters;
  String url;
  String created;

  Episode({
    required this.id,
    required this.name,
    required this.airDate,
    required this.episode,
    required this.characters,
    required this.url,
    required this.created,
  });

  factory Episode.fromJson(Map<String, dynamic> json) => Episode(
    id: json['id'],
    name: json['name'],
    airDate: json['air_date'],
    episode: json['episode'],
    characters: List<String>.from(json['characters']),
    url: json['url'],
    created: json['created'],
  );

  /// Busca um episódio a partir da URL da API e retorna o objeto [Episode].
  static Future<Episode?> fetchByUrl(String episodeUrl) async {
    try {
      final response = await http.get(Uri.parse(episodeUrl));
      if (response.statusCode == 200) {
        return Episode.fromJson(json.decode(response.body));
      }
    } catch (_) {}
    return null;
  }

  /// Busca o nome de um episódio a partir da URL da API.
  /// Retorna 'Unknown' caso não consiga obter o dado.
  static Future<String> fetchNameByUrl(String episodeUrl) async {
    final episode = await fetchByUrl(episodeUrl);
    return episode?.name ?? 'Unknown';
  }
}

// Resposta paginada de episódios.
class EpisodeResponse {
  Info info;
  List<Episode> results;

  EpisodeResponse(
    {
      required this.info,
      required this.results,
    }
  );

  factory EpisodeResponse.fromJson(Map<String, dynamic> json) => EpisodeResponse(
    info: Info.fromJson(json['info']),
    results: List<Episode>.from(
      json['results'].map((x) => Episode.fromJson(x))),
  );
}
