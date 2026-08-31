// Permite decodificar o texto JSON recebido da API.
import 'dart:convert';
// Disponibiliza os widgets e as cores do Material Design.
import 'package:flutter/material.dart';
// Cliente HTTP usado para fazer requisições GET.
import 'package:http/http.dart' as http;
// Modelo que representa um personagem.
import 'package:api_rickandmorty/models/character.dart';
// Modelo usado para buscar o nome do primeiro episódio.
import 'package:api_rickandmorty/models/episode.dart';

/// Tela que lista personagens da API do Rick and Morty.
/// É Stateful porque a lista e o carregamento mudam durante a execução.
class Characterscreen extends StatefulWidget {
  /// Constrói a tela; [key] é opcional e identifica o widget.
  const Characterscreen({super.key});

  /// Cria o estado privado associado à tela.
  @override
  State<Characterscreen> createState() => _CharacterscreenState();
}

/// Estado mutável da tela de personagens.
class _CharacterscreenState extends State<Characterscreen> {
  /// Controla a rolagem e detecta a proximidade do final da lista.
  final ScrollController _scrollController = ScrollController();

  /// Personagens já carregados e exibidos.
  List<Character> listaPersonagens = [];

  /// Página que será solicitada na próxima chamada à API.
  int paginaAtual = 1;

  /// Impede requisições concorrentes.
  bool carregando = false;

  /// Indica se ainda existe outra página de resultados.
  bool temMaisPaginas = true;

  /// Inicializa o estado uma única vez.
  @override
  void initState() {
    // Inicializa o State da classe pai.
    super.initState();
    // Solicita a primeira página assim que a tela é criada.
    _carregarPersonagens();
    // Executa este callback sempre que o usuário rolar a lista.
    _scrollController.addListener(() {
      // Busca antes do fim para que o próximo conteúdo esteja pronto.
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 300 &&
          // Não busca enquanto outra requisição estiver em andamento.
          !carregando &&
          // Não busca depois que a API indicar a última página.
          temMaisPaginas) {
        // A função incrementa paginaAtual depois de obter a resposta.
        _carregarPersonagens();
      }
    });
  }

  /// Busca uma página e acrescenta seus personagens à lista existente.
  Future<void> _carregarPersonagens() async {
    // Evita chamadas duplicadas ou chamadas após o fim da paginação.
    if (carregando || !temMaisPaginas) {
      return;
    }
    // Informa à interface que uma requisição começou.
    setState(() {
      carregando = true;
    });

    try {
      // Monta a URL da página atual e faz uma requisição GET assíncrona.
      final response = await http.get(
        Uri.parse(
          'https://rickandmortyapi.com/api/character/?page=$paginaAtual',
        ),
      );

      // Status 200 significa que a API retornou os dados corretamente.
      if (response.statusCode == 200) {
        // Converte o texto JSON em estruturas nativas do Dart.
        final dados = json.decode(response.body);
        // Converte o mapa JSON em objetos do aplicativo.
        final characterResponse = CharacterResponse.fromJson(dados);

        // Atualiza a lista e os controles em uma única reconstrução.
        setState(() {
          // Preserva os itens antigos e adiciona os novos ao final.
          listaPersonagens.addAll(characterResponse.results);
          // Prepara o contador para a próxima página.
          paginaAtual++;
          // next nulo significa que a página atual foi a última.
          if (characterResponse.info['next'] == null) {
            temMaisPaginas = false;
          }
          // Libera novas requisições.
          carregando = false;
        });
      } else {
        // Libera o indicador mesmo diante de erro HTTP.
        setState(() {
          carregando = false;
        });
        // Envia o status inesperado para o tratamento abaixo.
        throw Exception(
          'Falha ao carregar os dados. Código: ${response.statusCode}',
        );
      }
    } catch (e) {
      // Trata erros de rede, JSON inválido e respostas HTTP inesperadas.
      setState(() {
        carregando = false;
      });
      // Registra o problema sem encerrar o aplicativo.
      print('Erro ao carregar personagens: $e');
    }
  }

  /// Converte o status textual da API na cor do indicador do card.
  Color getStatusColor(String status) {
    // Aceita o status independentemente de letras maiúsculas/minúsculas.
    switch (status.toLowerCase()) {
      // Personagem vivo.
      case 'alive':
        return Colors.green;
      // Personagem morto.
      case 'dead':
        return Colors.red;
      // Status não informado ou desconhecido.
      case 'unknown':
        return Colors.grey;
      // Fallback para qualquer valor não previsto.
      default:
        return Colors.black;
    }
  }

  /// Libera recursos antes de a tela ser removida.
  @override
  void dispose() {
    // Descarta o controlador e seu listener.
    _scrollController.dispose();
    // Finaliza o descarte do State na classe pai.
    super.dispose();
  }

  /// Monta a estrutura visual da tela.
  @override
  Widget build(BuildContext context) {
    // Scaffold fornece a barra superior e a área principal.
    return Scaffold(
      // Título exibido no AppBar.
      appBar: AppBar(
        title: const Text('Lista de Personagens'),
      ),
      // Mostra o loading central durante a primeira requisição.
      body: listaPersonagens.isEmpty && carregando
          ? const Center(
              child: CircularProgressIndicator(),
            )
          // Depois do primeiro resultado, constrói a lista sob demanda.
          : ListView.builder(
              // Conecta a lista ao controlador de rolagem.
              controller: _scrollController,
              // Reserva uma posição extra para o loading do final.
              itemCount: listaPersonagens.length + 1,
              // Constrói apenas os itens necessários para a tela.
              itemBuilder: (context, index) {
                // O índice após o último personagem representa o rodapé.
                if (index == listaPersonagens.length) {
                  // Sem mais páginas, deixa um espaço visual no fim.
                  if (!temMaisPaginas) {
                    return const SizedBox(height: 30);
                  }
                  // Com mais páginas, exibe o indicador de carregamento.
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                // Obtém o personagem correspondente ao índice atual.
                final character = listaPersonagens[index];
                // Delega a aparência do personagem ao widget do card.
                return _CharacterCard(
                  character: character,
                  getStatusColor: getStatusColor,
                );
              },
            ),
    );
  }
}

