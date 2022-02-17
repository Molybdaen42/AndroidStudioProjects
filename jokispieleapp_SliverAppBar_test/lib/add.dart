import 'package:flutter/material.dart';
import 'package:jokispieleapp/herbert_progress_indicator.dart';
import 'database.dart';
import 'add_items.dart';
import 'infotext.dart';

class AddSpiel extends StatefulWidget {
  AddSpiel(this.database);
  final DatabaseSpiele database;

  @override
  _AddSpielState createState() => _AddSpielState();
}

class _AddSpielState extends State<AddSpiel> {
  //Widgets zum Eintragen der jeweiligen Dinge. Sie sind in add_items.dart definiert.
  OpenStringItem namen;
  CheckboxStringItem gruppenphase;
  CheckboxStringItem spielkategorie;
  OpenIntItem gruppengroesseMin;
  OpenIntItem gruppengroesseMax;
  OpenStringItem gruppengroesseZusatz;
  OpenStringItem ort;
  OpenIntItem alterMin;
  OpenIntItem alterMax;
  OpenStringItem alterZusatz;
  OpenDoubleItem dauerMin;
  OpenDoubleItem dauerMax;
  OpenStringItem dauerZusatz;
  OpenStringItem materialien;
  OpenStringItem vorbereitung;
  OpenStringItem ablauf;
  OpenStringItem varianten;
  OpenStringItem ausserdem;
  OpenImageItem skizze;

  //Wird mit einem FutureBuilder aufgerufen, da auf database gewartet werden muss.
  Future<void> initData() async {
    try{
      namen = OpenStringItem(widget.database,'Name',hintText: 'nicht freilassen!');
      gruppengroesseMin = OpenIntItem(widget.database,'Mindestgruppengröße');
      gruppengroesseMax = OpenIntItem(widget.database,'Maximalgruppengröße');
      gruppengroesseZusatz = OpenStringItem(widget.database,'Zusatzangaben zur Gruppengröße',hintText: 'z.B.: "Gerade Anzahl."');
      ort = OpenStringItem(widget.database,'Ort');
      alterMin = OpenIntItem(widget.database,'Mindestalter (in Jahren)');
      alterMax = OpenIntItem(widget.database,'Maximalalter (in Jahren)');
      alterZusatz = OpenStringItem(widget.database,'Zusatzangaben zum Alter',hintText: 'z.B.: "Ab 10: erschwerte Variante."');
      dauerMin = OpenDoubleItem(widget.database,'Mindestdauer (in Minuten)');
      dauerMax = OpenDoubleItem(widget.database,'Maximaldauer (in Minuten)');
      dauerZusatz = OpenStringItem(widget.database,'Zusatzangaben zur Dauer',hintText: 'z.B.: "(3-5 Runden á 3 Minuten.)"');
      materialien = OpenStringItem(widget.database,'Materialien');
      vorbereitung = OpenStringItem(widget.database,'Vorbereitung');
      ablauf = OpenStringItem(widget.database,'Ablauf');
      varianten = OpenStringItem(widget.database,'Variationen');
      ausserdem = OpenStringItem(widget.database,'Außerdem zu beachten');
      skizze = OpenImageItem(widget.database,'Skizze');
      gruppenphase = CheckboxStringItem(widget.database,"Gruppenphase",await widget.database.getAlleGruppenphasen(),canAddChoice: false);
      spielkategorie = CheckboxStringItem(widget.database,"Spielkategorie",await widget.database.getAlleSpielkategorien(),canAddChoice: true,
          infoText: 'Hier kann man verschiedene Spielkategorien auswählen.\nMehrfachauswahl ist erwünscht.\n\n"Auf den Bus warten" bezeichnet ein Spiel, welches man schnell und ohne Materialien improvisieren kann, also z.B. beim Warten auf den Bus.\n\nBeim Hinzufügen einer neuen Spielkategorie bitte <OK> bzw. <ENTER> drücken!');
    }catch(err){widget.database.sendError(err.toString()+' in add > initData()');}
  }

