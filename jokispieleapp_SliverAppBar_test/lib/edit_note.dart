import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'herbert_progress_indicator.dart';
import 'database.dart';
import 'add_items.dart';
import 'infotext.dart';

class EditNote extends StatefulWidget {
  final DatabaseSpiele database;
  final reloadDetails;
  final String titleAlt;
  EditNote(this.database,this.reloadDetails,this.titleAlt);

  @override
  _EditNoteState createState() => _EditNoteState();
}

class _EditNoteState extends State<EditNote> {
  OpenStringItem title, content, date;

  // namenAlt ist widget.namenAlt
  String contentAlt, dateAlt;

  Future<void> initData() async {
    try{
      contentAlt = await widget.database.getNotes().then((value) => value[widget.titleAlt]);
      dateAlt = await widget.database.getDatesOfNotes().then((value) => value[widget.titleAlt]);

      title = OpenStringItem(widget.database,'Titel',hintText: 'nicht freilassen!',initialValue: widget.titleAlt);
      content = OpenStringItem(widget.database,'Inhalt',hintText: 'nicht freilassen!',initialValue: contentAlt);
      date = OpenStringItem(widget.database,'Datum',initialValue: dateAlt);
    }catch(err){widget.database.sendError(err.toString()+'\n in edit_note > initData()');}
  }

  Future<void> speichern() async {
    try{
      if(title.getOutput() == '')//wenn das Namensfeld leer ist
        showDialog(context: context, builder: (BuildContext context) => AlertDialog(title: Text('Warnung:'),
            content: Text('Die Notiz ist traurig, wenn sie keinen Namen hat :('),
            actions: [TextButton(child: Text('OK'), onPressed: () => Navigator.pop(context))]));
      else if(title.getOutput().contains('.'))//keine Punkte erlaubt, weil Firebase das sonst als Map oder so erkennt und rummeckert
        showDialog(context: context, builder: (BuildContext context) => AlertDialog(title: Text('Warnung:'),
            content: Text('Die Notiz darf keinen Punkt im Titel haben. Sorry :('),
            actions: [TextButton(child: Text('OK'), onPressed: () => Navigator.pop(context))]));
      else if(title.getOutput() != widget.titleAlt && (await widget.database.getAlleNamen() ?? []).contains(title.getOutput()))//wenn der neue Namen schon existiert
        showDialog(context: context, builder: (BuildContext context) => AlertDialog(title: Text('Warnung:'),
            content: Text('Der neue Titel existiert schon. Jene andere Notiz würde überschrieben werden. Wenn Du sie wirklich ändern willst, kannst Du es über die Bearbeitungsfunktion von jener tun.'),
            actions: [TextButton(child: Text('OK'), onPressed: () => Navigator.pop(context))]));
      else if(content.getOutput()=='')//falls der Inhalt leer sind
        showDialog(context: context, builder: (BuildContext context) => AlertDialog(title: Text('Warnung:'),
            content: Text('Bitte gebe der Notiz einen Inhalt. Sonst hat sie Depressionen.'),
            actions: [TextButton(child: Text('OK'), onPressed: () => Navigator.pop(context))]));
      else{
        if (title.getOutput() !=
            widget.titleAlt) { //wenn der Name verändert wurde
          widget.database.deleteNote(widget.titleAlt);
        }
        widget.database.addOrEditNote(
          title.getOutput(),
          content.getOutput(),
          date.getOutput());
        widget.reloadDetails(title.getOutput(),content.getOutput(),date.getOutput());
        FocusScope.of(context).unfocus();
        Navigator.pop(context);
      }
    }catch(err){widget.database.sendError(err.toString()+'\n in edit_note > speichern()');}
  }

