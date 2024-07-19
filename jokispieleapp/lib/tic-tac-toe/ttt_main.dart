import 'dart:math';

import 'package:flutter/material.dart';
import 'package:jokispieleapp/database.dart';
import 'package:jokispieleapp/tic-tac-toe/game_engine.dart';
import 'package:jokispieleapp/zeug.dart';
import '../detail_screen.dart';

class TicTacToe extends StatefulWidget {
  /*final DatabaseSpiele database;
  const TicTacToe({@required this.database});*/

  @override
  State<TicTacToe> createState() => _TicTacToeState();
}

class _TicTacToeState extends State<TicTacToe> {
  final GameEngine engine = GameEngine();
  final DatabaseSpiele database = DatabaseSpiele();
  final Color appBarColor = Color.fromRGBO(0xA8,0x42,0x1D,1);
  final Color bgColor = Color.fromRGBO(0xE0,0xA7,0x77,1);

  void won(int player) async {
    try{
      String winner,text;
      switch(player){
        case 1: // player1 has won
          List<String> winnerliste = ['Du hast gewonnen!!','Juchei, der Sieg ist deiner!','Herbert hat verloren :(','Du > Herbert','WIN!'];
          winner = winnerliste[Random().nextInt(winnerliste.length)];
          text = '\nHerbert fordet eine Revange.';
          break;
        case 2: // player2 has won
          List<String> winnerliste = ['Du hast verloren!','Herbert hat gesiegt!','Schade, der Sieg ist *nicht* deiner :(','Der Sieg geht an Herbert.','Du < Herbert','LOST!'];
          winner = winnerliste[Random().nextInt(winnerliste.length)];
          text = '\nWillst du eine Revange?';
          break;
        default: // remis
          List<String> winnerliste = ['Remis!','Unentschieden!','... und sie waren sich ebenbürtig.'];
          winner = winnerliste[Random().nextInt(winnerliste.length)];
          text = '\nJetzt kann es nur eine Wiederholung entscheiden. Bist du bereit dafür?';
      }
      await showDialog<void>(
        context: context,
        builder: (buildContext) => AlertDialog(
          title: Text(winner,/*style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)*/),
          content: Text(text,/*style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)*/),
          actionsAlignment: MainAxisAlignment.center,

          actions: [
            RoundButton(
              bgColor: bgColor,
              onPressed: () {
                engine.reset(); //Da engine eine Singleton-Klasse ist, wird es bei einem erneuten Aufruf nicht erneuert -> reset() schon mal im Voraus
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: Row(
                  children: [Text(" Nein danke, gerade nicht. ",style: TextStyle(color: appBarColor)),
                    Icon(Icons.clear,color: Colors.redAccent)],
                  mainAxisSize: MainAxisSize.min
              ),
            ),
            RoundButton(
              bgColor: bgColor,
              onPressed: () {
                engine.reset();
                Navigator.pop(context);
              },
              child: Row(
                  children: [Text(" Gerne! ",style: TextStyle(color: appBarColor)),
                    Icon(Icons.check,color: Colors.green)],
                  mainAxisSize: MainAxisSize.min
              ),
            ),
          ],
          backgroundColor: appBarColor.withOpacity(0.7),//const Color.fromRGBO(255,255,255,0.7),
        ),
      );
    }catch(err){database.sendError(err.toString()+'\n in tic-tac-toe/ttt_main > TicTacToe > won()');}
  }

  @override
  void initState() {
    engine.winning_message = won;
    engine.update = () => setState(() {});
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    try{
      return Scaffold(
        appBar: AppBar(
          title: Text('Tic-Tac-Toe gegen Herbert'),
          actions: [
            IconButton(
              onPressed: () {
                Navigator.push<Widget>(
                  context,
                  MaterialPageRoute<Widget>(
                      builder: (BuildContext context) =>
                          DetailScreen(database,'Tic-Tac-Toe\noder: Kreis und Kreuz\noder: Drei gewinnt',
                              Theme.of(context).brightness == Brightness.dark
                                  ? appBarColor
                                  : Colors.indigoAccent)));
              },
              icon: const Icon(Icons.help_center),
              tooltip: 'Wie geht Tic-Tac-Toe?',
          )],
          backgroundColor: appBarColor,
        ),
        backgroundColor: bgColor,
        body: Scrollbar(
          thickness: 2,
          child: ListView(
            children: <Widget>[
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(' Kannst du gegen\nHerbert gewinnen?',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    Container(height: 50,),
                    engine.show(),
                    Container(height: 20,),
                    Text(engine.player != 0 ? engine.player == 1 ? 'Du bist dran!' : 'Herbert ist am Zug.' : 'Game Over.',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          fixedColor: Theme.of(context).brightness == Brightness.dark ? Colors.grey[400] : Colors.grey[700],//Color.fromRGBO(0x1D,0x2E,0xA8,1),//(0x4F,0x53,0x75,1),
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.add),
              label: "neues Spiel",
              tooltip: 'neues Spiel beginnen',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.wifi_protected_setup),
              label: "Herbert: ${engine.player2_isComputer == 0 ? "Mensch" : "${engine.player2_isComputer == 1 ? "Noob-" : "Op-"}Computer"}",
              tooltip: 'Wer soll Herbert sein?',
            ),
          ],
          onTap: (int index){
            switch (index){
              case 0: //neues Spiel
                engine.reset();
                setState(() {});
                break;
              case 1: //Computer oder zweiter Spieler?
                engine.changeP2();
                setState(() {});
                break;
            }
          },
        ),// This trailing comma makes auto-formatting nicer for build methods.
      );
    }catch(err){
      database.sendError(err.toString()+'\n in tic-tac-toe/ttt_main > TicTacToe > build()');
      return Container();
    }
  }
}