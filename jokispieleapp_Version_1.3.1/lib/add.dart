import 'package:flutter/material.dart';
import 'package:jokispieleapp/herbert_progress_indicator.dart';
import 'package:jokispieleapp/zeug.dart';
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
  OpenStringItem? title;
  CheckboxStringItem? gruppenphase;
  CheckboxStringItem? spielkategorie;
  OpenIntItem? gruppengroesseMin;
  OpenIntItem? gruppengroesseMax;
  OpenStringItem? gruppengroesseZusatz;
  OpenStringItem? ort;
  OpenIntItem? alterMax;
  OpenIntItem? alterMin;
  OpenStringItem? alterZusatz;
  OpenIntItem? dauerMin;
  OpenIntItem? dauerMax;
  OpenStringItem? dauerZusatz;
  OpenStringItem? materialien;
  OpenStringItem? vorbereitung;
  OpenStringItem? ablauf;
  OpenStringItem? varianten;
  OpenStringItem? ausserdem;
  OpenImageItem? skizze;
  OpenStringItem? eigeneNotizen;

  //Wird mit einem FutureBuilder aufgerufen, da auf database gewartet werden muss.
  Future<void> initData() async {
    try{
      // kümmert sich ggf. um den Entwurf, der beim letzten Mal eingespeichert wurde
      Map<String,dynamic> entwurf = await widget.database.getEntwurfNeuesSpiel();

      if (entwurf.isNotEmpty) { // Es ist ein Entwurf vorhanden
        await showDialog<void>(
            context: context,
            builder: (BuildContext context) =>
                AlertDialog(
                  title: Text('Entwurf öffnen?'),
                  content: SingleChildScrollView(
                    child: Text(
                        'Es ist bereits ein Entwurf gespeichert. Willst du ihn öffnen? (Achtung: Es kann immer nur ein Entwurf gleichzeitig gespeichert sein!)'),
                  ),
                  actions: <Widget>[
                    TextButton(
                      child: Text('Ja, Entwurf öffnen',
                          style: TextStyle(color: Colors.green)),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                    TextButton(
                      child: Text(
                          'Nein, Entwurf verwerfen', style: TextStyle(color: Colors.red)),
                      onPressed: () {
                        // lösche den Entwurf aus der Variable 'entwurf'. Nicht aber aus dem Speicher!
                        // Wenn ein Eintrag in einer Map nicht vorhanden ist, wird null ausgegeben -> passt perfekt
                        entwurf.clear();
                        // lösche den letzten Entwurf aus dem Speicher
                        widget.database.setEntwurfNeuesSpiel(null);
                        Navigator.pop(context);
                      },
                    ),
                    TextButton(
                      child: Text(
                          'Nein, aber Entwurf behalten', style: TextStyle(color: Colors.blue)),
                      onPressed: () {
                        // lösche den Entwurf aus der Variable 'entwurf'. Nicht aber aus dem Speicher!
                        // Wenn ein Eintrag in einer Map nicht vorhanden ist, wird null ausgegeben -> passt perfekt
                        entwurf.clear();
                        Navigator.pop(context);
                      },
                    ),
                  ],
                )
        );
      }

      // eigentliches initData
      title = OpenStringItem(widget.database,'Name des Spiels',hintText: 'nicht freilassen!',initialValue: entwurf['title']);
      gruppengroesseMin = OpenIntItem(widget.database,'Mindestgruppengröße',initialValue: entwurf['gruppengroesseMin']);
      gruppengroesseMax = OpenIntItem(widget.database,'Maximalgruppengröße',initialValue: entwurf['gruppengroesseMax']);
      gruppengroesseZusatz = OpenStringItem(widget.database,'Zusatzangaben zur Gruppengröße',hintText: 'z.B.: "Gerade Anzahl."',initialValue: entwurf['gruppengroesseZusatz']);
      ort = OpenStringItem(widget.database,'Ort',initialValue: entwurf['ort']);
      alterMin = OpenIntItem(widget.database,'Mindestalter (in Jahren)',initialValue: entwurf['alterMin']);
      alterMax = OpenIntItem(widget.database,'Maximalalter (in Jahren)',initialValue: entwurf['alterMax']);
      alterZusatz = OpenStringItem(widget.database,'Zusatzangaben zum Alter',hintText: 'z.B.: "Ab 10: erschwerte Variante."',initialValue: entwurf['alterZusatz']);
      dauerMin = OpenIntItem(widget.database,'Mindestdauer (in Minuten)',initialValue: entwurf['dauerMin']);
      dauerMax = OpenIntItem(widget.database,'Maximaldauer (in Minuten)',initialValue: entwurf['dauerMax']);
      dauerZusatz = OpenStringItem(widget.database,'Zusatzangaben zur Dauer',hintText: 'z.B.: "(3-5 Runden á 3 Minuten.)"',initialValue: entwurf['dauerZusatz']);
      materialien = OpenStringItem(widget.database,'Materialien',initialValue: entwurf['materialien']);
      vorbereitung = OpenStringItem(widget.database,'Vorbereitung',initialValue: entwurf['vorbereitung']);
      ablauf = OpenStringItem(widget.database,'Ablauf',initialValue: entwurf['ablauf']);
      varianten = OpenStringItem(widget.database,'Variationen',initialValue: entwurf['varianten']);
      ausserdem = OpenStringItem(widget.database,'Außerdem zu beachten',initialValue: entwurf['ausserdem']);
      skizze = OpenImageItem(widget.database,'Skizze',/*initialValue: entwurf['skizze']*/);
      gruppenphase = CheckboxStringItem(widget.database,"Gruppenphase",await widget.database.getAlleGruppenphasen(),canAddChoice: false,initialValue: entwurf['gruppenphase']);
      spielkategorie = CheckboxStringItem(widget.database,"Spielkategorie",await widget.database.getAlleSpielkategorien(),canAddChoice: true,initialValue: entwurf['spielkategorie'],
          infoText: 'Hier kann man verschiedene Spielkategorien auswählen.\nMehrfachauswahl ist erwünscht.\n\n"Auf den Bus warten" bezeichnet ein Spiel, welches man schnell und ohne Materialien improvisieren kann, also z.B. beim Warten auf den Bus.\n\nBeim Hinzufügen einer neuen Spielkategorie bitte <OK> bzw. <ENTER> drücken!');
      eigeneNotizen = OpenStringItem(widget.database, 'Notiz',hintText: 'persönliche Notizen',initialValue: entwurf['eigeneNotizen']);
    }catch(err){widget.database.sendError(err.toString()+' in add > initData()');}
  }

  Future<void> speichern(context) async {
    try{//fügt das Spiel zur Database hinzu
      if(title?.getOutput() == '')//wenn das Namensfeld leer ist
        showDialog(context: context, builder: (BuildContext context) => AlertDialog(title: Text('Warnung:'),
            content: Text('Das Spiel ist traurig, wenn es keinen Namen hat :('),
            actions: [TextButton(child: Text('OK'), onPressed: () => Navigator.pop(context))]));
      else if((await widget.database.getAlleNamen()).contains(title?.getOutput()))//wenn schon ein Spiel mit diesem Namen existiert
        showDialog(context: context, builder: (BuildContext context) => AlertDialog(title: Text('Warnung:'),
            content: Text('Der neue Spielname existiert schon. Jenes andere Spiel würde überschrieben werden. Wenn Du es wirklich ändern willst, kannst Du es über die Bearbeitungsfunktion in der Detailansicht jenes Spiels tun.'),
            actions: [TextButton(child: Text('OK'), onPressed: () => Navigator.pop(context))]));
      else if(/*gruppenphase.textFieldIsNotEmpty() ||*/ spielkategorie==null || spielkategorie!.textFieldIsNotEmpty())//Wenn eine neue Spielkategorie noch nicht bestätigt wurde
        showDialog(context: context, builder: (BuildContext context) => AlertDialog(title: Text('Warnung:'),
            content: Text('Bitte bestätige die neue Gruppenphase/Spielkategorie mit <OK> bzw. <ENTER> im entsprechenden Feld.'),
            actions: [TextButton(child: Text('OK'), onPressed: () => Navigator.pop(context))]));
      else if(//gruppenphase.getOutput()==[] && spielkategorie.getOutput()==[]&&
          gruppengroesseMin?.getOutput()==0 && gruppengroesseMax?.getOutput()==0 && gruppengroesseZusatz?.getOutput()==''
          &&ort?.getOutput()==''
          &&alterMin?.getOutput()==0 && alterMax?.getOutput()==0 && alterZusatz?.getOutput()==''
          &&dauerMin?.getOutput()==0 && dauerMax?.getOutput()==0 && dauerZusatz?.getOutput()==''
          &&materialien?.getOutput()==''
          &&vorbereitung?.getOutput()==''
          &&ablauf?.getOutput()==''
          &&varianten?.getOutput()==''
          &&ausserdem?.getOutput()==''
          &&eigeneNotizen?.getOutput()=='')//falls alle Felder leer sind
        showDialog(context: context, builder: (BuildContext context) => AlertDialog(title: Text('Warnung:'),
            content: Text('Bitte fülle die Spielanleitung aus. Danke.'),
            actions: [TextButton(child: Text('OK'), onPressed: () => Navigator.pop(context))]));
      else if(title?.getOutput() != null) { // wenn das Namensfeld nicht-leer ist und nicht null ausgibt
        widget.database.addSpiel(
          title!.getOutput(),
          gruppenphase?.getOutput(),
          spielkategorie?.getOutput(),
          gruppengroesseMin?.getOutput().toInt(),
          gruppengroesseMax?.getOutput().toInt(),
          gruppengroesseZusatz?.getOutput(),
          ort?.getOutput(),
          null,
          alterMin?.getOutput().toInt(),
          alterMax?.getOutput().toInt(),
          alterZusatz?.getOutput(),
          dauerMin?.getOutput(),
          dauerMax?.getOutput(),
          dauerZusatz?.getOutput(),
          materialien?.getOutput(),
          vorbereitung?.getOutput(),
          ablauf?.getOutput(),
          varianten?.getOutput(),
          ausserdem?.getOutput(),
          eigeneNotizen?.getOutput(),
          false,
        );
        FocusScope.of(context).unfocus();
        Navigator.pop(context);
      }
    }catch(err){widget.database.sendError(err.toString()+'\n in add > speichern()');}
  }

  Future<bool> _requestPop() async {
    try{
      if(title?.getOutput() != ''
          //|| (gruppenphase.getOutput() ?? []) !=[] || (spielkategorie.getOutput() ?? []) !=[]
          || gruppengroesseMin?.getOutput()!=0 || gruppengroesseMax?.getOutput()!=0 || gruppengroesseZusatz?.getOutput()!=''
          || ort?.getOutput()!=''
          || alterMin?.getOutput()!=0 || alterMax?.getOutput()!=0 || alterZusatz?.getOutput()!=''
          || dauerMin?.getOutput()!=0 || dauerMax?.getOutput()!=0 || dauerZusatz?.getOutput()!=''
          || materialien?.getOutput()!=''
          || vorbereitung?.getOutput()!=''
          || ablauf?.getOutput()!=''
          || varianten?.getOutput()!=''
          || ausserdem?.getOutput()!=''
          || eigeneNotizen?.getOutput()!='') {
        bool? _entwurfSpeichern, _leavePage;
        await showDialog<void>(
          context: context,
          builder: (BuildContext context) =>
            AlertDialog(
              title: Text('Als Entwurf speichern?'),
              content: SingleChildScrollView(
                child: Text(
                    'Das bereits Eingegebene wird sonst nicht gespeichert!\nDu bist dabei, diese Seite zu verlassen.'),
              ),
              actions: <Widget>[
                TextButton(
                  child: Text('Ja',
                      style: TextStyle(color: Colors.green)),
                  onPressed: () {
                    _entwurfSpeichern = true;
                    _leavePage = true;
                    Navigator.pop(context);
                  },
                ),
                TextButton(
                  child: Text(
                      'Nein', style: TextStyle(color: Colors.red)),
                  onPressed: () {
                    _entwurfSpeichern = false;
                    _leavePage = true;
                    Navigator.pop(context);
                  },
                ),
                TextButton(
                  child: Text(
                      'Abbrechen', style: TextStyle(color: Colors.blue)),
                  onPressed: () {
                    _entwurfSpeichern = false;
                    _leavePage = false;
                    Navigator.pop(context);
                  },
                ),
              ],
            )
        );
        if (_entwurfSpeichern ?? false)
          // speichere den Entwurf
          widget.database.setEntwurfNeuesSpiel({
            'title': title?.getOutput(),
            'gruppenphase': gruppenphase?.getOutput(),
            'spielkategorie': spielkategorie?.getOutput(),
            'gruppengroesseMin': gruppengroesseMin?.getOutput().toInt(),
            'gruppengroesseMax': gruppengroesseMax?.getOutput().toInt(),
            'gruppengroesseZusatz': gruppengroesseZusatz?.getOutput(),
            'ort': ort?.getOutput(),
            /*skizze: skizze.getOutput()*/
            'alterMin': alterMin?.getOutput().toInt(),
            'alterMax': alterMax?.getOutput().toInt(),
            'alterZusatz': alterZusatz?.getOutput(),
            'dauerMin': dauerMin?.getOutput(),
            'dauerMax': dauerMax?.getOutput(),
            'dauerZusatz': dauerZusatz?.getOutput(),
            'materialien': materialien?.getOutput(),
            'vorbereitung': vorbereitung?.getOutput(),
            'ablauf': ablauf?.getOutput(),
            'varianten': varianten?.getOutput(),
            'ausserdem': ausserdem?.getOutput(),
            'eigeneNotizen': eigeneNotizen?.getOutput(),
          });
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
    final Color? appbarColor = Theme.of(context).brightness == Brightness.dark ? Colors.brown[800] : Colors.amber[700];
    return WillPopScope(
      onWillPop: _requestPop,// wenn die Seite verlassen wird
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Abbrechen',
            icon: Icon(Icons.clear),
            onPressed: () async {
              if(await _requestPop())
                Navigator.pop(context);
            },),
          title: Text('Neues Spiel'),
          backgroundColor: appbarColor,
          actions: <Widget>[
            Builder(builder: (BuildContext context) =>
              IconButton(
                tooltip: 'Fertig',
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
                                title ?? Container(),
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
                                Row(mainAxisAlignment: MainAxisAlignment.center,children:[const Text('Alter der Teilnehmys'), InfotextButton('Alter der Teilnehmys',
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
                                DoubleDivider(height: 20),
                                eigeneNotizen ?? Container(),
                                DoubleDivider(height: 20),
                                skizze ?? Container(),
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
        floatingActionButton: FloatingActionButton(
          tooltip: 'Fertig',
          backgroundColor: appbarColor,
          child: Icon(Icons.done,color: Theme.of(context).textTheme.bodyMedium?.color),
          onPressed: () => speichern(context),
        ),
      ),
    );
  }
}
