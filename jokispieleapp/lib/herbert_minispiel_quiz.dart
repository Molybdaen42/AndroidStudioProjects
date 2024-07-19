import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'database.dart';

bool? weiter;
Map<String,bool> antworten = {};

///Quiz
Future<void> herbertMinispiel(final DatabaseSpiele database, BuildContext context) async {
  try {
    //random Frage aussuchen
    //Wie viele Spiele in dieser Kartei haben mich im Namen?
    //Welche der folgenden Kirchen gehören zum Kirchenkreis?
    //In welcher Sportart treten alljährlich die Gemeinden des Kirchenkreises in Merzbach gegeneinander an? -> Jugger
    //Wie heißt die Jugendeinrichtung in Merzbach? -> Jugendbildungsstätte, Jugendakademie, Jugendseminarhaus
    //Wem habt ihr mich zu verdanken? -> Dennis, Inge oder Rainer
    //Welches Geräusch entsteht, wenn du mich drückst? -> Werwolf, Katze oder Blauwal
    //herbert: JUCHU!

    //{Frage: {richtige Antworten : true, falsche Antworten : false}}
    final Map<String,dynamic> fragen = await database.getQuizfragen(); // dynamic = Map<String,bool>

    /*List<int> nrList = []; //Anzahl der Fragen
    for (int i = 0; i < fragen.length; i++)
      nrList.add(i);
    nrList.shuffle();

    for (int nr in nrList) {
      weiter = false;*/
    int nr = Random().nextInt(fragen.length);
      await showDialog<void>(
          context: context,
          builder: (BuildContext context) {
            final String fragentext = fragen.keys.elementAt(nr);
            List<String> richtigeAntworten = [];
            List<String> falscheAntworten = [];
            Map<String,bool> alleAntworten = Map<String,bool>.from(fragen[fragentext]);
            for (MapEntry eintrag in alleAntworten.entries){
              if (eintrag.value)
                richtigeAntworten.add(eintrag.key);
              else
                falscheAntworten.add(eintrag.key);
            }

            antworten.clear();
            for (String s in richtigeAntworten)
              if (!antworten.containsKey(
                  s)) //wenn die Auswahl noch nicht getroffen wurde (wegen setState())
                antworten[s] = false;
            for (String s in falscheAntworten)
              if (!antworten.containsKey(
                  s)) //wenn die Auswahl noch nicht getroffen wurde (wegen setState())
                antworten[s] = false;

            List<Widget> buttons;
            if (richtigeAntworten.length == 1) {
              //Simple Choice
              buttons = [
                ElevatedButton(child: Text(richtigeAntworten[0]),
                    onPressed: () => richtig(context))
              ];
              buttons.addAll(List.generate(falscheAntworten.length,
                      (i) =>
                      ElevatedButton(child: Text(falscheAntworten[i]),
                          onPressed: () => falsch(context))));
              buttons.shuffle(Random.secure());
            } else {
              // Multiple Choice
              buttons = List.generate(richtigeAntworten.length,
                      (i) => CheckItem(richtigeAntworten[i]));
              buttons.addAll(List.generate(falscheAntworten.length,
                      (i) => CheckItem(falscheAntworten[i])));
              buttons.shuffle();

              buttons.add(
                  ElevatedButton(child: Text('bestätigen'), onPressed: () async {
                    bool bestanden = true;
                    antworten.forEach((key, value) {
                      if ((value && !richtigeAntworten.contains(key)) ||
                          (!value && richtigeAntworten.contains(key)))
                        bestanden = false;
                    });
                    if (bestanden)
                      await richtig(context);
                    else
                      await falsch(context);
                  }));
            }
            return AlertDialog(
                scrollable: true,
                backgroundColor: Colors.deepPurple[50],
                title: Text(
                    'Herbert fragt:', style: TextStyle(color: Colors.black)),
                content: Column(
                    children: [
                      Text(fragentext, style: TextStyle(color: Colors.black)),
                      const Divider(
                          height: 40, thickness: 2, color: Colors.black),
                      Column(children: buttons),
                    ]));
          });
      /*for (int i = 0; i < 999999 && !(weiter ?? true); i++) {
        await Future.delayed(Duration(milliseconds: 100));
      }
      if (!(weiter ?? true)) //wenn die Zeit durchgelaufen ist
        Navigator.pop(context);
    }*/
  }catch(err){
    if(err.toString() != "Looking up a deactivated widget's ancestor is unsafe.\nAt this point the state of the widget's element tree is no longer stable.\nTo safely refer to a widget's ancestor in its dispose() method, save a reference to the ancestor by calling dependOnInheritedWidgetOfExactType() in the widget's didChangeDependencies() method."
     && err.toString() != "Null check operator used on a null value")
      database.sendError(err.toString()+'\n in herbert_minispiel > herbertMinispiel()');
  }
}

Future<void> richtig(BuildContext context) async {
  Navigator.pop(context);
  await showDialog<void>(
    context: context,
    builder: (BuildContext context) =>
      AlertDialog(
        scrollable: true,
        backgroundColor: Colors.deepPurple[50],
        title: Text(
        'Richtig!', style: TextStyle(color: Colors.black)),
        content: TextButton(child: const Text('ok'),onPressed: () => Navigator.pop(context)),
      )
  );
  weiter = true;
}
Future<void> falsch(BuildContext context) async{
  Navigator.pop(context);
  await showDialog<void>(
    context: context,
    builder: (BuildContext context) =>
      AlertDialog(
        scrollable: true,
        backgroundColor: Colors.deepPurple[50],
        title: Text(
        'Leider falsch.', style: TextStyle(color: Colors.black)),
        content: TextButton(child: const Text('ok'),onPressed: () => Navigator.pop(context)),
      )
  );
  weiter = true;
}

class CheckItem extends StatefulWidget {
  final String title;
  CheckItem(this.title);
  @override
  _CheckItemState createState() => _CheckItemState();
}

class _CheckItemState extends State<CheckItem> {
  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
        tristate: false,
        activeColor: Colors.green[700],
        title: Text(widget.title, style: TextStyle(fontSize: 14,color: Colors.black)),
        value: antworten[widget.title] ?? false,
        onChanged: (bool? value) {
          setState(() {
            antworten[widget.title] = value!;
          });
        });
  }
}
