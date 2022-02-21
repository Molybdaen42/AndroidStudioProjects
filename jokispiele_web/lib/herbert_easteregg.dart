import 'package:flutter/material.dart';
import 'database.dart';
import 'herbert_minispiel.dart';
import 'add.dart';
import 'tic-tac-toe/ttt_main.dart';

class Herbert {
  DatabaseSpiele _database;
  Herbert(this._database);

  ///Ruft ein Bild von Herbert auf mit einer Meldung, dass man Herbert gefunden hat. Pokeball und erheiternder Dialog inkl.
  void herbert(BuildContext context){
    try{
      showDialog<void>(
        context: context,
        builder: (BuildContext context) =>
            AlertDialog(
              scrollable: true,
              backgroundColor: Colors.lightGreenAccent,
              title: Text('Super! Du hast Herbert gefunden!',style: TextStyle(color: Colors.black)),
              content: Image(image: AssetImage('assets/Herbert.jpg')),
              actions: <Widget>[
                TextButton(
                  child: Text('HERBERT!!!',style: TextStyle(color: Colors.green)),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
                TextButton(
                  child: Text('Ich will mit ihm spielen!',style: TextStyle(color: Colors.green)),
                  onPressed: () {
                    try{
                      Navigator.pop(context);
                      showDialog<void>(
                        context: context,
                        builder: (BuildContext context) => AlertDialog(
                          scrollable: true,
                          backgroundColor: Colors.lightBlue[100],
                          title: Text('Was für ein Spiel gefällt Herbert wohl?',style: TextStyle(color: Colors.black)),
                          content: Column(children: [
                            TextButton(
                              child: Text('Lass uns ein Quiz veranstalten!',style: TextStyle(color: Colors.green)),
                              onPressed: () async {
                                try{
                                  Navigator.pop(context);
                                  await herbertMinispiel(_database, context);
                                }catch(err){
                                  if(err.toString() == "Looking up a deactivated widget's ancestor is unsafe.\nAt this point the state of the widget's element tree is no longer stable.\nTo safely refer to a widget's ancestor in its dispose() method, save a reference to the ancestor by calling dependOnInheritedWidgetOfExactType() in the widget's didChangeDependencies() method.")
                                    herbertMinispiel(_database, context);
                                  else
                                    _database.sendError(err.toString()+'\n in herbert_easteregg > Flatbutton(Quiz))');
                                }
                              },
                            ),
                            TextButton(
                              child: Text('Oder lieber Tic-Tac-Toe?',style: TextStyle(color: Colors.blueAccent)),
                              onPressed: () {
                                try{
                                  Navigator.pop(context);
                                  Navigator.push<Widget>(
                                      context,
                                      MaterialPageRoute<Widget>(
                                          builder: (BuildContext context) =>
                                              TicTacToe()));
                                }catch(err){_database.sendError(err.toString()+'\n in herbert_easteregg > Flatbutton(Tic-Tac-Toe)');}
                              },
                            ),
                            TextButton(
                              child: Text('Ich werfe einen Pokeball auf ihn.',style: TextStyle(color: Colors.deepOrangeAccent)),
                              onPressed: () {
                                try{
                                  Navigator.pop(context);
                                  showDialog<void>(
                                      context: context,
                                      builder: (BuildContext context) => AlertDialog(
                                        title: Text('Sag mal, geht es dir noch gut?!'),
                                        content: Text('Denkst du wirklich, Herbert wäre ein armseliges Pokemon, das man einfach so einfangen könnte und dürfte?\n'
                                            'Da hast du dich aber kräftig geschnitten!\n'
                                            'Herbert mag zwar manchmal wie ein Werwolf klingen, doch er hat Rechte. Und die lässt er sich nicht nehmen.\n'
                                            'SCHÄM DICH!!'),
                                        actions: <Widget>[
                                          TextButton(
                                            child: Text('Ich bereue meinen schreckliche Tat und denke mir als Entschuldigung ein neues Spiel aus!',style: TextStyle(color: Colors.amber)),
                                            onPressed: () {
                                              try{
                                                Navigator.pop(context);
                                                Navigator.push<Widget>(
                                                    context,
                                                    MaterialPageRoute<Widget>(
                                                        builder: (BuildContext context) =>
                                                            AddSpiel(_database)));
                                              }catch(err){_database.sendError(err.toString()+'\n in herbert_easteregg > Flatbutton(Pokeball) > Flatbutton(AddSpiel)');}
                                            },
                                          ),
                                        ],
                                      )
                                  );
                                }catch(err){_database.sendError(err.toString()+'\n in herbert_easteregg > Flatbutton(Pokeball)');}
                              },
                            ),
                          ]),
                        ),
                      );
                    }catch(err){_database.sendError(err.toString()+'\n in herbert_easteregg > Flatbutton(Spielen)');}
                  },
                ),
              ],
            ),
      );
    }catch(err){_database.sendError(err.toString()+'\n in herbert_easteregg > herbert()');}
  }
}