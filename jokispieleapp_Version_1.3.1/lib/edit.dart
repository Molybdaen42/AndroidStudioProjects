import 'package:flutter/material.dart';
import 'zeug.dart';
import 'herbert_progress_indicator.dart';
import 'database.dart';
import 'add_items.dart';
import 'infotext.dart';

class EditSpiel extends StatefulWidget {
  final DatabaseSpiele database;
  final String titleAlt;
  final refresh;
  EditSpiel(this.database, this.titleAlt, this.refresh);

  @override
  _EditSpielState createState() => _EditSpielState();
}

class _EditSpielState extends State<EditSpiel> {
  bool changed = false; // sobald ein Eintrag verändert wurde, wird changed auf true gesetzt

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

  // namenAlt ist widget.namenAlt
  late List<String> gruppenphaseAlt;
  late List<String> spielkategorieAlt;
  late int gruppengroesseMinAlt;
  late int gruppengroesseMaxAlt;
  late String gruppengroesseZusatzAlt;
  late String ortAlt;
  late int alterMinAlt;
  late int alterMaxAlt;
  late String alterZusatzAlt;
  late int dauerMinAlt;
  late int dauerMaxAlt;
  late String dauerZusatzAlt;
  late String materialienAlt;
  late String vorbereitungAlt;
  late String ablaufAlt;
  late String variantenAlt;
  late String ausserdemAlt;
  late String eigeneNotizenAlt;

  void wasChanged(){
    changed = true;
  }

  Future<void> initData() async {
    try{
      gruppenphaseAlt = await widget.database.gruppenphase(widget.titleAlt);
      spielkategorieAlt = await widget.database.spielkategorie(widget.titleAlt);
      gruppengroesseMinAlt = await widget.database.gruppengroesseMin(widget.titleAlt);
      gruppengroesseMaxAlt = await widget.database.gruppengroesseMax(widget.titleAlt);
      gruppengroesseZusatzAlt = await widget.database.gruppengroesseZusatz(widget.titleAlt);
      ortAlt = await widget.database.ort(widget.titleAlt);
      alterMinAlt = await widget.database.alterMin(widget.titleAlt);
      alterMaxAlt = await widget.database.alterMax(widget.titleAlt);
      alterZusatzAlt = await widget.database.alterZusatz(widget.titleAlt);
      dauerMinAlt = await widget.database.dauerMin(widget.titleAlt);
      dauerMaxAlt = await widget.database.dauerMax(widget.titleAlt);
      dauerZusatzAlt = await widget.database.dauerZusatz(widget.titleAlt);
      materialienAlt = await widget.database.materialien(widget.titleAlt);
      vorbereitungAlt = await widget.database.vorbereitung(widget.titleAlt);
      ablaufAlt = await widget.database.ablauf(widget.titleAlt);
      variantenAlt = await widget.database.varianten(widget.titleAlt);
      ausserdemAlt = await widget.database.ausserdem(widget.titleAlt);
      eigeneNotizenAlt = await widget.database.getEigeneNotizen(widget.titleAlt);

      title = OpenStringItem(widget.database,'Name des Spiels',hintText: 'nicht freilassen!',initialValue: widget.titleAlt,changed: wasChanged);
      gruppengroesseMin = OpenIntItem(widget.database,'Mindestgruppengröße',initialValue: gruppengroesseMinAlt,changed: wasChanged);
      gruppengroesseMax = OpenIntItem(widget.database,'Maximalgruppengröße',initialValue: gruppengroesseMaxAlt,changed: wasChanged);
      gruppengroesseZusatz = OpenStringItem(widget.database,'Zusatzangaben zur Gruppengröße',hintText: 'z.B.: "Gerade Anzahl."',initialValue: gruppengroesseZusatzAlt,changed: wasChanged);
      ort = OpenStringItem(widget.database,'Ort',initialValue: ortAlt,changed: wasChanged);
      alterMin = OpenIntItem(widget.database,'Mindestalter (in Jahren)',initialValue: alterMinAlt,changed: wasChanged);
      alterMax = OpenIntItem(widget.database,'Maximalalter (in Jahren)',initialValue: alterMaxAlt,changed: wasChanged);
      alterZusatz = OpenStringItem(widget.database,'Zusatzangaben zum Alter',hintText: 'z.B.: "Ab 10: erschwerte Variante."',initialValue: alterZusatzAlt,changed: wasChanged);
      dauerMin = OpenIntItem(widget.database,'Mindestdauer (in Minuten)',initialValue: dauerMinAlt,changed: wasChanged);
      dauerMax = OpenIntItem(widget.database,'Maximaldauer (in Minuten)',initialValue: dauerMaxAlt,changed: wasChanged);
      dauerZusatz = OpenStringItem(widget.database,'Zusatzangaben zur Dauer',initialValue: dauerZusatzAlt,changed: wasChanged);
      materialien = OpenStringItem(widget.database,'Materialien',initialValue: materialienAlt,changed: wasChanged);
      vorbereitung = OpenStringItem(widget.database,"Vorbereitung",initialValue: vorbereitungAlt,changed: wasChanged);
      ablauf = OpenStringItem(widget.database,'Ablauf',initialValue: ablaufAlt,changed: wasChanged);
      varianten = OpenStringItem(widget.database,'Variationen',initialValue: variantenAlt,changed: wasChanged);
      ausserdem = OpenStringItem(widget.database,'Außerdem zu beachten',initialValue: ausserdemAlt,changed: wasChanged);
      skizze = OpenImageItem(widget.database,'Skizze',changed: wasChanged);
      gruppenphase = CheckboxStringItem(widget.database,'Gruppenphase',await widget.database.getAlleGruppenphasen(),initialValue: gruppenphaseAlt,canAddChoice: false,changed: wasChanged);
      spielkategorie = CheckboxStringItem(widget.database,'Spielkategorie',await widget.database.getAlleSpielkategorien(),initialValue: spielkategorieAlt,canAddChoice: true,
          infoText: 'Hier kann man verschiedene Spielkategorien auswählen.\nMehrfachauswahl ist erwünscht.\n\n"Auf den Bus warten" bezeichnet ein Spiel, welches man schnell und ohne Materialien improvisieren kann, also z.B. beim Warten auf den Bus.\n\nBeim Hinzufügen einer neuen Spielkategorie bitte <OK> bzw. <ENTER> drücken!',
          changed: wasChanged);
      eigeneNotizen = OpenStringItem(widget.database, 'eigene Notizen',changed: wasChanged,hintText: 'persönliche Notizen');
    }catch(err){widget.database.sendError(err.toString()+'\n in edit > initData()');}
  }

