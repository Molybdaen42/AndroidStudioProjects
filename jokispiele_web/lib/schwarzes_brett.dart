import 'dart:io';

import 'package:flutter/material.dart';
import 'package:jokispieleapp/querkant_swipebuttons.dart';
import 'database.dart';
import 'herbert_progress_indicator.dart';
import 'note_item.dart';
import 'add_note.dart';
import 'settings_item.dart';
import 'zeug.dart';

///quasi Suche nach den Favoriten
class SchwarzesBrett extends StatefulWidget {
  final DatabaseSpiele database;
  final pop, wipeLeft, toggleDarkMode;
  SchwarzesBrett(this.database,this.pop,this.wipeLeft,this.toggleDarkMode);
  @override
  _SchwarzesBrettState createState() => _SchwarzesBrettState();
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
            AlertDialog(
              title: const Text('Beschränkter Zugriff'),
              content: Text('Bitte aktiviere den Bearbeitungsmodus in den Einstellungen, um das Schwarze Brett zu besuchen.'),
              actionsAlignment: MainAxisAlignment.spaceEvenly,
              actions: [
                TextButton(child: const Text('Zurück'),onPressed: () => Navigator.pop(context)),
                TextButton(child: const Text('Zu den Einstellungen'),onPressed: () {
                  Navigator.pop(context);
                  Navigator.push<Widget>(
                      context,
                      MaterialPageRoute<Widget>(
                          builder: (BuildContext context) =>
                              SettingsItem(widget.database,widget.toggleDarkMode,)));
                }),
              ],
            ));
        widget.pop();
      }
    }catch(err){widget.database.sendError(err.toString()+'\n in favorites > updateNotes()');}
  }

  void addNote() {
    try{
      FocusScope.of(context).unfocus();
      Navigator.push<Widget>(//öffnet Fenster mit Eingabeflächen für eine neue Notiz
          context,
          MaterialPageRoute<Widget>(
              builder: (BuildContext context) =>
                  AddNote(widget.database,() => setState(() {updateNotes();}))));
    }catch(err){widget.database.sendError(err.toString()+'\n in schwarzes_brett > addNote()');}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black38, //bewusst kein Unterschied zwischen Light- und Darkmode
        title: TextButton(
            child: Text(
                'Schwarzes Brett',
                style: AppBarTheme.of(context).textTheme.headline6),
            onPressed: () async {
              setState(() {
                updateNotes();//refresh bei Druck auf 'Schwarzes Brett'
              });
              return;
            }
        ),
        bottom: PreferredSize(preferredSize: Size.fromHeight(30),child: Row(
            children: [TextButton(child: Text(' <- Startseite',style: TextStyle(color: Colors.white)), onPressed: widget.wipeLeft,)],
            mainAxisSize: MainAxisSize.max,mainAxisAlignment: MainAxisAlignment.start)),
      ),
      floatingActionButton: IconButton(tooltip: 'Neue Notiz anheften',icon: Icon(Icons.add_circle_outline_rounded), iconSize: 50,
          color: Theme.of(context).brightness == Brightness.dark ? Colors.white70 : Colors.deepOrangeAccent,
          onPressed: addNote), //FloatingActionButtons sind weird, daher IconButton zum Hinzufügen einer neuen Notiz
      body: RefreshIndicator(
        onRefresh: () async { //herunterziehen, um zu refreshen
          setState(() {
            updateNotes();
          });
          return; //k.A., wieso das da steht. Der Compiler hatte mal rumgemeckert...
        },
        child: FutureBuilder(
          future: updateNotes(), //holt sich die Notizen aus der Cloud
          builder: (context, snapshot) {
            try{
              if(snapshot.connectionState == ConnectionState.waiting){
                return Container(alignment: Alignment.center,child: HerbertCircularProgressIndicator(),color: Theme.of(context).scaffoldBackgroundColor,);
              }else{
                List<String> keys = notes.keys.toList();
                keys.sort();
                final Widget content = Scrollbar(
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    children: [
                      for(String key in keys)
                        NoteItem(widget.database,() => setState(() {updateNotes();}),key, notes[key] ?? '', dates[key] ?? ''),
                      if (notes.keys.length == 0)
                        Text('\n  Es hängen keine Notizen am schwarzen Brett.', style: TextStyle(fontSize: 20),textAlign: TextAlign.center),
                    ],
                  ),
                );
                return LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints boxConstraints) =>
                  isHandy() //Handyformat
                    ? content
                    : SwipeButton(
                        child: content,
                        buttonLeft: TextButton(child: Text('<-\n\nS\nt\na\nr\nt\ns\ne\ni\nt\ne\n\n<-',style: TextStyle(color: Colors.white)), onPressed: widget.wipeLeft,),
                        maxHeight: boxConstraints.maxHeight,
                        maxWidth: boxConstraints.maxWidth,
                        database: widget.database,
                    ),
                );
              }
            }catch(err){
            widget.database.sendError(err.toString()+'\n in schwarzes_brett > build() > FutureBuilder');
            return Container();
            }
          }
        ),
      )
    );
  }
}