  Future<bool> _requestPop() async {
    try{
      if(title.getOutput() != widget.titleAlt
          || content.getOutput() != await widget.database.getNotes().then((value) => value[widget.titleAlt])
          || date.getOutput() != await widget.database.getDatesOfNotes().then((value) => value[widget.titleAlt])) {
        bool _leavePage;
        await showDialog<void>(
            context: context,
            builder: (BuildContext context) =>
                AlertDialog(
                  title: Text('Willst du dieses Seite wirklich verlassen?'),
                  content: SingleChildScrollView(
                    child: Text(
                        'Das bereits Eingegebene wird nicht gespeichert!'),
                  ),
                  actions: <Widget>[
                    TextButton(
                      child: Text(
                          'Abbrechen', style: TextStyle(color: Colors.green)),
                      onPressed: () {
                        _leavePage = false;
                        Navigator.pop(context);
                      },
                    ),
                    TextButton(
                      child: Text('Ja, Seite verlassen',
                          style: TextStyle(color: Colors.green)),
                      onPressed: () {
                        _leavePage = true;
                        Navigator.pop(context);
                      },
                    ),
                  ],
                )
        );
        return _leavePage ?? false;
      }else //wenn noch keine Eingaben gemacht worden sind
        return true;
    }catch(err){
      widget.database.sendError(err.toString()+'\n in edit_note > _requestPop()');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    try{
      return WillPopScope(
        onWillPop: _requestPop,// wenn die Seite verlassen wird
        child: Scaffold(
          appBar: AppBar(
            leading: TextButton(child: Text('Abbrechen',style: TextStyle(color: Theme.of(context).textTheme.bodyText2.color),),
              onPressed: () async {
                if(await _requestPop())
                  Navigator.pop(context);
              },),
            title: Text('Bearbeitungsmodus'),
            backgroundColor: Theme.of(context).brightness == Brightness.dark ? Colors.pink[900].withOpacity(0.7) : Colors.pink[700],
            actions: <Widget>[
              IconButton(
                icon: Icon(Icons.done),
                onPressed: speichern,
              ),
            ],
          ),
          body: FutureBuilder(
              future: initData(),
              builder: (BuildContext context, AsyncSnapshot snapshot){
                try{
                  if(snapshot.connectionState == ConnectionState.waiting)
                    return Center(child: HerbertCircularProgressIndicator());
                  else
                    return Scrollbar(
                      thickness: 1,
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Column(
                            children: [
                              Container(//grüne Linie am oberen Rand
                                padding: const EdgeInsets.only(top: 10),
                                color: Theme.of(context).scaffoldBackgroundColor,
                              ),
                              Container(
                                decoration: Theme.of(context).brightness == Brightness.dark
                                    ? BoxDecoration(
                                    image: DecorationImage(image: AssetImage('assets/Kirchturm.jpg'),fit: BoxFit.fitWidth,repeat: ImageRepeat.repeat),
                                    border: Border.all(color: Colors.black,width: 1)
                                )
                                    : BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(color: Colors.black,width: 1)
                                ),
                                //color: Theme.of(context).cardColor,
                                padding: const EdgeInsets.symmetric(horizontal: 10,vertical: 10),
                                child: Column(
                                  children: [
                                    Row(mainAxisAlignment: MainAxisAlignment.center,children:[const Text('Titel'), InfotextButton('Titel',
                                        'Ist irgendwie selbsterklärend, oder?\nBis auf einen Punkt: Bitte keine Punkte im Namen verwenden!'),],),
                                    title ?? Container(),
                                    Row(mainAxisAlignment: MainAxisAlignment.center,children:[const Text('Inhalt'), InfotextButton('Inhalt',
                                        'Die Notiz wird für alle Teamer sichtbar sein!'),],),
                                    content ?? Container(),
                                    Row(mainAxisAlignment: MainAxisAlignment.center,children:[const Text('Datum'), InfotextButton('Datum',
                                        'Das Datum und/oder die Uhrzeit, (bis) wann die beschriebene Aktion stattfindet.\nWenn du kein Datum festlegen möchtest, dann lasse das Feld leer.'),],),
                                    date ?? Container(),
                                    IconButton(
                                      iconSize: 60,
                                      onPressed: speichern,
                                      icon: Icon(Icons.done, color: Theme.of(context).textTheme.bodyText2.color),
                                    ),
                                  ],
                                ),
                              ),
                              Container(//grüne Linie am unteren Rand
                                padding: const EdgeInsets.only(bottom: 10),
                                color: Theme.of(context).scaffoldBackgroundColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                }catch(err){
                  widget.database.sendError(err.toString()+'\n in edit > build() > body');
                  return Container();
                }
              }
          ),
        ),
      );
    }catch(err){
      widget.database.sendError(err.toString()+'\n in edit > build()');
      return Container();
    }
  }
}
