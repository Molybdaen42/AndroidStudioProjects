import 'package:flutter/material.dart';
import 'search.dart';
import 'database.dart';
import 'spiel_item.dart';

class KategorieItem extends StatelessWidget {
  final DatabaseSpiele database;
  final String kategorie;
  List<String> foundSpiele;
  bool loaded = false;

  KategorieItem(this.database,this.kategorie) {
    loadData();
  }

  Future<void> loadData() async {
    try {
      foundSpiele = [];
      if (kategorie != null && kategorie != '' && kategorie != '<keine Auswahl>')
        for (String key in await database.getAlleNamen() ?? [])
          if (List<String>.from(await database.spielkategorie(key)).contains(kategorie))
            foundSpiele.add(key);
      loaded = true;
    } catch (err) {
      database.sendError(err.toString() + '\n in kategorie_item > loadData()');
    }
  }

  @override
  Widget build(BuildContext context) {
    try {
      return TextButton(
          child: Text(kategorie, style: TextStyle(fontSize: 10, color: Theme.of(context).textTheme.bodyText2.color),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center),
          onPressed: () {
            Navigator.push<Widget>(
                context,
                MaterialPageRoute<Widget>(
                    builder: (BuildContext context) =>
                    loaded
                        ? loadedDataItem(context)
                        : FoundItem(DatabaseSpiele(),'',
                            false,
                            '<keine Auswahl>',
                            //Gruppenphase
                            kategorie,
                            //Spielkategorie
                            0,0,0,null, titel: kategorie,)));
          });
    }catch(err){
      database.sendError(err.toString() + '\n in kategorie_item > build()');
      return Container();
    }
  }

  Widget loadedDataItem(BuildContext context){
    try {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Theme
              .of(context)
              .brightness == Brightness.dark
              ? const Color.fromRGBO(150, 60, 20, 1)
              : Colors.lightGreen,
          title: Text(kategorie,
            style: TextStyle(
              fontSize: 19,
            ),
          ),
          actions: [
            Text('#${foundSpiele.length != -1
                ? foundSpiele.length.toString()
                : ''}',
              style: TextStyle(fontSize: 20),)
          ],
        ),
        body: Scrollbar(
            child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 10),
                children: [
                  for(String key in foundSpiele)
                    SpielItem(database, key, false),
                  Text(foundSpiele.length == 0
                      ? '\n  Leider keine Spiele gefunden  :-('
                      : '', style: TextStyle(fontSize: 20),),
                ])),
      );
    }catch(err) {
      database.sendError(err.toString() + '\n in kategorie_item > LoadedDataItem()');
      return Scaffold(body: Text('ERROR:\n\n'+err.toString()),);
    }
  }
}
