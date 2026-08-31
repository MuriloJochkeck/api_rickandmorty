// Conversão entre texto JSON e estruturas Dart.
import 'dart:convert';
import 'package:http/http.dart' as http;

// Metadados de paginação retornados pela API.
class Info {
  int count;
  int pages;
  String? next;
  String? prev;

  Info({
    required this.count,
    required this.pages,
    this.next,
    this.prev,
  });

  factory Info.fromJson(Map<String, dynamic> json) => Info(
    count: json['count'],
    pages: json['pages'],
    next: json['next'],
    prev: json['prev'],
  );
}

// Entidade que representa um personagem.
class Character {
  int id;
  String name;
  String status;
  String? species; // Retirar temporário
  String type;
  String gender;
  Map? origin;
  Map? location;
  String image;
  List<String>? episode;
  String url;
  String created;

  Character(
    {
      required this.id,
      required this.name,
      required this.status,
      this.species, 
      required this.type,
      required this.gender,
      this.origin,
      this.location,
      required this.image,
      this.episode,
      required this.url,
      required this.created,
  });

  factory Character.fromJson(Map<String, dynamic> json) => Character(
    id: json['id'],
    name: json['name'],
    status: json['status'],
    species: json['species'],
    type: json['type'],
    gender: json['gender'],
    origin: json['origin'],
    location: json['location'],
    image: json['image'],
    episode: json['episode'] != null
        ? List<String>.from(json['episode'])
        : null,
    url: json['url'],
    created: json['created'],
  );

  /// Busca um personagem a partir da URL da API e retorna o objeto [Character].
  static Future<Character?> fetchByUrl(String characterUrl) async {
    try {
      final response = await http.get(Uri.parse(characterUrl));
      if (response.statusCode == 200) {
        return Character.fromJson(json.decode(response.body));
      }
    } catch (_) {}
    return null;
  }

  /// Busca o nome de um personagem a partir da URL da API.
  /// Retorna 'Unknown' caso não consiga obter o dado.
  static Future<String> fetchNameByUrl(String characterUrl) async {
    final character = await fetchByUrl(characterUrl);
    return character?.name ?? 'Unknown';
  }
}

// Resposta paginada de personagens.
class CharacterResponse {
  Info info;
  List<Character> results;

  CharacterResponse(
    {
      required this.info,
      required this.results,
    }
  );

  factory CharacterResponse.fromJson(Map<String, dynamic> json) => CharacterResponse(
    info: Info.fromJson(json['info']),
    results: List<Character>.from(
      json['results'].map((x) => Character.fromJson(x))),
  );
}
