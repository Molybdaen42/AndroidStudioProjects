import 'package:flutter/material.dart';
import 'package:jokispieleapp/database.dart';
import 'package:jokispieleapp/tic-tac-toe/game_engine.dart';
import '../detail_screen.dart';

class TicTacToe extends StatefulWidget {
  final DatabaseSpiele database;
  const TicTacToe({@required this.database});

  @override
  State<TicTacToe> createState() => _TicTacToeState();
}

class _TicTacToeState extends State<TicTacToe> {
  final GameEngine engine = GameEngine();

  void won(int player) async {
    String winner,text; //ToDo: mehrere verschiedene Texte -> randomisieren
    switch(player){
      case 1: // player1 has won
        winner = 'Du hast gewonnen!!';
        text = '\nHerbert fordet eine Revange.';
        break;
      case 2: // player2 has won
        winner = 'Herbert hat gesiegt!';
        text = '\nWillst du eine Revange?';
        break;
      default: // remis
        winner = 'Remis!';
        text = '\nJetzt kann es nur eine Wiederholung entscheiden. Bist du bereit dafür?';
    }
    await showDialog<void>(
      context: context,
      builder: (buildContext) => AlertDialog(
        title: Text(winner,style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        content: Text(text,style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text(" Nein danke, gerade nicht. ",style: TextStyle(color: Colors.redAccent,backgroundColor: Colors.white)),
          ),
          TextButton(
            onPressed: () {
              engine.reset();
              Navigator.pop(context);
            },
            child: const Text(" Gerne! ",style: TextStyle(color: Colors.greenAccent,backgroundColor: Colors.white)),
          ),
        ],
        backgroundColor: const Color.fromRGBO(255,255,255,0.7),
      ),
    );
  }

  @override
  void initState() {
    engine.winning_message = won;
    engine.update = () => setState(() {});
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Color bgColor = Color.fromRGBO(0xA8,0x42,0x1D,1);
    return Scaffold(
      appBar: AppBar(
        title: Text('Tic-Tac-Toe gegen Herbert'),
        actions: [IconButton(
          onPressed: () {
            Navigator.push<Widget>(
                context,
                MaterialPageRoute<Widget>(
                    builder: (BuildContext context) =>
                        DetailScreen(widget.database,'Tic-Tac-Toe\noder: Kreis und Kreuz\noder: Drei gewinnt',
                            Theme.of(context).brightness == Brightness.dark
                                ? bgColor
                                : Colors.indigoAccent)));
          },
          icon: const Icon(Icons.help_center),
        )],
        backgroundColor: bgColor,
      ),
      backgroundColor: Color.fromRGBO(0xE0,0xA7,0x77,1),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(' Kannst du gegen\nHerbert gewinnen?',
              style: Theme.of(context).textTheme.headline4,
            ),
            Container(height: 50,),
            engine.show(),
            Container(height: 20,),
            Text(engine.player != 0 ? engine.player == 1 ? 'Du bist dran!' : 'Herbert ist am Zug.' : 'Game Over.',
              style: Theme.of(context).textTheme.headline4,
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        fixedColor: Colors.grey[400],//Color.fromRGBO(0x1D,0x2E,0xA8,1),//(0x4F,0x53,0x75,1),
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
  }
}