/// Card visual de um personagem.
/// É Stateful porque busca o primeiro episódio separadamente.
class _CharacterCard extends StatefulWidget {
  /// Dados do personagem que serão exibidos.
  final Character character;
  /// Função do widget pai que traduz status em cor.
  final Color Function(String) getStatusColor;

  /// Construtor privado: o card só é usado neste arquivo.
  const _CharacterCard({
    required this.character,
    required this.getStatusColor,
  });

  /// Cria o estado do card.
  @override
  State<_CharacterCard> createState() => _CharacterCardState();
}

/// Estado responsável pelo carregamento complementar do card.
class _CharacterCardState extends State<_CharacterCard> {
  /// Nome do primeiro episódio, preenchido após a requisição assíncrona.
  String? _firstEpisodeName;

  /// Inicializa o card e começa a busca do episódio.
  @override
  void initState() {
    // Inicializa o State pai.
    super.initState();
    // Começa a busca sem bloquear a primeira renderização.
    _loadFirstEpisode();
  }

  /// Busca o nome do primeiro episódio do personagem.
  void _loadFirstEpisode() async {
    // A API fornece URLs de episódios relacionados.
    final episodes = widget.character.episode;
    // Só consulta a primeira URL se ela existir.
    if (episodes != null && episodes.isNotEmpty) {
      // Busca o episódio e retorna apenas seu nome.
      final name = await Episode.fetchNameByUrl(episodes[0]);
      // O card pode ter sido removido enquanto a requisição estava pendente.
      if (mounted) {
        setState(() {
          // Substitui o texto provisório pelo nome retornado.
          _firstEpisodeName = name;
        });
      }
    }
  }

  /// Constrói a representação visual do personagem.
  @override
  Widget build(BuildContext context) {
    // Alias local para tornar as expressões mais legíveis.
    final character = widget.character;
    // Define a cor do ponto conforme o status.
    final statusColor = widget.getStatusColor(character.status);
    // Lê a localização ou usa um valor padrão.
    final locationName = character.location?['name'] ?? 'Unknown';
    // Obtém a espécie ou um fallback (reservado para uso futuro).
    final speciesText = character.species ?? 'Unknown';

    // Container cria margem, fundo escuro e cantos arredondados.
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF3C3E44),
        borderRadius: BorderRadius.circular(12),
      ),
      // Row posiciona imagem e informações lado a lado.
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recorta os cantos esquerdos da imagem.
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              bottomLeft: Radius.circular(12),
            ),
            // Carrega a imagem usando a URL da API.
            child: Image.network(
              character.image,
              width: 150,
              height: 182,
              // Preenche a área sem deformar a proporção.
              fit: BoxFit.cover,
              // Mostra um ícone substituto quando a imagem falha.
              errorBuilder: (context, error, stackTrace) {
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
          // Usa o espaço restante com os dados do personagem.
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              // Empilha título, status e metadados.
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nome do personagem.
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
                  // Espaço entre nome e status.
                  const SizedBox(height: 4),
                  // Linha com o ponto colorido e o texto do status.
                  Row(
                    children: [
                      // Ponto que representa vivo, morto ou desconhecido.
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      // Separa o ponto do texto.
                      const SizedBox(width: 6),
                      // Ocupa o espaço restante disponível para o status.
                      Expanded(
                        child: Text(
                          character.status,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  // Espaço antes da localização.
                  const SizedBox(height: 12),
                  // Rótulo da última localização conhecida.
                  Text(
                    'Last known location:',
                    style: TextStyle(color: Colors.grey[400], fontSize: 13),
                  ),
                  // Espaço entre rótulo e valor.
                  const SizedBox(height: 2),
                  // Valor da localização, limitado a uma linha.
                  Text(
                    locationName,
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // Espaço antes do episódio.
                  const SizedBox(height: 12),
                  // Rótulo do primeiro episódio em que apareceu.
                  Text(
                    'First seen in:',
                    style: TextStyle(color: Colors.grey[400], fontSize: 13),
                  ),
                  // Espaço entre rótulo e valor.
                  const SizedBox(height: 2),
                  // Mostra o nome buscado ou o texto durante o carregamento.
                  Text(
                    _firstEpisodeName ?? 'Loading...',
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

/// Estrutura da resposta paginada usada por esta tela.
class CharacterResponse {
  /// Metadados da API, incluindo a URL da próxima página.
  final Map<String, dynamic> info;
  /// Personagens retornados na página atual.
  final List<Character> results;

  /// Constrói uma resposta com metadados e resultados obrigatórios.
  CharacterResponse({
    required this.info,
    required this.results,
  });

  /// Converte a resposta JSON nos tipos usados pela interface.
  factory CharacterResponse.fromJson(Map<String, dynamic> json) {
    return CharacterResponse(
      // Mantém info como mapa para consultar a chave "next".
      info: json['info'],
      // Converte cada mapa JSON em um objeto Character.
      results: (json['results'] as List)
          .map((e) => Character.fromJson(e))
          .toList(),
    );
  }
}