  Future<void> speichern(context) async {
    try{//fügt das Spiel zur Database hinzu
      if(namen.getOutput() == '')//wenn das Namensfeld leer ist
        showDialog(context: context, builder: (BuildContext context) => AlertDialog(title: Text('Warnung:'),
            content: Text('Das Spiel ist traurig, wenn es keinen Namen hat :('),
            actions: [TextButton(child: Text('OK'), onPressed: () => Navigator.pop(context))]));
      else if(namen.getOutput().contains('.'))//keine Punkte erlaubt, weil Firebase das sonst als Map oder so erkennt und rummeckert
        showDialog(context: context, builder: (BuildContext context) => AlertDialog(title: Text('Warnung:'),
            content: Text('Das Spiel darf keinen Punkt im Namen haben. Sorry :('),
            actions: [TextButton(child: Text('OK'), onPressed: () => Navigator.pop(context))]));
      else if((await widget.database.getAlleNamen() ?? []).contains(namen.getOutput()))//wenn schon ein Spiel mit diesem Namen existiert
        showDialog(context: context, builder: (BuildContext context) => AlertDialog(title: Text('Warnung:'),
            content: Text('Der neue Spielname existiert schon. Jenes andere Spiel würde überschrieben werden. Wenn Du es wirklich ändern willst, kannst Du es über die Bearbeitungsfunktion in der Detailansicht jenes Spiels tun.'),
            actions: [TextButton(child: Text('OK'), onPressed: () => Navigator.pop(context))]));
      else if(/*gruppenphase.textFieldIsNotEmpty() ||*/ spielkategorie.textFieldIsNotEmpty())//Wenn eine neue Spielkategorie noch nicht bestätigt wurde
        showDialog(context: context, builder: (BuildContext context) => AlertDialog(title: Text('Warnung:'),
            content: Text('Bitte bestätige die neue Gruppenphase/Spielkategorie mit <OK> bzw. <ENTER> im entsprechenden Feld.'),
            actions: [TextButton(child: Text('OK'), onPressed: () => Navigator.pop(context))]));
      else if(//gruppenphase.getOutput()==[] && spielkategorie.getOutput()==[]&&
          gruppengroesseMin.getOutput()==0 && gruppengroesseMax.getOutput()==0 && gruppengroesseZusatz.getOutput()==''
          &&ort.getOutput()==''
          &&alterMin.getOutput()==0 && alterMax.getOutput()==0 && alterZusatz.getOutput()==''
          &&dauerMin.getOutput()==0 && dauerMax.getOutput()==0 && dauerZusatz.getOutput()==''
          &&materialien.getOutput()==''
          &&vorbereitung.getOutput()==''
          &&ablauf.getOutput()==''
          &&varianten.getOutput()==''
          &&ausserdem.getOutput()=='')//falls alle Felder leer sind
        showDialog(context: context, builder: (BuildContext context) => AlertDialog(title: Text('Warnung:'),
            content: Text('Bitte fülle die Spielanleitung aus. Danke.'),
            actions: [TextButton(child: Text('OK'), onPressed: () => Navigator.pop(context))]));
      else if(namen.getOutput() != '') {
        widget.database.addSpiel(
          namen.getOutput(),
          gruppenphase.getOutput(),
          spielkategorie.getOutput(),
          gruppengroesseMin.getOutput().toInt(),
          gruppengroesseMax.getOutput().toInt(),
          gruppengroesseZusatz.getOutput(),
          ort.getOutput(),
          null,
          alterMin.getOutput().toInt(),
          alterMax.getOutput().toInt(),
          alterZusatz.getOutput(),
          dauerMin.getOutput(),
          dauerMax.getOutput(),
          dauerZusatz.getOutput(),
          materialien.getOutput(),
          vorbereitung.getOutput(),
          ablauf.getOutput(),
          varianten.getOutput(),
          ausserdem.getOutput(),
          false,
        );
        FocusScope.of(context).unfocus();
        Navigator.pop(context);
      }
    }catch(err){widget.database.sendError(err.toString()+'\n in add > speichern()');}
  }

