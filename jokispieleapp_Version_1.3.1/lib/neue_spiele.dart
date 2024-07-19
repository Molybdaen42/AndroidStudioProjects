import 'package:flutter/material.dart';
import 'spiel_item.dart';
import 'database.dart';
import 'herbert_progress_indicator.dart';

class NeueSpiele extends StatelessWidget {
  final DatabaseSpiele database;
  late List<Widget> neueSpiele;
  NeueSpiele(this.database);

  Future<void> ladeNeueSpiele() async {
    neueSpiele = [SpielItem(database, "Baum", true)];
    try{
      neueSpiele = [];
      List<String> spieleliste = database.getNeueNamen();
      for (String key in spieleliste) {
        neueSpiele.add(SpielItem(database, key, true));
      }
    }catch(err){database.sendError(err.toString()+'\n in neue_spiele > ladeNeueSpiele()');}
    return;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FutureBuilder(
          future: ladeNeueSpiele(),
          builder: (BuildContext context, AsyncSnapshot snapshot){
            if(snapshot.connectionState == ConnectionState.waiting)
              return Center(child: HerbertCircularProgressIndicator());
            else {
              try{
                if(neueSpiele.length != 0)
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(children: <Widget>[SelectableText('Es gibt neu hinzugefügte Spiele!')]+neueSpiele+<Widget>[SelectableText('Und hier sind die anderen Spiele:')]),
                  );
                else
                  return Container();
              }catch(err){
                database.sendError(err.toString()+'\n in neue_spiele > build()');
                return Text('ERROR: '+err.toString());
              }
            }
          },
        ),
      ],
    );
  }
}
