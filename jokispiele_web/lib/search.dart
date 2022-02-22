import 'dart:io';

import 'package:flutter/material.dart';
import 'infotext.dart';
import 'querkant_swipebuttons.dart';
import 'herbert_progress_indicator.dart';
import 'search_item.dart';
import 'database.dart';
import 'spiel_item.dart';
import 'zeug.dart';

class Search extends StatefulWidget {
  final DatabaseSpiele database = DatabaseSpiele();
  final wipeRight;
  Search(this.wipeRight);
  @override
  _SearchState createState() => _SearchState();
}

class _SearchState extends State<Search> {
  StringItem namen;
  BoolSearchItem inhalt; // Inhalt in die Namenssuche miteinbeziehen?
  DropdownButtonSearchItem gruppenphase;
  DropdownButtonSearchItem spielkategorie;
  IntSearchItem gruppengroesse;
  IntSearchItem alter;
  IntSearchItem dauer;
  BoolSearchItem materialien;

  Future<void> initData() async {
    try{
      namen = StringItem(widget.database,"Name des Spiels (bzw. ggf. Wort aus der Anleitung)");
      inhalt = BoolSearchItem(widget.database,'Soll auch der Inhalt durchsucht werden?',tristate:false);
      gruppengroesse = IntSearchItem(widget.database,'Gruppengröße');
      alter = IntSearchItem(widget.database,'Alter (in Jahren)');
      dauer = IntSearchItem(widget.database,'Dauer (in Minuten)');
      materialien = BoolSearchItem(widget.database,'Materialien:');
      gruppenphase = DropdownButtonSearchItem(widget.database,'Phase der Gruppe:',(await widget.database.getAlleGruppenphasen()) ?? []);
      spielkategorie = DropdownButtonSearchItem(widget.database,'Kategorie:',(await widget.database.getAlleSpielkategorien()) ?? []);
    }catch(err){widget.database.sendError(err.toString()+'\n in search > Search > initData()');}
  }
  @override
  Widget build(BuildContext context) {
    try{
      return Scaffold(
        appBar: AppBar(
          leading: InfotextButton('Suche',
'''- Nicht nur die Suche nach dem Namen ist möglich. Nein, auch nach bestimmten Gruppenphasen, Spielkategorien, dem Alter usw. usf. kann man suchen. Selbst die Gruppengröße lässt sich eintragen!
- Es werden nur die Spiele ausgegeben, die allen Suchkategorien gerecht werden, deren Felder nicht leer gelassen wurden.
- kleine Anmerkung zu "Material":
   - "Ja": Es werden alle die Spiele aussortiert, bei denen bei Material nichts eingetragen wurde.
   - "Nein": Es werden alle Spiele aussortiert, die dort irgendetwas stehen haben (und sei es "keine Materialien benötigt").
   - "<keine Auswahl>": Kein Spiel wird aussortiert.
Soll Joachim eine Möglichkeit schaffen, dass nur aus den gelikten Spielen (s.u.) Ergebnisse gezogen werden? Dann sag ihm das doch bitte :-)'''),
          title: Text('Suche'),
          backgroundColor: Theme.of(context).brightness == Brightness.dark ? Colors.indigo[900] : Colors.blue[700],
          actions: <Widget>[
            IconButton(
              tooltip: 'Suchen',
              icon: Icon(Icons.search),
              onPressed: () {
                try{
                  Navigator.push<Widget>(
                      context,
                      MaterialPageRoute<Widget>(
                          builder: (BuildContext context) =>
                              FoundItem(
                                  widget.database,
                                  namen.getOutput(),
                                  inhalt.getOutput(),
                                  gruppenphase.getOutput(),
                                  spielkategorie.getOutput(),
                                  gruppengroesse.getOutput(),
                                  alter.getOutput(),
                                  dauer.getOutput(),
                                  materialien.getOutput(),
                                  /*religioes.getOutput()*/
                                  titel: 'Gefundene Spiele')));
                }catch(err){widget.database.sendError(err.toString()+'\n in search > Search > Scaffold > appBar > IconButton()');}
              },
            ),
          ],
          bottom: PreferredSize(preferredSize: Size.fromHeight(30),child: Row(
              children: [TextButton(child: Text('Startseite -> ',style: TextStyle(color: Colors.white)), onPressed: widget.wipeRight,)],
              mainAxisSize: MainAxisSize.max,mainAxisAlignment: MainAxisAlignment.end)),
        ),
        body: FutureBuilder(
          future: initData(),
          builder: (BuildContext context, AsyncSnapshot snapshot) {
            try{
              if(snapshot.connectionState == ConnectionState.waiting)
                return LinearProgressIndicator();
              final Widget content = Scrollbar(
                thickness: 2,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  child: Container(
                    decoration: Theme.of(context).brightness == Brightness.dark
                        ? BoxDecoration(
                        image: DecorationImage(image: AssetImage('assets/Kirchturm.jpg'),fit: BoxFit.fitWidth,repeat: ImageRepeat.repeat),
                        border: Border.all(color: Colors.black,width: 1)
                    )
                        : BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.black,width: 1)
                    ),
                    //decoration: BoxDecoration(borderRadius: BorderRadius.circular(12),color: Theme.of(context).cardColor),
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      children: <Widget>[
                        namen,
                        inhalt,
                        gruppenphase,
                        spielkategorie,
                        gruppengroesse,
                        alter,
                        dauer,
                        materialien,
                        //religioes,
                        IconButton(
                          tooltip: 'Suchen',
                          iconSize: 60,
                          icon: Icon(Icons.search,color: Theme.of(context).textTheme.bodyText2.color,),
                          onPressed: () {
                            FocusScope.of(context).unfocus();
                            Navigator.push<Widget>(
                                context,
                                MaterialPageRoute<Widget>(
                                    builder: (BuildContext context) =>
                                        FoundItem(
                                            widget.database,
                                            namen.getOutput(),
                                            inhalt.getOutput(),
                                            gruppenphase.getOutput(),
                                            spielkategorie.getOutput(),
                                            gruppengroesse.getOutput(),
                                            alter.getOutput(),
                                            dauer.getOutput(),
                                            materialien.getOutput(),
                                            titel: 'Gefundene Spiele')));
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
              return LayoutBuilder(
                builder: (BuildContext context, BoxConstraints boxConstraints) =>
                  // The equivalent of the "smallestWidth" qualifier on Android.
                  isHandy() //Handyformat
                    ? content
                    : SwipeButton(
                        child: content,
                        buttonRight: TextButton(child: Text('->\n\nS\nt\na\nr\nt\ns\ne\ni\nt\ne\n\n->',style: TextStyle(color: Colors.white)), onPressed: widget.wipeRight,),
                        maxHeight: boxConstraints.maxHeight,
                        maxWidth: boxConstraints.maxWidth,
                        database: widget.database,
                  ),
              );
            }catch(err){
              widget.database.sendError(err.toString()+'\n in search > Search > Scaffold > body > FutureBuilder');
              return Container();
            }
          },
        ),
      );
    }catch(err){
      widget.database.sendError(err.toString()+'\n in search > Search > build()');
      return Container();
    }
  }
}

class FoundItem extends StatefulWidget {
  final DatabaseSpiele database;
  final String namen;
  final bool inhalt;
  final String gruppenphase;
  final String spielkategorie;
  final int gruppengroesse;
  final int alter;
  final int dauer;
  final bool materialien;
  final String titel;
  FoundItem(this.database,this.namen,this.inhalt,this.gruppenphase,this.spielkategorie,this.gruppengroesse,this.alter,this.dauer,this.materialien,{@required this.titel});
  @override
  _FoundItemState createState() => _FoundItemState();
}

class _FoundItemState extends State<FoundItem> {
  List<String> foundSpiele = [];
  int _anzSpiele = -1;

  Future<void> findeSpiele() async {
    try {
      if( ! await widget.database.isOnline()) //falls offline
        return;

      if (_anzSpiele == -1) {
        foundSpiele = await widget.database.getAlleNamen() ?? [];
        //Am Ende ausgegebene Liste ist erst vollständig und es werden im Folgenden Elemente daraus gelöscht

        List<Future<dynamic>> tasks = []; // multithreading => wir warten am Ende auf alle Tasks

        if (widget.gruppenphase != '<keine Auswahl>') {
          for (String key in List<String>.from(foundSpiele)) {
            tasks.add(
                widget.database.gruppenphase(key).then((value) => {
                  if (!List<String>.from(value).contains(widget.gruppenphase)) //Beachte Negierung
                    foundSpiele.remove(key)
                })
            );
          }
          await Future.wait(tasks); //multithreading ~> wartet auf alle Threads, damit foundSpiele verkleinert wird
          tasks.clear();
        }
        if (widget.spielkategorie != '<keine Auswahl>') {
          for (String key in List<String>.from(foundSpiele)) {
            tasks.add(
                widget.database.spielkategorie(key).then((value) => {
                  if (!List<String>.from(value).contains(widget.spielkategorie)) //Beachte Negierung
                    foundSpiele.remove(key)
                })
            );
          }
          await Future.wait(tasks);
          tasks.clear();
        }
        if (widget.gruppengroesse != null && widget.gruppengroesse != 0) {
          for (String key in List<String>.from(foundSpiele)) {
            tasks.add(
                widget.database.gruppengroesseMinMax(key).then((minmax) => {
                  if (widget.gruppengroesse < minmax[0]
                      || widget.gruppengroesse > minmax[1]) //Beachte Negierung
                    foundSpiele.remove(key)
                })
            );
          }
          await Future.wait(tasks);
          tasks.clear();
        }
        if (widget.alter != null && widget.alter != 0) {
          for (String key in List<String>.from(foundSpiele)) {
            tasks.add(
                widget.database.alterMinMax(key).then((minmax) => {
                  if (widget.alter < minmax[0]
                      || widget.alter > minmax[1]) //Beachte Negierung
                    foundSpiele.remove(key)
                })
            );
          }
          await Future.wait(tasks);
          tasks.clear();
        }
        if (widget.dauer != null && widget.dauer != 0) {
          for (String key in List<String>.from(foundSpiele)) {
            tasks.add(
                widget.database.dauerMinMax(key).then((minmax) => {
                  if (widget.dauer < minmax[0]
                      || widget.dauer > minmax[1]) //Beachte Negierung
                    foundSpiele.remove(key)
                })
            );
          }
          await Future.wait(tasks);
          tasks.clear();
        }
        if (widget.materialien != null) {
          if (widget.materialien == false) //wenn Materialien nicht gewollt sind
            for (String key in List<String>.from(foundSpiele)) {
              tasks.add(
                  widget.database.materialien(key).then((value) => {
                    if (value != '') //Beachte Negierung
                      foundSpiele.remove(key)
                  })
              );
            }
          else //wenn Materialien gewollt sind
            for (String key in List<String>.from(foundSpiele)) {
              tasks.add(
                  widget.database.materialien(key).then((value) => {
                    if (value == '') //Beachte Fehlen der Negierung
                      foundSpiele.remove(key)
                  })
              );
            }
          await Future.wait(tasks);
          tasks.clear();
        }
        if (widget.namen != null && widget.namen != '') {
          String namen = widget.namen.toUpperCase().trim();
          if (!widget.inhalt) {
            // der Inhalt soll nicht durchsucht werden, sondern nur die Titel der Spiele
            for (String key in List<String>.from(foundSpiele)) {
              if (!key.toUpperCase().contains(namen)) { //Beachte Negierung
                foundSpiele.remove(key);
              }
            }
          } else {
            // der Inhalt soll durchsucht werden
            for (String key in List<String>.from(foundSpiele)) {
              tasks.add(
                  widget.database.contains(key,namen).then(
                          (yes) => !yes ? foundSpiele.remove(key) : {}
                  )
              );
            }
          }
          await Future.wait(tasks);
        }
        /*if (widget.religioes != null) {
          for (String key in List<String>.from(foundSpiele)) {
            if (widget.religioes !=
                await widget.database.religioes(key)) { //Beachte Negierung
              foundSpiele.remove(key);
            }
          }
        }*/

        //sortiert Favoriten nach vorne
        Map<String,bool> geliked = {};
        for(String key in foundSpiele)
            geliked.addAll({key: await widget.database.isPinned(key)});
        foundSpiele.sort((a, b) {
          if (geliked[a] && !geliked[b])
            return -1;
          if (!geliked[a] && geliked[b])
            return 1;
          return a.toUpperCase().compareTo(b.toUpperCase());
        });
        setState(() {
          _anzSpiele = foundSpiele.length;
        });
      }
    } catch (err) {
      widget.database.sendError(
          err.toString() + '\n in search > FoundItem > findeSpiele()');
    }
  }

  @override
  Widget build(BuildContext context) {
    try {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? const Color.fromRGBO(150, 60, 20, 1)
              : Colors.lightGreen,
          title: widget.titel != 'Gefundene Spiele'
              ? Text(widget.titel,
                  style: TextStyle(fontSize: 19))
              : Text('${_anzSpiele != -1 ? _anzSpiele.toString() : ''} Treffer',
                  style: TextStyle(fontSize: 19)),
        ),
        body: FutureBuilder(
          future: findeSpiele(),
          builder: (BuildContext context, AsyncSnapshot snapshot) {
            try {
              if (snapshot.connectionState == ConnectionState.waiting)
                return HerbertLinearProgressIndicator();
              else
                return Scrollbar(
                    child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        children: [
                          for(String key in foundSpiele)
                            SpielItem(widget.database, key, false),
                          Text(foundSpiele.length == 0
                              ? '\n  Leider keine Spiele gefunden  :-('
                              : '', style: TextStyle(fontSize: 20),),
                        ]));
            } catch (err) {
              widget.database.sendError(err.toString() +
                  '\n in search > FoundItem > Scaffold > FutureBuilder(initFoundSpiele) > FutureBuilder(findeSpiele)');
              return Container();
            }
          },
        ),
      );
    } catch (err) {
      widget.database.sendError(
          err.toString() + '\n in search > FoundItem > build()');
      return Container();
    }
  }
}