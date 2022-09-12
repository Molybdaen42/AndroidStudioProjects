import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jokispieleapp/database.dart';
import 'package:jokispieleapp/infotext.dart';

///erschafft ein Textfeld, in das ein String eingetragen und ausgelesen werden kann
class OpenStringItem extends StatefulWidget {
  String initialValue;//String, der auch am Ende ausgegeben wird
  final DatabaseSpiele database;
  final String labelname;
  final String hintText, infoText;
  final changed;
  OpenStringItem(this.database,this.labelname,{this.initialValue, this.infoText, this.hintText, this.changed});

  String getOutput(){
    try{
      return (initialValue ?? '').trim();
    }catch(err){
      database.sendError(err.toString()+'\n in add_item > OpenStringItem > getOutput()');
      return '';
    }
  }
  @override
  _OpenStringItemState createState() => _OpenStringItemState();
}
class _OpenStringItemState extends State<OpenStringItem> {
  @override
  Widget build(BuildContext context) {
    try{
      return ListTile(
        trailing: (widget.infoText != null)
            ? SizedBox(width: 30, child: InfotextButton(widget.labelname,widget.infoText))
            : null,
        title: TextFormField(
          autocorrect: true,
          textInputAction: TextInputAction.newline,
          keyboardType: TextInputType.multiline,
          initialValue: widget.initialValue ?? '',
          decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),fillColor: Colors.black12,filled: true,labelText: widget.labelname,hintText: widget.hintText ?? ''),
          inputFormatters: [
            FilteringTextInputFormatter.deny('  \n',replacementString: '\n   ▪ '),
            FilteringTextInputFormatter.deny(' \n',replacementString: '\n• '),
            FilteringTextInputFormatter.deny('\n •',replacementString: '\n   ▪'),
            FilteringTextInputFormatter.deny('\n  •',replacementString: '\n   ▪'),
          ],
          maxLines: null,
          onChanged: (String value) {
            setState(() {
              if (widget.changed != null) {
                try {
                  widget.changed();
                } catch (err){
                  if (err.runtimeType == NoSuchMethodError)
                    widget.changed(value);
                  else
                    widget.database.sendError(err.toString()+'\n in add_item > OpenStringItem > build() > TextFormField > onChanged()');
                }
              }
              widget.initialValue = value;
            });
          },
        ),
      );
    }catch(err){
      widget.database.sendError(err.toString()+'\n in add_item > OpenStringItem > build()');
      return Container();
    }
  }
}

///erschafft eine Auswahlliste
class CheckboxStringItem extends StatefulWidget {
  Map<String,bool> res = {};
  List<Widget> radios = [];
  final DatabaseSpiele database;
  final String labelname, infoText;
  List<String> auswahl;
  final initialValue; // type List<String> //auch am Ende ausgegeben
  final bool canAddChoice;
  final TextEditingController _textEditingController = TextEditingController();
  final changed;
  CheckboxStringItem(this.database,this.labelname,this.auswahl,{@required this.canAddChoice, this.initialValue, this.infoText, this.changed});

  List<String> getOutput(){
    try {
      List<String> resList = res.keys.toList();
      resList.removeWhere((element) => !res[element]);
      return resList;
    }catch(err){
      database.sendError(err.toString()+'\n in add_item > CheckboxStringItem > getOutput()');
      return initialValue ?? '';
    }
  }
  bool textFieldIsNotEmpty(){
    try {
      return _textEditingController.value.text != '';
    }catch(err){
      database.sendError(err.toString()+'\n in add_item > CheckboxStringItem > textFieldIsNotEmpty()');
      return true;
    }
  }
  @override
  _CheckboxStringItemState createState() => _CheckboxStringItemState();
}
class _CheckboxStringItemState extends State<CheckboxStringItem> {
  @override
  void dispose() {
    widget._textEditingController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    try{
      //verarbeitet das initialValue
      for(String s in (widget.initialValue ?? []))
        if(!widget.res.containsKey(s))//wenn die Auswahl noch nicht getroffen wurde (wegen setState())
          widget.res[s] = true;

      //fügt die einzelnen Auswahlmöglichkeiten zu einer Liste zusammen / aktualisiert sie bei setState()
      widget.radios.clear();
      widget.radios.add(Row(mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(widget.labelname),
            widget.infoText != null ? InfotextButton(widget.labelname,widget.infoText) : Container()]));
      for(String item_string in widget.auswahl){
        widget.radios.add(
          CheckboxListTile(
            activeColor: Colors.green[700],
            title: Text(item_string,style: TextStyle(fontSize: 14)),
            value: widget.res[item_string] ?? false,
            onChanged: (bool value) {
              setState(() {
                if (widget.changed != null) widget.changed();
                widget.res[item_string] = value;
              });
            },
          ),
        );
      }

      if(widget.canAddChoice) {
        //Möglichkeit zum Hinzufügen neuer Gruppenphasen/Spielkategorien zu o.g. Liste hinzugefügt
        widget.radios.add(TextField(
          style: TextStyle(fontSize: 14),
          decoration: InputDecoration(labelText: 'weitere ' + widget.labelname,
              hintText: 'erst bei Bestätigung aktiv'),
          maxLines: 1,
          controller: widget._textEditingController,
          onSubmitted: (String value) =>
          {
            value = value.trim(),
            if(value != '' && !widget.auswahl.contains(value)) {
              //wenn es das neue Item nicht leer ist und noch nicht existiert
              widget.res[value] = true,
              setState(() {
                if (widget.changed != null) widget.changed();
                widget.auswahl.add(value);
              }),
              widget._textEditingController.clear(),
            }
          },
        ));
      }

      //Gibt das ganze Gedöns an den Bildschirm weiter
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 10),
        child: Column(
          children: widget.radios,
        ),
      );
    }catch(err){
      widget.database.sendError(err.toString()+'\n in add_item > CheckboxStringItem > build()');
      return Container();
    }
  }
}


