import 'dart:math';
import 'package:flutter/material.dart';
import 'package:jokispieleapp/link.dart';
import 'herbert_progress_indicator.dart';
import 'database.dart';
import 'edit_note.dart';
import 'delete_dialog.dart';

class SeminarItem extends StatefulWidget {
  final DatabaseSpiele database;
  SeminarItem(this.database);
  @override
  _SeminarItemState createState() => _SeminarItemState();
}

class _SeminarItemState extends State<SeminarItem> {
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
              Random().nextBool() ? Colors.green[900]!.withOpacity(0.4) : Colors.brown.withOpacity(0.4),
              Color.fromRGBO(Random().nextInt(56)+10, Random().nextInt(56)+10, Random().nextInt(56)+10, 1)) //random Farbgebung mit vorgeschriebenen Wahrscheinlichkeiten
              : Colors.white, //Theme.of(context).cardColor,
          title: Text('Seminar:',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).brightness == Brightness.dark ? Colors.white70 : Colors.black,
            ),
          ),
          subtitle: Text('noch nicht ausgewählt',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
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
                          Details(widget.database,context)));
            }catch(err){widget.database.sendError(err.toString()+'\n in seminar > SeminarItem > ListTile > onTap');}
          },
        ),
      );
    }catch(err){
      widget.database.sendError(err.toString()+'\n in seminar > SeminarItem > build()');
      return Container();
    }
  }
}


class Details extends StatefulWidget {
  final DatabaseSpiele database;
  String? title, content;
  BuildContext context;
  Details(this.database,this.context);
  @override
  _DetailsState createState() => _DetailsState();
}

class _DetailsState extends State<Details> {

  void seminarBeitreten() {
  }

  void seminarVerlassen() async {
  }

  void reload() async {
  }

  @override
  Widget build(BuildContext context) {
    double schriftgroesse = 17;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black38,
        title: Text('Schwarzes Brett'),
        actions: [
          IconButton(icon: Icon(Icons.add), color: Colors.grey, onPressed: seminarBeitreten),
          IconButton(icon: Icon(Icons.remove), color: Colors.grey, onPressed: seminarVerlassen),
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
                          SelectableText(widget.title??'ohne Titel', textAlign: TextAlign.center, style: TextStyle(fontSize: 25,fontWeight: FontWeight.bold),),
                          FutureBuilder(
                              future: widget.database.getSchriftgroesse().then((value) => schriftgroesse = value ?? 17),
                              builder: (context, snapshot) {
                                if(snapshot.connectionState == ConnectionState.waiting)
                                  return HerbertCircularProgressIndicator();
                                else
                                  return SelectableTextWithLink(widget.content??'', textAlign: TextAlign.start, style: TextStyle(fontSize: schriftgroesse),database: widget.database, context: context);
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
