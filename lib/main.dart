// Widgets básicos do Flutter e componentes Material.
import 'package:flutter/material.dart';
import 'package:api_rickandmorty/screens/characterscreen.dart';
import 'package:api_rickandmorty/screens/episodescreen.dart';

// Ponto de entrada do aplicativo.
void main() {
  runApp(MaterialApp(home: TelaInicial()));
}

// Tela inicial com atalhos para as áreas do aplicativo.
class TelaInicial extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Rick and Morty API')),
      body: Center(
        child: ListView(
          children: [
            GestureDetector(
              onTap: () {
                // Vai para uma nova página
                Navigator.push(context, 
                MaterialPageRoute(builder: (context) => Characterscreen()));
              },
              child: CircleAvatar(
                child: Image.asset('images/characters.png'),
                radius: 70,
              ),
            ),
            Center(
              child: Text(
                "Personagens",
                style: TextStyle(fontSize: 20),
              ),
            ),

            GestureDetector(
              onTap: () {
                // Vai para uma nova página
                Navigator.push(context,
                MaterialPageRoute(builder: (context) => Episodescreen()));
              },
              child: CircleAvatar(
                child: Image.asset('images/episodes.png'),
                radius: 70,
              ),
            ),
            Center(
              child: Text(
                "Episodios",
                style: TextStyle(fontSize: 20),
              ),
            ),

            GestureDetector(
              onTap: () {
                // Vai para uma nova página
              },
              child: CircleAvatar(
                child: Image.asset('images/locations.png'),
                radius: 70,
              ),
            ),
            Center(
              child: Text(
                "Locais",
                style: TextStyle(fontSize: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
