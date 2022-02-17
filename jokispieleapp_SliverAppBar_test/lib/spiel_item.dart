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
  bool geliked;
  @override
  _SpielItemState createState() => _SpielItemState();
}

class _SpielItemState extends State<SpielItem> {
  Color _color;
  void toggleLike() {
    try{
      widget.database.setGeliked(widget.title,!widget.geliked);
      setState(() {
        widget.geliked = !widget.geliked;
      });
      if(!widget.onHomePage)
        widget.database.refreshHome() ;
      //if(widget.geliked)
      //  Scaffold.of(context).showSnackBar(SnackBar(content: Text('Du hast das Spiel "${widget.name}" zu deinen Favoriten hinzugefügt.'),duration: Duration(seconds: 1)));
      //else
      //  Scaffold.of(context).showSnackBar(SnackBar(content: Text('Du hast das Spiel "${widget.name}" von deinen Favoriten entfernt.'),duration: Duration(seconds: 1),));
    }catch(err){widget.database.sendError(err.toString()+'\n in spiel_item > toggleLike()');}
  }
  Future<void> initLike() async{
    try{
      if(widget.geliked == null)
        widget.geliked = await widget.database.geliked(widget.title) ?? false;
    }catch(err){widget.database.sendError(err.toString()+'\n in spiel_item > initLike()');}
  }
  Future<void> initColor(){
    _color = Theme.of(context).brightness == Brightness.dark
        ? Color.alphaBlend(
        Random().nextBool() ? Colors.green[900].withOpacity(0.4) : Colors.brown.withOpacity(0.4),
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
                color: Theme.of(context).brightness == Brightness.dark ? Colors.white70 : Colors.black,
              ),
            ),
            trailing: FutureBuilder(
              future: initLike(),
              builder: (BuildContext context, AsyncSnapshot snapshot){
                try{
                  if(snapshot.connectionState == ConnectionState.waiting)
                    return Container(
                        child: Icon(Icons.favorite_border, color: Colors.grey,size: 24),
                        constraints: const BoxConstraints(minWidth: kMinInteractiveDimension, minHeight: kMinInteractiveDimension),
                    );
                  else
                    return IconButton(
                      onPressed: () => toggleLike(),
                      icon: widget.geliked
                          ? Icon(Icons.favorite, color: Colors.redAccent)
                          : Icon(Icons.favorite_border, color: Colors.grey),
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
