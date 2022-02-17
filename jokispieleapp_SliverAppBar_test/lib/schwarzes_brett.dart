import 'package:flutter/material.dart';
import 'database.dart';
import 'herbert_progress_indicator.dart';
import 'note_item.dart';
import 'add_note.dart';

///quasi Suche nach den Favoriten
class SchwarzesBrett extends StatefulWidget {
  final DatabaseSpiele database;
  _SchwarzesBrettState schwarzesBrettStateItem;
  SchwarzesBrett(this.database);

  Widget appBarTitle(BuildContext context){
    return TextButton(
      child: Text('Schwarzes Brett', style: AppBarTheme.of(context).textTheme.headline6),
      onPressed: () => schwarzesBrettStateItem.refresh(),
    );
  }

  List<Widget> appBarActions(BuildContext context){
    return [IconButton(
        icon: Icon(Icons.add_comment),//Icons.add_circle_outline_rounded),
        onPressed: () => addNote(context),
    )];
  }

  void addNote(BuildContext context) {
    try{
      FocusScope.of(context).unfocus();
      Navigator.push<Widget>(//öffnet Fenster mit Eingabeflächen für eine neue Notiz
          context,
          MaterialPageRoute<Widget>(
              builder: (BuildContext context) =>
                  AddNote(database)));
    }catch(err){database.sendError(err.toString()+'\n in schwarzes_brett > addNote()');}
  }

  Future<void> refresh() => schwarzesBrettStateItem.refresh();

  @override
  _SchwarzesBrettState createState() {
    return schwarzesBrettStateItem = _SchwarzesBrettState();
  }
}

class _SchwarzesBrettState extends State<SchwarzesBrett> {
  Map<String,String> notes = {}, dates = {}; //Die Daten, die die Notizen beinhalten

  Future<void> updateNotes() async{
    try{
      if(await widget.database.isEditingAllowed()) {
        notes = await widget.database.getNotes() ?? {}; //holt die Daten aus der Cloud
        dates = await widget.database.getDatesOfNotes() ?? {};
      }else{
        await showDialog(context: context, builder: (BuildContext context) =>
            AlertDialog(title: const Text('Beschränkter Zugriff'), content: Text('Bitte aktiviere den Bearbeitungsmodus in den Einstellungen, um das Schwarze Brett zu besuchen.')));
      }
    }catch(err){widget.database.sendError(err.toString()+'\n in favorites > updateNotes()');}
  }

  Future<void> refresh() async {
    setState(() {
      updateNotes();
    });
    return; //k.A., wieso das da steht. Der Compiler hatte mal rumgemeckert...
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: refresh,
      child: FutureBuilder(
        future: updateNotes(), //holt sich die Notizen aus der Cloud
        builder: (context, snapshot) {
          try{
            if(snapshot.connectionState == ConnectionState.waiting){
              return Container(alignment: Alignment.center,child: HerbertCircularProgressIndicator(),color: Theme.of(context).scaffoldBackgroundColor,);
            }else{
              List<String> keys = notes.keys.toList();
              keys.sort();
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  children: [
                    for(String key in keys)
                      NoteItem(widget.database,() => setState(() {updateNotes();}),key, notes[key] ?? '', dates[key] ?? ''),
                    if (notes.keys.length == 0)
                      Text('\n  Es hängen keine Notizen am schwarzen Brett.', style: TextStyle(fontSize: 20),textAlign: TextAlign.center),
                  ],
                ),
              );
            }
          }catch(err){
          widget.database.sendError(err.toString()+'\n in schwarzes_brett > build() > FutureBuilder');
          return Container();
          }
        }
      ),
    );
  }
}

