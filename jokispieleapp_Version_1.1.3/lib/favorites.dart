import 'package:flutter/material.dart';
import 'database.dart';
import 'herbert_progress_indicator.dart';
import 'spiel_item.dart';

///quasi Suche nach den Favoriten
class Favorites extends StatefulWidget {
  final DatabaseSpiele database = DatabaseSpiele();
  @override
  _FavoritesState createState() => _FavoritesState();
}

class _FavoritesState extends State<Favorites> {
  List<String> foundSpiele = [];
  @override
  Widget build(BuildContext context) {

    Future<void> updateFoundSpiele() async{
      try{
        foundSpiele.clear();
        for(String key in await widget.database.getAlleNamen() ?? []){
          if (await widget.database.geliked(key)) { //Beachte Negierung
            foundSpiele.add(key);
          }
        }
      }catch(err){widget.database.sendError(err.toString()+'\n in favorites > initFoundSpiele()');}
    }

    return FutureBuilder(
      future: updateFoundSpiele(),
      builder: (BuildContext context, AsyncSnapshot snapshot){
        try{
          if(snapshot.connectionState == ConnectionState.waiting){
            return Container(alignment: Alignment.center,child: HerbertCircularProgressIndicator(),color: Theme.of(context).scaffoldBackgroundColor,);
          }else{
            return Scaffold(
              appBar: AppBar(
                backgroundColor: (foundSpiele.length != null && foundSpiele.length != 0)
                    ? Theme.of(context).brightness == Brightness.dark ? Colors.teal[900] : Colors.lightGreen
                    : Theme.of(context).brightness == Brightness.dark ? Colors.red[900] : Colors.redAccent,
                title: Text('Favoriten',
                  style: TextStyle(
                    fontSize: 19,
                  ),
                ),
                bottom: PreferredSize(preferredSize: Size.fromHeight(10),child: Row(children:
                  [Text(' <- Startseite',style: TextStyle(color: Colors.white)),Text('Schwarzes Brett -> ',style: TextStyle(color: Colors.white))],
                  mainAxisSize: MainAxisSize.max,mainAxisAlignment: MainAxisAlignment.spaceBetween)),
              ),
              body: RefreshIndicator(
                onRefresh: () async {
                  await updateFoundSpiele();
                  setState(() {
                    foundSpiele = foundSpiele;
                  });
                },
                child: Scrollbar(
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    children: [
                      for(String key in foundSpiele)
                        SpielItem(widget.database, key, false),
                      Text(foundSpiele.length == 0
                          ? '\n  Du hast noch keine Spiele geliked.'
                          : '', style: TextStyle(fontSize: 20),),
                    ]),
                ),
              ),
            );
          }
        }catch(err){
          widget.database.sendError(err.toString()+'\n in favorites > initFoundSpiele()');
          return Container();
        }
      },
    );
  }
}