///erschafft ein Textfeld, in das ein Integer/Double eingetragen und ausgelesen werden kann
class OpenIntItem extends StatefulWidget {
  int initialValue;//String, der auch am Ende ausgegeben wird
  final DatabaseSpiele database;
  final String labelname, infoText;
  final changed;
  OpenIntItem(this.database,this.labelname,{this.infoText, this.initialValue, this.changed});

  int getOutput(){
    try{
      return initialValue ?? 0;
    }catch(err){
      database.sendError(err.toString()+'\n in add_item > OpenIntItem > getOutput()');
      return 0;
    }
  }
  @override
  _OpenIntItemState createState() => _OpenIntItemState();
}

class _OpenIntItemState extends State<OpenIntItem> {
  @override
  Widget build(BuildContext context) {
    try{
      return ListTile(
        trailing: (widget.infoText != null)
            ? InfotextButton(widget.labelname,widget.infoText) //SizedBox(width: 20, child: InfotextButton(widget.labelname,widget.infoText))
            : null,
        title: TextFormField(
          decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),fillColor: Colors.black12,filled: true,labelText: widget.labelname),
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.allow(RegExp("[0-9]"))],
          initialValue: (widget.initialValue ?? '').toString(),
          onChanged: (String value) {
            setState(() {
              if (widget.changed != null) widget.changed();
              widget.initialValue = int.tryParse(value ?? '0') ?? 0;
            });
          },
        ),
      );
    }catch(err) {
      widget.database.sendError(err.toString() + '\n in add_item > OpenIntItem > build()');
      return Text('ERROR: '+err.toString());
    }
  }
}

/*
///erschafft ein Textfeld, in das ein Integer/Double eingetragen und ausgelesen werden kann
class OpenDoubleItem extends StatefulWidget {
  double initialValue;//String, der auch am Ende ausgegeben wird
  final DatabaseSpiele database;
  final String labelname, infoText;
  OpenDoubleItem(this.database,this.labelname,{this.infoText, this.initialValue});

  double getOutput(){
    try{
      return initialValue ?? 0;
    }catch(err){
      database.sendError(err.toString()+'\n in add_item > OpenDoubleItem > getOutput()');
      return 0;
    }
  }
  @override
  _OpenDoubleItemState createState() => _OpenDoubleItemState();
}

class _OpenDoubleItemState extends State<OpenDoubleItem> {
  @override
  Widget build(BuildContext context) {
    try{
      return ListTile(
        trailing: (widget.infoText != null)
            ? InfotextButton(widget.labelname,widget.infoText) //SizedBox(width: 20, child: InfotextButton(widget.labelname,widget.infoText))
            : null,
        title: TextFormField(
          decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),fillColor: Colors.black12,filled: true,labelText: widget.labelname),
          keyboardType: TextInputType.numberWithOptions(decimal: true, signed: false),
          textInputAction: TextInputAction.next,
          inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.deny(',',replacementString: '.'),FilteringTextInputFormatter.allow(RegExp("[0-9.]"))],
          initialValue: (widget.initialValue ?? '').toString(),
          onChanged: (String value) {
            setState(() {
              widget.initialValue = double.tryParse(value ?? '0') ?? 0;
            });
          },
        ),
      );
    }catch(err) {
      widget.database.sendError(err.toString() + '\n in add_item > OpenDoubleItem > build()');
      return Text('ERROR: '+err.toString());
    }
  }
}*/

class OpenImageItem extends StatelessWidget {
  String res;
  final DatabaseSpiele database;
  final String labelname;
  final changed;
  OpenImageItem(this.database,this.labelname, {this.changed});

  String getOutput(){
    return res ?? '';
  }
  @override
  Widget build(BuildContext context) {
    return //Column(children: <Widget>[
      //ImagePreviews(imagePaths, onDelete: _onDeleteImage),
      //ListTile(
        //leading: Icon(Icons.add),
        //title: Text("Add image"),
        //onTap: () async {
          //final imagePicker = ImagePicker();
          //final pickedFile = await imagePicker.getImage(
          //  source: ImageSource.gallery,
          //);
          //if (pickedFile != null) {
          //  setState(() {
          //    if (widget.changed != null) widget.changed();
          //    imagePaths.add(pickedFile.path);
          //  });
          //}
        //},
      //),
    //]);
    //const Text('Sorry, Skizze noch nicht möglich. Vllt. im nächsten Update.');
    const Text('Wenn du eine Skizze hinzufügen möchtest, kannst du sie Joachim schicken, der es beim nächsten Update integriert.\nAber vielleicht hat er bis dahin schon das Problem gefixt, dass du dein Bild nicht einfach hier hochladen kannst. Wer weiß.');
  }
}
