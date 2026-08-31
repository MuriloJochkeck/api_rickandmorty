// Conversão do JSON retornado pela API.
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:api_rickandmorty/models/episode.dart';
import 'package:api_rickandmorty/models/character.dart';

// Tela que lista episódios usando um FutureBuilder.
class Episodescreen extends StatefulWidget {

  @override
  State<Episodescreen> createState() => _EpisodescreenState();
}

// Estado da tela de episódios.
class _EpisodescreenState extends State<Episodescreen> {
  Future<List<Episode>> pageData() async {
    // Essa função vai fazer a requisição na API e retornar os resultados.
      final response = await http.get(
        Uri.parse("https://rickandmortyapi.com/api/episode/?page=1"));

      if(response.statusCode == 200) {
      return EpisodeResponse.fromJson(json.decode(response.body)).results;
    } else {
      throw Exception("Falha ao carregar os dados. Código: ${response.statusCode}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Lista de Episódios")),
      body: FutureBuilder(future: pageData(),
      builder:  (context, snapshot) {
        switch (snapshot.connectionState) {
          case ConnectionState.active:
          case ConnectionState.waiting:
            return Center(child: CircularProgressIndicator());
          case ConnectionState.none:
            return AlertDialog(title: Text("Não há conexão com a internet"));
          case ConnectionState.done:
            if (!snapshot.hasData) {
              return Center(child: CircularProgressIndicator());
            } else {
              // Se tiver informações
              List<Episode> listaEpisodios = snapshot.data as List<Episode>;
              return ListView.builder(
                itemCount: listaEpisodios.length,
                itemBuilder: (context, index) {
                  final episode = listaEpisodios[index];
                  return _EpisodeCard(episode: episode);
                },
              );
            }
        }
      }),
    );
  }
}

/// Widget do card do episódio no formato da referência.
// Card visual de um episódio.
class _EpisodeCard extends StatefulWidget {
  final Episode episode;

  const _EpisodeCard({
    required this.episode,
  });

  @override
  State<_EpisodeCard> createState() => _EpisodeCardState();
}

class _EpisodeCardState extends State<_EpisodeCard> {
  String? _firstCharacterName;

  @override
  void initState() {
    super.initState();
    _loadFirstCharacter();
  }

  void _loadFirstCharacter() async {
    final characters = widget.episode.characters;
    if (characters.isNotEmpty) {
      final name = await Character.fetchNameByUrl(characters[0]);
      if (mounted) {
        setState(() {
          _firstCharacterName = name;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final episode = widget.episode;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF3C3E44),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Nome do episódio
            Text(
              episode.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),

            // Código do episódio
            Text(
              episode.episode,
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),

            // Data de exibição
            Text(
              'Air date:',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              episode.airDate,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 12),

            // Quantidade de personagens
            Text(
              'Characters:',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${episode.characters.length}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 12),

            // Primeiro personagem
            Text(
              'First character:',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _firstCharacterName ?? 'Loading...',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
