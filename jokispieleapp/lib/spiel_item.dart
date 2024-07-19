import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'detail_screen.dart';
import 'database.dart';
import 'herbert_easteregg.dart';

class SpielItem extends StatefulWidget {
  final String title;
  final DatabaseSpiele database;
  final bool onHomePage;
  SpielItem(this.database,this.title,this.onHomePage);
  bool? pinned;
  @override
  _SpielItemState createState() => _SpielItemState();
}

class _SpielItemState extends State<SpielItem> {
  Color? _color;
  void togglePinned() {
    try{
      bool? newpinned = widget.pinned!=null ? !widget.pinned! : null;
      widget.database.setPinned(widget.title,newpinned);
      setState(() {
        widget.pinned = newpinned;
      });
      if(!widget.onHomePage)
        widget.database.refreshHome() ;
    }catch(err){widget.database.sendError(err.toString()+'\n in spiel_item > togglePinned()');}
  }
  Future<void> initPinned() async{
    try{
      if(widget.pinned == null)
        widget.pinned = await widget.database.isPinned(widget.title);
    }catch(err){widget.database.sendError(err.toString()+'\n in spiel_item > initPinned()');}
  }
  Future<void> initColor(){
    _color = Theme.of(context).brightness == Brightness.dark
        ? Color.alphaBlend(
          /*Random().nextBool() ? */Colors.green[900]!.withOpacity(0.4)/* : Colors.brown.withOpacity(0.4)*/,
          Color.fromRGBO(Random().nextInt(56)+10, Random().nextInt(56)+10, Random().nextInt(56)+10, 1))
        : Colors.white; //Theme.of(context).cardColor,
    return Future.value(true);
  }
  @override
  Widget build(BuildContext context) {
    try{
      return Container(
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).scaffoldBackgroundColor,width: 2),
        ),
        child: FutureBuilder(
          future: initColor(),
          builder: (BuildContext context, AsyncSnapshot snapshot) => ListTile(
            tileColor: _color,
            title: Text(
              widget.title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodySmall?.color, //Theme.of(context).brightness == Brightness.dark ? Colors.white70 : Colors.black,
              ),
            ),
            trailing: FutureBuilder(
              future: initPinned(),
              builder: (BuildContext context, AsyncSnapshot snapshot){
                try{
                  if(snapshot.connectionState == ConnectionState.waiting)
                    return Container(
                        child: Icon(Icons.push_pin_outlined, color: Colors.grey,size: 24),
                        constraints: const BoxConstraints(minWidth: kMinInteractiveDimension, minHeight: kMinInteractiveDimension),
                    );
                  else
                    return IconButton(
                      tooltip: 'Anpinnen',
                      onPressed: () => togglePinned(),
                      icon: widget.pinned ?? false
                          ? Icon(Icons.push_pin, color: Colors.orangeAccent)
                          : Icon(Icons.push_pin_outlined, color: Colors.grey),
                    );
                }catch(err){
                  widget.database.sendError(err.toString()+'\n in spiel_item > Container > FutureBuilder');
                  return Text('ERROR: '+err.toString());
                }
              }
            ),
            onTap: () {
              try{
                FocusScope.of(context).unfocus();
                Navigator.push<Widget>(
                    context,
                    MaterialPageRoute<Widget>(
                        builder: (BuildContext context) =>
                            DetailScreen(widget.database,widget.title,
                                Theme.of(context).brightness == Brightness.dark
                                  ? _color
                                  : Colors.indigoAccent)));
              }catch(err){widget.database.sendError(err.toString()+'\n in spiel_item > ListTile > onTap');}
            },
            onLongPress: () { //Herbert-Easteregg
              try{
                if(widget.title.contains('Herbert')) {
                  Herbert(widget.database).herbert(context);
                }else{
                  showDialog<void>(
                    context: context,
                    builder: (BuildContext context) =>
                        AlertDialog(title: const Text('Suche wo anders.'),content: Text('Hier hat sich Du-Weißt-Schon-Wer nicht versteckt   : - /')));
                }
              }catch(err){widget.database.sendError(err.toString()+'\n in spiel_item > ListTile > onLongPress');}
            },
          ),
        ),
      );
    }catch(err){
      widget.database.sendError(err.toString()+'\n in spiel_item > build()');
      return Container();
    }
  }
}
