import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jokispieleapp/database.dart';

class StringItem extends StatefulWidget {
  final DatabaseSpiele _database;
  String _res = '';
  final String _labelname;
  StringItem(this._database,this._labelname);

  String getOutput(){
    return _res ?? '';
  }
  @override
  _StringItemState createState() => _StringItemState();
}
class _StringItemState extends State<StringItem> {
  @override
  Widget build(BuildContext context) {
    try{
      return TextField(
        decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),fillColor: Colors.black12,filled: true,labelText: widget._labelname),
        keyboardType: TextInputType.text,
        textInputAction: TextInputAction.next,
        maxLines: null,
        onChanged: (String value) {
          setState(() {
            widget._res = value;
          });
        },
      );
    }catch(err){
      widget._database.sendError(err.toString()+'\n in search_item > StringItem > build()');
      return Text('ERROR: '+err.toString());
    }
  }
}


class DropdownButtonSearchItem extends StatefulWidget {
  final DatabaseSpiele _database;
  String res = '<keine Auswahl>';
  final String labelname;
  final List<String> auswahl;
  DropdownButtonSearchItem(this._database,this.labelname,this.auswahl);

  String getOutput(){
    return res ?? '<keine Auswahl>';
  }
  @override
  _DropdownButtonSearchItemState createState() => _DropdownButtonSearchItemState();
}
class _DropdownButtonSearchItemState extends State<DropdownButtonSearchItem> {
  @override
  Widget build(BuildContext context) {
    try{
      if(!widget.auswahl.contains('<keine Auswahl>'))
        widget.auswahl.insert(0, '<keine Auswahl>');

      return ListTile(
        title: Text(widget.labelname,
            style: TextStyle(fontSize: 15)),
        trailing: DropdownButton<String>(
            value: widget.res,
            icon: Icon(Icons.arrow_drop_down),
            items: widget.auswahl.map<DropdownMenuItem<String>>((String s) {
              return DropdownMenuItem<String>(
                value: s,
                child: SizedBox(child: Text(s,style: TextStyle(fontSize: 15),),width: 140),
              );
            }).toList(),
            onChanged: (String value) {
              setState(() {
                widget.res = value;
              });
            },
          ),
      );
    }catch(err){
      widget._database.sendError(err.toString()+'\n in search_item > DropdownButtonSearchItem > build()');
      return Text('ERROR: '+err.toString());
    }
  }
}


///für Integers verwendet
class IntSearchItem extends StatefulWidget {
  final DatabaseSpiele _database;
  int _res = 0;
  final String _labelname;
  IntSearchItem(this._database,this._labelname);

  int getOutput(){
    return _res ?? 0;
  }
  @override
  _IntSearchItemState createState() => _IntSearchItemState();
}
class _IntSearchItemState extends State<IntSearchItem> {
  @override
  Widget build(BuildContext context) {
    try{
      return TextField(
        decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),fillColor: Colors.black12,filled: true,labelText:widget._labelname),
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.allow(RegExp("[0-9]"))],
        onChanged: (String value) {
          setState(() {
            widget._res = int.tryParse(value) ?? 0;
          });
        },
      );
    }catch(err){
      widget._database.sendError(err.toString()+'\n in search_item > IntSearchItem > build()');
      return Text('ERROR: '+err.toString());
    }
  }
}

/*
///für Doubles verwendet
class DoubleSearchItem extends StatefulWidget {
  final DatabaseSpiele _database;
  double _res = 0;
  final String _labelname;
  DoubleSearchItem(this._database,this._labelname);

  double getOutput(){
    return _res ?? 0;
  }
  @override
  _DoubleSearchItemState createState() => _DoubleSearchItemState();
}
class _DoubleSearchItemState extends State<DoubleSearchItem> {
  @override
  Widget build(BuildContext context) {
    try{
      return TextField(
        decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),fillColor: Colors.black12,filled: true,labelText:widget._labelname),
        keyboardType: TextInputType.numberWithOptions(decimal: true,signed: false),
        textInputAction: TextInputAction.next,
        inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.deny(',',replacementString: '.'),FilteringTextInputFormatter.allow(RegExp("[0-9.]"))],
        onChanged: (String value) {
          setState(() {
            widget._res = double.tryParse(value.replaceAll(',', '.')) ?? 0;
          });
        },
      );
    }catch(err){
      widget._database.sendError(err.toString()+'\n in search_item > DoubleSearchItem > build()');
      return Text('ERROR: '+err.toString());
    }
  }
}*/


class BoolSearchItem extends StatefulWidget {
  final DatabaseSpiele _database;
  DropdownButtonSearchItem _ddbsi;
  bool result = false;
  final String _labelname;
  final bool tristate;
  BoolSearchItem(this._database,this._labelname,{this.tristate=true});

  bool getOutput(){
    if (tristate) {
      switch (_ddbsi.getOutput() ?? '') {
        case 'ja':
          return true;
        case 'nein':
          return false;
        default:
          return null;
      }
    } else { //kein null erlaubt
      return result;
    }
  }
  @override
  _BoolSearchItemState createState() => _BoolSearchItemState();
}

class _BoolSearchItemState extends State<BoolSearchItem> {
  void update(bool state){
    setState(() {
      widget.result = state;
    });
  }
  @override
  Widget build(BuildContext context) {
    try{
      if (widget.tristate){
        widget._ddbsi = DropdownButtonSearchItem(widget._database,widget._labelname,['<keine Auswahl>','ja','nein']);
        return widget._ddbsi;
      } else { // kein tristate
        return ListTile(
          leading: Text(widget._labelname),
          trailing: Checkbox(value: widget.result, onChanged: update),
        );
      }
    }catch(err){
      widget._database.sendError(err.toString()+'\n in search_item > BoolSearchItem > build()');
      return Text('ERROR: '+err.toString());
    }
  }
}