  Future<bool> _requestPop() async {
    try{
      if(namen.getOutput() != ''
          //|| (gruppenphase.getOutput() ?? []) !=[] || (spielkategorie.getOutput() ?? []) !=[]
          || gruppengroesseMin.getOutput()!=0 || gruppengroesseMax.getOutput()!=0 || gruppengroesseZusatz.getOutput()!=''
          || ort.getOutput()!=''
          || alterMin.getOutput()!=0 || alterMax.getOutput()!=0 || alterZusatz.getOutput()!=''
          || dauerMin.getOutput()!=0 || dauerMax.getOutput()!=0 || dauerZusatz.getOutput()!=''
          || materialien.getOutput()!=''
          || vorbereitung.getOutput()!=''
          || ablauf.getOutput()!=''
          || varianten.getOutput()!=''
          || ausserdem.getOutput()!='') {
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
      widget.database.sendError(err.toString()+'\n in add > _requestPop()');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _requestPop,// wenn die Seite verlassen wird
      child: Scaffold(
        appBar: AppBar(
          leading: TextButton(child: Text('Abbrechen',style: TextStyle(color: Theme.of(context).textTheme.bodyText2.color),),
            onPressed: () async {
              if(await _requestPop())
                Navigator.pop(context);
            },),
          title: Text('Neues Spiel'),
          backgroundColor: Theme.of(context).brightness == Brightness.dark ? Colors.brown[800] : Colors.amber[700],
          actions: <Widget>[
            Builder(builder: (BuildContext context) =>
              IconButton(
                icon: Icon(Icons.done),
                onPressed: () => speichern(context),
            )),
          ],
        ),
        body: FutureBuilder(
          future: initData(),
          builder: (BuildContext context, AsyncSnapshot snapshot){
            if(snapshot.connectionState == ConnectionState.waiting)
              return Center(child: HerbertCircularProgressIndicator());
            else
              try{//gibt die Eintragedinger aus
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
                            padding: const EdgeInsets.symmetric(horizontal: 10,vertical: 10),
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
                            child: Column(
                              children: [
                                Row(mainAxisAlignment: MainAxisAlignment.center,children:[const Text('Name des Spiels'), InfotextButton('Name des Spiels',
                                    'Ist irgendwie selbsterklärend, oder?\nBis auf einen Punkt: Bitte keine Punkte im Namen verwenden!'),],),
                                namen ?? Container(),
                                const Divider(height: 20),
                                gruppenphase ?? Container(),
                                const Divider(height: 20),
                                spielkategorie ?? Container(),
                                const Divider(height: 20),
                                Row(mainAxisAlignment: MainAxisAlignment.center,children:[const Text('Gruppengröße'), InfotextButton('Gruppengröße',
                                    'Wenn man nichts als Mindest-/Maximalgröße angibt, wird der Wert auf 0 gesetzt.\nDie Zusatzangabe folgt auf einen Punkt, d.h. der erste Buchstabe sollte ein Großbuchstabe sein.'),],),
                                gruppengroesseMin ?? Container(),
                                gruppengroesseMax ?? Container(),
                                gruppengroesseZusatz ?? Container(),
                                const Divider(height: 20),
                                ort ?? Container(),
                                const Divider(height: 20),
                                Row(mainAxisAlignment: MainAxisAlignment.center,children:[const Text('Alter der Teilnehmer'), InfotextButton('Alter der Teilnehmer',
                                    'Wenn man nichts als Mindest-/Maximalalter angibt, wird der Wert auf 0 gesetzt.\nDie Zusatzangabe folgt auf einen Punkt, d.h. der erste Buchstabe sollte ein Großbuchstabe sein.'),],),
                                alterMin ?? Container(),
                                alterMax ?? Container(),
                                alterZusatz ?? Container(),
                                const Divider(height: 20),
                                Row(mainAxisAlignment: MainAxisAlignment.center,children:[const Text('Spieldauer'), InfotextButton('Spieldauer',
                                    'Wenn man nichts als Mindest-/Maximaldauer angibt, wird der Wert auf 0 gesetzt.\nDie Zusatzangabe folgt auf einen Punkt, d.h. der erste Buchstabe sollte ein Großbuchstabe sein.'),],),
                                dauerMin ?? Container(),
                                dauerMax ?? Container(),
                                dauerZusatz ?? Container(),
                                const Divider(height: 20),
                                Row(mainAxisAlignment: MainAxisAlignment.center,children:[const Text('Materialien'), InfotextButton('Materialien',
                                    'Bitte leer lassen, wenn keine Materialien benötigt werden.'),],),
                                materialien ?? Container(),
                                const Divider(height: 20),
                                vorbereitung ?? Container(),
                                const Divider(height: 20),
                                ablauf ?? Container(),
                                const Divider(height: 20),
                                Row(mainAxisAlignment: MainAxisAlignment.center,children:[const Text('Varianten'), InfotextButton('Varianten',
                                    'Mögliche Varianten/Variationen des Spiels, bspw. für unterschiedliche Altersgruppen angepasst.'),],),
                                varianten ?? Container(),
                                const Divider(height: 20),
                                ausserdem ?? Container(),
                                const Divider(height: 20),
                                skizze ?? Container(),
                                IconButton(
                                  icon: Icon(Icons.done,color: Theme.of(context).textTheme.bodyText2.color),
                                  iconSize: 60,
                                  onPressed: () => speichern(context),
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
              widget.database.sendError(err.toString()+' in add > Scaffold');
              return Text('ERROR: '+err.toString());
            }
          }
        ),
      ),
    );
  }
}
