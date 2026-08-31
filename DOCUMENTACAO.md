# Documentação do projeto

Este projeto é um aplicativo Flutter que consulta a API pública do Rick and
Morty. O fluxo principal é:

`main.dart` → `Characterscreen` → requisição paginada → `Character` →
`_CharacterCard`.

## `lib/screens/characterscreen.dart`

### Imports

- `dart:convert`: fornece `json.decode`, que transforma a resposta textual em mapas e listas Dart.
- `flutter/material.dart`: fornece os widgets, cores, espaçamentos e layout.
- `package:http/http.dart`: fornece `http.get` para chamadas HTTP.
- `models/character.dart`: fornece o objeto `Character`.
- `models/episode.dart`: fornece `Episode.fetchNameByUrl`.

### Tela e estado

`Characterscreen` é um `StatefulWidget` porque seus dados mudam enquanto a
tela está aberta. O `_CharacterscreenState` mantém `_scrollController`,
`listaPersonagens`, `paginaAtual`, `carregando` e `temMaisPaginas`. Eles
representam, respectivamente, a rolagem, os resultados acumulados, a próxima
página, a existência de uma requisição e a existência de mais páginas.

### Inicialização e paginação

`initState` chama `_carregarPersonagens` para buscar a primeira página e
registra um listener no controlador de rolagem. Quando a posição chega a 300
pixels do fim, o listener busca a próxima página, desde que não haja outra
requisição e ainda existam resultados.

`_carregarPersonagens` segue esta sequência:

1. verifica `carregando` e `temMaisPaginas`;
2. marca `carregando` como `true` com `setState`;
3. monta a URL usando `paginaAtual`;
4. faz `http.get` e aguarda a resposta com `await`;
5. aceita o status HTTP 200;
6. decodifica `response.body` com `json.decode`;
7. cria `CharacterResponse.fromJson`;
8. adiciona os resultados à lista existente;
9. incrementa `paginaAtual`;
10. verifica `info['next']`; se for nulo, encerra a paginação;
11. desativa o carregamento;
12. em caso de erro, desativa o carregamento e registra a exceção.

### Construção da tela

`build` retorna um `Scaffold` com `AppBar` e corpo. Durante a primeira busca,
o corpo mostra um `CircularProgressIndicator` central. Depois,
`ListView.builder` cria os cards sob demanda. O `itemCount` tem `+1` para
reservar um rodapé: ele mostra loading enquanto há páginas ou espaço vazio
quando a última página já foi carregada. `dispose` libera o controlador.

### `_CharacterCard`

O card é `StatefulWidget` porque o nome do primeiro episódio é obtido em uma
segunda chamada assíncrona. `_loadFirstEpisode` lê as URLs, verifica se existe
uma, consulta a primeira, verifica `mounted` e salva o nome com `setState`.

No `build`, `Container` define margem, cor e bordas. `Row` coloca a imagem e
as informações lado a lado. `ClipRRect` arredonda a imagem, `Image.network`
carrega a URL remota e `errorBuilder` exibe um ícone se o download falhar.
`Expanded` usa o espaço restante para a coluna de textos. `TextOverflow.ellipsis`
evita que nomes longos quebrem o layout.

### `CharacterResponse`

Representa a resposta paginada específica da tela. `info` guarda metadados,
especialmente `next`, e `results` guarda os personagens. A factory `fromJson`
converte cada item JSON em `Character`.

## Demais arquivos

- `lib/main.dart`: inicia o Flutter com `runApp`, cria a tela inicial e navega para personagens e episódios.
- `lib/models/character.dart`: define `Info`, `Character` e os conversores da resposta de personagens.
- `lib/models/episode.dart`: define `Episode`, converte episódios e oferece buscas por URL e nome.
- `lib/screens/episodescreen.dart`: busca a primeira página de episódios com `FutureBuilder` e mostra cards.
- `lib/screens/characterlist.dart`: está vazio e não participa do fluxo atual.
- `test/widget_test.dart`: contém o teste padrão gerado pelo Flutter.

## Observações técnicas

- `speciesText` é calculado no card, mas ainda não é exibido.
- A tela de personagens e `models/character.dart` declaram `CharacterResponse`.
  Essa duplicidade deve ser removida ou renomeada em uma futura manutenção.
- As mensagens da interface estão parcialmente em inglês.
