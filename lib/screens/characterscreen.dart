import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:api_rickandmorty/models/character.dart';
import 'package:api_rickandmorty/models/episode.dart';

class Characterscreen extends StatefulWidget {
  const Characterscreen({super.key});

  @override
  State<Characterscreen> createState() => _CharacterscreenState();
}

class _CharacterscreenState extends State<Characterscreen> {
  final ScrollController _scrollController = ScrollController();

  List<Character> listaPersonagens = [];

  int paginaAtual = 1;

  bool carregando = false;

  bool temMaisPaginas = true;

  @override
  void initState() {
    super.initState();

    _carregarPersonagens();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 300 &&
          !carregando &&
          temMaisPaginas) {
        _carregarPersonagens();
      }
    });
  }

  Future<void> _carregarPersonagens() async {
    if (carregando || !temMaisPaginas) {
      return;
    }

    setState(() {
      carregando = true;
    });

    try {
      final response = await http.get(
        Uri.parse(
          'https://rickandmortyapi.com/api/character/?page=$paginaAtual',
        ),
      );

      if (response.statusCode == 200) {
        final dados = json.decode(response.body);

        final characterResponse =
            CharacterResponse.fromJson(dados);

        setState(() {
          listaPersonagens.addAll(characterResponse.results);

          paginaAtual++;

          if (characterResponse.info['next'] == null) {
            temMaisPaginas = false;
          }

          carregando = false;
        });
      } else {
        setState(() {
          carregando = false;
        });

        throw Exception(
          'Falha ao carregar os dados. Código: ${response.statusCode}',
        );
      }
    } catch (e) {
      setState(() {
        carregando = false;
      });

      print('Erro ao carregar personagens: $e');
    }
  }

  // Define a cor do status
  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'alive':
        return Colors.green;

      case 'dead':
        return Colors.red;

      case 'unknown':
        return Colors.grey;

      default:
        return Colors.black;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Personagens'),
      ),

      body: listaPersonagens.isEmpty && carregando
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ListView.builder(
              controller: _scrollController,

              // +1 para colocar o loading no final
              itemCount: listaPersonagens.length + 1,

              itemBuilder: (context, index) {
                // Último item = loading
                if (index == listaPersonagens.length) {
                  if (!temMaisPaginas) {
                    return const SizedBox(
                      height: 30,
                    );
                  }

                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final character = listaPersonagens[index];

                return _CharacterCard(
                  character: character,
                  getStatusColor: getStatusColor,
                );
              },
            ),
    );
  }
}


/// Widget do card do personagem
class _CharacterCard extends StatefulWidget {
  final Character character;
  final Color Function(String) getStatusColor;

  const _CharacterCard({
    required this.character,
    required this.getStatusColor,
  });

  @override
  State<_CharacterCard> createState() => _CharacterCardState();
}

class _CharacterCardState extends State<_CharacterCard> {
  String? _firstEpisodeName;

  @override
  void initState() {
    super.initState();

    _loadFirstEpisode();
  }

  void _loadFirstEpisode() async {
    final episodes = widget.character.episode;

    if (episodes != null && episodes.isNotEmpty) {
      final name = await Episode.fetchNameByUrl(
        episodes[0],
      );

      if (mounted) {
        setState(() {
          _firstEpisodeName = name;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final character = widget.character;

    final statusColor =
        widget.getStatusColor(character.status);

    final locationName =
        character.location?['name'] ?? 'Unknown';

    final speciesText =
        character.species ?? 'Unknown';

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),

      decoration: BoxDecoration(
        color: const Color(0xFF3C3E44),
        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Imagem do personagem
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              bottomLeft: Radius.circular(12),
            ),

            child: Image.network(
              character.image,

              width: 150,
              height: 182,

              fit: BoxFit.cover,

              errorBuilder: (
                context,
                error,
                stackTrace,
              ) {
                return Container(
                  width: 150,
                  height: 182,
                  color: Colors.grey,
                  child: const Icon(
                    Icons.image_not_supported,
                    color: Colors.white,
                  ),
                );
              },
            ),
          ),

          // Informações do personagem
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  // Nome
                  Text(
                    character.name,

                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),

                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 4),

                  // Status
                  Row(
                    children: [

                      Container(
                        width: 9,
                        height: 9,

                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),

                      const SizedBox(width: 6),

                      Expanded(
                        child: Text(
                          character.status,

                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),

                          maxLines: 1,
                          overflow:
                              TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Last known location
                  Text(
                    'Last known location:',

                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    locationName,

                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                    ),

                    maxLines: 1,
                    overflow:
                        TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 12),

                  // First seen in
                  Text(
                    'First seen in:',

                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    _firstEpisodeName ?? 'Loading...',

                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                    ),

                    maxLines: 1,
                    overflow:
                        TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class CharacterResponse {
  final Map<String, dynamic> info;
  final List<Character> results;

  CharacterResponse({
    required this.info,
    required this.results,
  });

  factory CharacterResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return CharacterResponse(
      info: json['info'],
      results: (json['results'] as List)
          .map((e) => Character.fromJson(e))
          .toList(),
    );
  }
}