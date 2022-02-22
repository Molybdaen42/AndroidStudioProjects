import 'dart:math';
import 'package:flutter/material.dart';
import 'package:jokispieleapp/link.dart';
import 'herbert_progress_indicator.dart';
import 'database.dart';
import 'edit_note.dart';
import 'delete_dialog.dart';

class NoteItem extends StatefulWidget {
  final DatabaseSpiele database;
  final reloadNotes; //Funktion, die das Schwarze Brett refresht
  final String title, content, date;
  NoteItem(this.database,this.reloadNotes,this.title,this.content,this.date);
  @override
  _NoteItemState createState() => _NoteItemState();
}

class _NoteItemState extends State<NoteItem> {
  @override
  Widget build(BuildContext context) {
    try{
      return Container(
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).scaffoldBackgroundColor,width: 2),
        ),
        child: ListTile(
          tileColor: Theme.of(context).brightness == Brightness.dark
              ? Color.alphaBlend(
                  Random().nextBool() ? Colors.green[900].withOpacity(0.4) : Colors.brown.withOpacity(0.4),
                  Color.fromRGBO(Random().nextInt(56)+10, Random().nextInt(56)+10, Random().nextInt(56)+10, 1)) //random Farbgebung mit vorgeschriebenen Wahrscheinlichkeiten
              : Colors.white, //Theme.of(context).cardColor,
          title: Text(widget.title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).brightness == Brightness.dark ? Colors.white70 : Colors.black,
            ),
          ),
          subtitle: Text(widget.content.replaceAll('\n', ' '), //keine Zeilenumbrüche mehr
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).brightness == Brightness.dark ? Colors.white70 : Colors.black,
            ),
          ),
          trailing: Text(widget.date.length < 22 ? widget.date : widget.date.substring(0,18) + '...', //kürzt String, wenn er zu lang ist. Sonst verdeckt er den meisten Platz.
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).brightness == Brightness.dark ? Colors.white70 : Colors.black,
            ),
          ),
          onTap: () {
            try{
              FocusScope.of(context).unfocus();
              Navigator.push<Widget>(
                  context,
                  MaterialPageRoute<Widget>(
                      builder: (BuildContext context) =>
                          Details(widget.database,widget.reloadNotes,context,widget.title,widget.content,widget.date)));
            }catch(err){widget.database.sendError(err.toString()+'\n in note_item > NoteItem > ListTile > onTap');}
          },
        ),
      );
    }catch(err){
      widget.database.sendError(err.toString()+'\n in note_item > build()');
      return Container();
    }
  }
}


class Details extends StatefulWidget {
  String title, content, date;
  final DatabaseSpiele database;
  final reloadBrett;
  BuildContext context;
  Details(this.database,this.reloadBrett,this.context,this.title,this.content,this.date);
  @override
  _DetailsState createState() => _DetailsState();
}

class _DetailsState extends State<Details> {
  void editNote() {
    try{
      Navigator.push<Widget>(
          context,
          MaterialPageRoute<Widget>(
              builder: (BuildContext context) =>
                  EditNote(widget.database,reload,widget.title)));
    }catch(err){widget.database.sendError(err.toString()+'\n in note_item > Details > editNote()');}
  }

  void deleteNote() async {
    try{
      if(await DeleteDialog().deleteDialog(widget.database,widget.title,context)){
        widget.database.deleteNote(widget.title);
        widget.reloadBrett(); //refresht die Startseite vom Schwarzen Brett
        Navigator.pop(context);
      }
    }catch(err){widget.database.sendError(err.toString()+'\n in note_item > Details > deleteNote()');}
  }

  void reload(String newtitle, String newcontent, String newdate) async {
    try{
      setState(() {
        widget.title = newtitle;
        widget.content = newcontent;
        widget.date = newdate;
      });
      widget.reloadBrett();
    }catch(err){widget.database.sendError(err.toString()+'\n in note_item > Details > reload()');}
  }

  @override
  Widget build(BuildContext context) {
    double schriftgroesse = 17;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black38,
        title: Text('Schwarzes Brett'),
        actions: [
          IconButton(tooltip: 'Bearbeiten',icon: Icon(Icons.edit), color: Colors.grey, onPressed: editNote),
          IconButton(tooltip: 'Löschen',icon: Icon(Icons.delete_forever), color: Colors.grey, onPressed: deleteNote),
        ],
      ),
      body: Scrollbar(
        thickness: 1,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              children: [
                Container(//grüne Linie am oberen Rand
                  padding: const EdgeInsets.only(top: 10),
                  color: Colors.transparent,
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
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  //color: Theme.of(context).cardColor,
                  child: LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints boxConstraints) => SizedBox(
                      width: boxConstraints.maxWidth,
                      child: Column(
                        children: [
                          Container(height: 20),
                          SelectableText(widget.title, textAlign: TextAlign.center, style: TextStyle(fontSize: 25,fontWeight: FontWeight.bold),),
                          SelectableText(widget.date + '\n', textAlign: TextAlign.center,),
                          FutureBuilder(
                            future: widget.database.getSchriftgroesse().then((value) => schriftgroesse = value ?? 17),
                            builder: (context, snapshot) {
                              if(snapshot.connectionState == ConnectionState.waiting)
                                return HerbertCircularProgressIndicator();
                              else
                                return SelectableTextWithLink(widget.content, textAlign: TextAlign.start, style: TextStyle(fontSize: schriftgroesse),database: widget.database, context: context);
                            }
                          ),
                          Container(height: 30),
                        ],
                      ),
                    ),
                  ),
                ),
                Container(//grüne Linie am unteren Rand
                  padding: const EdgeInsets.only(bottom: 10),
                  color: Colors.transparent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