  Future<void> speichern() async {
    try{
      if(title?.getOutput() == '')//wenn das Namensfeld leer ist
        showDialog(context: context, builder: (BuildContext context) => AlertDialog(title: Text('Warnung:'),
            content: Text('Das Spiel ist traurig, wenn es keinen Namen hat :('),
            actions: [TextButton(child: Text('OK'), onPressed: () => Navigator.pop(context))]));
      else if(title?.getOutput() != widget.titleAlt && (await widget.database.getAlleNamen()).contains(title?.getOutput()))//wenn der neue Namen schon existiert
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
      else{
        if ((title?.getOutput() ?? widget.titleAlt) != widget.titleAlt) { //wenn der Name verändert wurde
          await widget.database.deleteSpiel(widget.titleAlt);
        }
        await widget.database.addSpiel(
          title!.getOutput(),
          gruppenphase?.getOutput(),
          spielkategorie?.getOutput(),
          gruppengroesseMin?.getOutput().toInt(),
          gruppengroesseMax?.getOutput().toInt(),
          gruppengroesseZusatz?.getOutput(),
          ort?.getOutput(),
          await widget.database.skizze(widget.titleAlt),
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
          await widget.database.isPinned(widget.titleAlt),
        );
        widget.refresh(title?.getOutput() ?? widget.titleAlt); //refresht den Detailscreen
        Navigator.pop(context);
      }
    }catch(err){widget.database.sendError(err.toString()+'\n in edit > speichern()');}
  }

  Future<bool> _requestPop() async {
    try{
      /*if(namen.getOutput() != widget.namenAlt
          //|| gruppenphase.getOutput() != await widget.database.gruppenphase(widget.namenAlt)
          //|| spielkategorie.getOutput() != await widget.database.spielkategorie(widget.namenAlt)
          || gruppengroesseMin.getOutput() != await widget.database.gruppengroesseMin(widget.namenAlt)
          || gruppengroesseMax.getOutput() != await widget.database.gruppengroesseMax(widget.namenAlt)
          || gruppengroesseZusatz.getOutput() != await widget.database.gruppengroesseZusatz(widget.namenAlt)
          || ort.getOutput() != await widget.database.ort(widget.namenAlt)
          || alterMin.getOutput() != await widget.database.alterMin(widget.namenAlt)
          || alterMax.getOutput() != await widget.database.alterMax(widget.namenAlt)
          || alterZusatz.getOutput() != await widget.database.alterZusatz(widget.namenAlt)
          || dauerMin.getOutput() != await widget.database.dauerMin(widget.namenAlt)
          || dauerMax.getOutput() != await widget.database.dauerMax(widget.namenAlt)
          || dauerZusatz.getOutput() != await widget.database.dauerZusatz(widget.namenAlt)
          || materialien.getOutput() != await widget.database.materialien(widget.namenAlt)
          || vorbereitung.getOutput() != await widget.database.vorbereitung(widget.namenAlt)
          || ablauf.getOutput() != await widget.database.ablauf(widget.namenAlt)
          || varianten.getOutput() != await widget.database.varianten(widget.namenAlt)
          || ausserdem.getOutput() != await widget.database.ausserdem(widget.namenAlt)
          || eigeneNotizen.getOutput() != await widget.database.eigeneNotizen(widget.namenAlt)) {*/
      if (changed){
        bool _leavePage = false;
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
                        //_leavePage = false;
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
        return _leavePage;
      }else //wenn noch keine Eingaben gemacht worden sind
        return true;
    }catch(err){
      widget.database.sendError(err.toString()+'\n in edit > _requestPop()');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color? appbarColor = Theme.of(context).brightness == Brightness.dark ? Colors.pink[900]?.withOpacity(0.7) : Colors.pink[700];
    try{
      return WillPopScope(
        onWillPop: _requestPop,// wenn die Seite verlassen wird
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(icon: Icon(Icons.clear),
              onPressed: () async {
                if(await _requestPop())
                  Navigator.pop(context);
                },),
            title: Text('Bearbeitungsmodus'),
            backgroundColor: appbarColor,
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
                                  Row(mainAxisAlignment: MainAxisAlignment.center,children:[const Text('Alter der Teilnehmerys'), InfotextButton('Alter',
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
                                  const DoubleDivider(height: 20,),
                                  eigeneNotizen ?? Container(),
                                  const DoubleDivider(height: 20),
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
                  widget.database.sendError(err.toString()+'\n in edit > build() > body');
                  return Container();
                }
              }
          ),
          floatingActionButton: FloatingActionButton(
            tooltip: 'Fertig',
            backgroundColor: appbarColor,
            child: Icon(Icons.done, color: Theme.of(context).textTheme.bodyMedium?.color),
            onPressed: speichern,
          ),
        ),
      );
    }catch(err){
      widget.database.sendError(err.toString()+'\n in edit > build()');
      return Container();
    }
  }
}
