import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'copy_item.dart';
import 'database.dart';
import 'edit.dart';
import 'eigene_Notizen.dart';
import 'herbert_easteregg.dart';
import 'herbert_progress_indicator.dart';
import 'link.dart';
import 'zeug.dart';

///Ein Scaffold, das die Daten des gewünschten Spiels auflistet.
class DetailScreen extends StatefulWidget {
  final DatabaseSpiele database;
  String title;
  final appBarColor;
  DetailScreen(this.database,this.title,this.appBarColor);
  double schriftgroesse, zeilenabstand;
  bool pinned, editable;

  String textGruppenphase, textSpielkategorie;
  int gruppengroesseMax, gruppengroesseMin;
  String gruppengroesseZusatz, ort;
  int alterMin, alterMax;
  String alterZusatz;
  int dauerMin, dauerMax; //oder lieber double?
  String dauerZusatz, materialien, vorbereitung, ablauf, varianten, ausserdem, skizze, eigeneNotizen;


  @override
  _DetailScreenState createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  ///initialisiert widget.pinned
  Future<void> initPinnedAndEditable() async {
    try{
      widget.pinned = await widget.database.isPinned(widget.title) ?? false;
      widget.editable = await widget.database.isEditingAllowed() ?? false;
    }catch(err){widget.database.sendError(err.toString()+'\n in detail_screen > initPinnedAndEditable()');}
  }
  ///initialisiert den ganzen Rest
  Future<void> initData() async{
    try {
      if(await widget.database.isOnline()) {
        List<String> gruppenphase, spielkategorie;

        await Future.wait(<Future<dynamic>>[ // multithreading => wir warten am Ende auf alle Tasks
          widget.database.getSchriftgroesse()               .then((value) => widget.schriftgroesse = value ?? 16),
          widget.database.getZeilenabstand()                .then((value) => widget.zeilenabstand = value ?? 1.5),
          widget.database.gruppenphase(widget.title)        .then((value) => gruppenphase = value ?? []),
          widget.database.spielkategorie(widget.title)      .then((value) => spielkategorie = value ?? []),
          widget.database.gruppengroesseMax(widget.title)   .then((value) => widget.gruppengroesseMax = value ?? 0),
          widget.database.gruppengroesseMin(widget.title)   .then((value) => widget.gruppengroesseMin = value ?? 0),
          widget.database.gruppengroesseZusatz(widget.title).then((value) => widget.gruppengroesseZusatz = value ?? ''),
          widget.database.ort(widget.title)                 .then((value) => widget.ort = value ?? ''),
          widget.database.alterMin(widget.title)            .then((value) => widget.alterMin = value ?? 0),
          widget.database.alterMax(widget.title)            .then((value) => widget.alterMax = value ?? 0),
          widget.database.alterZusatz(widget.title)         .then((value) => widget.alterZusatz = value ?? ''),
          widget.database.dauerMin(widget.title)            .then((value) => widget.dauerMin = value ?? 0),
          widget.database.dauerMax(widget.title)            .then((value) => widget.dauerMax = value ?? 0),
          widget.database.dauerZusatz(widget.title)         .then((value) => widget.dauerZusatz = value ?? ''),
          widget.database.materialien(widget.title)         .then((value) => widget.materialien = value ?? ''),
          widget.database.vorbereitung(widget.title)        .then((value) => widget.vorbereitung = value ?? ''),
          widget.database.ablauf(widget.title)              .then((value) => widget.ablauf = value ?? ''),
          widget.database.varianten(widget.title)           .then((value) => widget.varianten = value ?? ''),
          widget.database.ausserdem(widget.title)           .then((value) => widget.ausserdem = value ?? ''),
          widget.database.skizze(widget.title)              .then((value) => widget.skizze = value ?? ''),
          widget.database.getEigeneNotizen(widget.title)    .then((value) => widget.eigeneNotizen = value ?? ''),
        ]);

        widget.textGruppenphase = '';
        if (gruppenphase.length != 0) {
          for (int i = 1; i < gruppenphase.length; i++)
            widget.textGruppenphase += gruppenphase[i] + ', ';
          widget.textGruppenphase += gruppenphase[0];
        }
        widget.textSpielkategorie = '';
        if (spielkategorie.length != 0) {
          for (int i = 1; i < spielkategorie.length; i++)
            widget.textSpielkategorie += spielkategorie[i] + ', ';
          widget.textSpielkategorie += spielkategorie[0];
        }
      }else{ //wenn offline
        widget.schriftgroesse = 16; widget.zeilenabstand = 1.5;
        widget.textGruppenphase = widget.textSpielkategorie = widget.gruppengroesseZusatz = widget.ort =
            widget.dauerZusatz = widget.materialien = widget.vorbereitung = widget.ablauf =
            widget.varianten = widget.ausserdem = widget.skizze = widget.alterZusatz = '';
        widget.gruppengroesseMax = widget.gruppengroesseMin = widget.alterMin =
            widget.alterMax = widget.dauerMin = widget.dauerMax = 0;
      }
    }catch(err){widget.database.sendError(err.toString()+'\n in detail_screen > initData()');}
  }

  SliverAppBar showSliverAppBar() {
    return SliverAppBar(
      bottom: PreferredSize(preferredSize: Size.fromHeight(0),child: Container(),),
      pinned: true,
      floating: true,
      snap: true,
      backgroundColor: widget.appBarColor,//Theme.of(context).brightness == Brightness.dark ? Colors.teal[800].withOpacity(0.7) : Colors.indigoAccent,
      //title: Container(child: ScrollingText(text: widget.title),height: 50),
      actions: [
        //Hier kann man die persönlichen Notizen zu diesem Spiel bearbeiten
        IconButton(
          tooltip: 'persönliche Notizen',
          icon: Icon(Icons.note),
          onPressed: () async {
            try{
              await showEditEigeneNotiz(widget.database,widget.title, (){}, context);
              setState(() {}); //Könnte man bestimmt auch so lösen, dass nicht die ganze Seite neu geladen werden muss, aber Baum
            }catch(err){widget.database.sendError(err.toString()+'\n in detail_screen > showSliverAppBar > actions: [] > IconButton(persönliche Notizen)');}
          },
        ),
        FutureBuilder(
          future: initPinnedAndEditable(),
          builder: (BuildContext context, AsyncSnapshot snapshot) {
            try{
              if (snapshot.connectionState == ConnectionState.waiting)
                return HerbertCircularProgressIndicator();
              else
                return Row(
                  children: [
                    //Button zum Anpinnen des Spieles
                    PinnedIcon(widget.database,widget.title,widget.pinned,(bool newPinned) => {widget.pinned = newPinned}),
                    //Ändern der Schriftgröße
                    IconButton(tooltip: 'Schriftgröße ändern',icon: const Text('aA',style: TextStyle(fontSize: 18),),
                      onPressed: () async {
                        await widget.database.setNextSchriftgroesse();
                        setState(() {});
                      },),
                    //Bearbeitungsbutton
                    widget.editable ? IconButton(//Edit-Button
                      tooltip: 'Bearbeiten',
                      icon: Icon(Icons.edit, color: Colors.white70),
                      onPressed: () {
                        try{
                          FocusScope.of(context).unfocus();
                          Navigator.push<Widget>(
                              context,
                              MaterialPageRoute<Widget>(
                                  builder: (BuildContext context) =>
                                      EditSpiel(widget.database,widget.title, (String newTitle) => setState(()=>{widget.title = newTitle}))));
                        }catch(err){widget.database.sendError(err.toString()+'\n in detail_screen > Scaffold > actions: [] > IconButton(edit)');}
                      },
                    ) : Container(),
                    //Der Share-Button ist ein paar Zeilen weiter unten
                  ],
                );
            }catch(err){
              widget.database.sendError(err.toString()+'\n in detail_screen > Scaffold > actions: [] > FutureBuilder');
              return Text('ERROR: '+err.toString());
            }
          },
        ),
        //Share-Button
        IconButton(
          tooltip: 'Teilen',
          onPressed: () {
            try{
              CopySpiel().copySpiel(widget.database,context,widget.title,
                  widget.gruppengroesseMin,widget.gruppengroesseMax,widget.gruppengroesseZusatz,widget.ort,widget.alterMin,widget.alterMax,widget.alterZusatz,widget.dauerMin,
                  widget.dauerMax,widget.dauerZusatz,widget.materialien,widget.vorbereitung,widget.ablauf,widget.varianten,widget.ausserdem);
            }catch(err){widget.database.sendError(err.toString()+'\n in detail_screen > Scaffold > actions: [] > IconButton(copy)');}
          },
          icon: Icon(Icons.copy, color: Colors.white70),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context){
    try{
      return Scaffold(//backgroundColor: Colors.white70,
        body: CustomScrollView(
          slivers: [
            showSliverAppBar(),
            SliverList(delegate: SliverChildListDelegate(
              [FutureBuilder(
              future: initData(),
              builder: (BuildContext context, AsyncSnapshot snapshot) {
                try{
                  if (snapshot.connectionState == ConnectionState.waiting)
                    return HerbertLinearProgressIndicator();
                  else if(snapshot.hasError) { //wenn z.B. keine Daten vom Spiel vorhanden/abrufbar sind
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      alignment: Alignment.center,
                      color: Colors.black,
                      child: Text('\nMoin, das Spiel hat gerade keine Daten im Cache.\n'
                          'Probiere mal, den Sychronisierungsbutton in den Einstellungen zu drücken.\n'
                          'Es kann auch sein, dass dies ein anderer Fehler ist, der anders behoben werden muss. Wenn er beim erneuten Ausprobieren nach einer Synchronisation wieder auftritt, wäre ein Bugreport an Joachim ganz gut.\n\nERROR: ${snapshot.error}.'
                          ,style: TextStyle(color: Colors.green,height: 1.5)),
                    );
                  }else {//wenn alles fertig geladen hat
                    return RefreshIndicator(
                      onRefresh: () async {setState(() {});},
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
                                builder: (BuildContext context, BoxConstraints boxConstraints) => Column(
                                  children: <Widget>[
                                    const Text('\n',style: TextStyle(fontSize: 7)),
                                    SelectableText(widget.title+'\n',style: TextStyle(fontSize: widget.schriftgroesse+8,fontWeight: FontWeight.bold),textAlign: TextAlign.center),

                                    if (widget.textGruppenphase != '' &&
                                        widget.textGruppenphase != null)
                                      Column(children: [
                                        SelectableText('Gruppenphase(n)',
                                            style: TextStyle(fontSize: widget.schriftgroesse,
                                                fontWeight: FontWeight.bold,height: widget.zeilenabstand)),
                                        SelectableText(widget.textGruppenphase + '\n',
                                          style: TextStyle(fontSize: widget.schriftgroesse,height: widget.zeilenabstand),textAlign: TextAlign.center,),
                                      ]),

                                    if (widget.textSpielkategorie != '' &&
                                        widget.textSpielkategorie != null)
                                      Column(children: [
                                        SelectableText('Spielkategorie(n)',
                                            style: TextStyle(fontSize: widget.schriftgroesse,
                                                fontWeight: FontWeight.bold,height: widget.zeilenabstand)),
                                        SelectableText(widget.textSpielkategorie + '\n',
                                          style: TextStyle(fontSize: widget.schriftgroesse,height: widget.zeilenabstand),textAlign: TextAlign.center,),
                                      ]),

                                    if (widget.gruppengroesseMax != 0 || widget.gruppengroesseMin != 0 || widget.gruppengroesseZusatz != '')
                                      Column(children: [
                                        SelectableText('Gruppengröße',
                                            style: TextStyle(fontSize: widget.schriftgroesse,
                                                fontWeight: FontWeight.bold,height: widget.zeilenabstand)),
                                        SelectableTextWithLink(widget.gruppengroesseMin != widget.gruppengroesseMax
                                            ? widget.gruppengroesseMin.toString() + " - " + widget.gruppengroesseMax.toString() + " Teilnehmys${(widget.gruppengroesseZusatz ?? '') != '' ? '. '+widget.gruppengroesseZusatz :''}\n"
                                            : widget.gruppengroesseMin.toString() +
                                            " Teilnehmys${(widget.gruppengroesseZusatz ?? '') != '' ? '. '+widget.gruppengroesseZusatz :''}\n",
                                          style: TextStyle(fontSize: widget.schriftgroesse,height: widget.zeilenabstand),textAlign: TextAlign.center,database: widget.database, context: context),
                                      ]),

                                    if(widget.ort != '' && widget.ort != null)
                                      Column(children: [
                                        SelectableText('Ort',
                                            style: TextStyle(fontSize: widget.schriftgroesse,
                                                fontWeight: FontWeight.bold,height: widget.zeilenabstand)),
                                        SelectableTextWithLink(widget.ort + '\n',
                                          style: TextStyle(fontSize: widget.schriftgroesse,height: widget.zeilenabstand),textAlign: TextAlign.center,database: widget.database, context: context),
                                      ]),

                                    if(widget.alterMax != 0 || widget.alterMin != 0 || widget.alterZusatz != '')
                                      Column(children: [
                                        SelectableText('Alter der Teilnehmys',
                                            style: TextStyle(fontSize: widget.schriftgroesse,
                                                fontWeight: FontWeight.bold,height: widget.zeilenabstand)),
                                        SelectableTextWithLink(widget.alterMin != widget.alterMax
                                            ? widget.alterMin.toString() + ' - ' + widget.alterMax.toString() + ' Jahre${(widget.alterZusatz ?? '') != '' ? '. '+widget.alterZusatz :''}\n'
                                            : widget.alterMin.toString() + ' Jahre${(widget.alterZusatz ?? '') != '' ? '. '+widget.alterZusatz :''}\n',
                                          style: TextStyle(fontSize: widget.schriftgroesse,height: widget.zeilenabstand),textAlign: TextAlign.center,database: widget.database, context: context),
                                      ]),

                                    if(widget.dauerMax != 0 || widget.dauerMin != 0 || widget.dauerZusatz != '')
                                      Column(children: [
                                        SelectableText('Spieldauer',
                                            style: TextStyle(fontSize: widget.schriftgroesse,
                                                fontWeight: FontWeight.bold,height: widget.zeilenabstand)),
                                        /*widget.dauerMin.ceilToDouble() != widget.dauerMin //wenn Nachkommastellen
                                            ?*/ SelectableTextWithLink(widget.dauerMin != widget.dauerMax
                                              ? widget.dauerMin.toString() + ' - ' + widget.dauerMax.toString() + ' Minuten${(widget.dauerZusatz ?? '') != '' ? '. '+widget.dauerZusatz :''}\n'
                                              : widget.dauerMin.toString() + ' Minuten${(widget.dauerZusatz ?? '') != '' ? '. '+widget.dauerZusatz :''}\n',
                                                style: TextStyle(fontSize: widget.schriftgroesse,height: widget.zeilenabstand),textAlign: TextAlign.center,database: widget.database, context: context)
                                            /*: SelectableTextWithLink(widget.dauerMin != widget.dauerMax
                                              ? widget.dauerMin.toInt().toString() + ' - ' + widget.dauerMax.toInt().toString() + ' Minuten${(widget.dauerZusatz ?? '') != '' ? '. '+widget.dauerZusatz :''}\n'
                                              : widget.dauerMin.toInt().toString() + ' Minuten${(widget.dauerZusatz ?? '') != '' ? '. '+widget.dauerZusatz :''}\n',
                                          style: TextStyle(fontSize: widget.schriftgroesse,height: widget.zeilenabstand),textAlign: TextAlign.center,database: widget.database, context: context),*/
                                      ]),

                                    if(widget.materialien != '' && widget.materialien != null)
                                      Column(children: [
                                        SelectableText('Materialien',
                                            style: TextStyle(fontSize: widget.schriftgroesse,
                                                fontWeight: FontWeight.bold,height: widget.zeilenabstand)),
                                        SizedBox(width: boxConstraints.maxWidth,
                                          child: SelectableTextWithLink(widget.materialien + '\n',
                                            style: TextStyle(fontSize: widget.schriftgroesse,height: widget.zeilenabstand),textAlign: TextAlign.start,database: widget.database, context: context),
                                        ),
                                      ]),

                                    if(widget.vorbereitung != '' && widget.vorbereitung != null)
                                      Column(children: [
                                        SelectableText('Vorbereitung',
                                            style: TextStyle(fontSize: widget.schriftgroesse,
                                                fontWeight: FontWeight.bold,height: widget.zeilenabstand)),
                                        SizedBox(width: boxConstraints.maxWidth,
                                          child: SelectableTextWithLink(widget.vorbereitung + '\n',
                                            style: TextStyle(fontSize: widget.schriftgroesse,height: widget.zeilenabstand),textAlign: TextAlign.start,database: widget.database, context: context),
                                        ),
                                      ]),

                                    if(widget.ablauf != '' && widget.ablauf != null)
                                      Column(children: [
                                        SelectableText('Ablauf',
                                            style: TextStyle(fontSize: widget.schriftgroesse,
                                                fontWeight: FontWeight.bold,height: widget.zeilenabstand)),
                                        SizedBox(width: boxConstraints.maxWidth,
                                          child: SelectableTextWithLink(widget.ablauf + '\n',
                                            style: TextStyle(fontSize: widget.schriftgroesse,height: widget.zeilenabstand),textAlign: TextAlign.start,database: widget.database, context: context),
                                        ),
                                      ]),

                                    if(widget.varianten != '' && widget.varianten != null)
                                      Column(children: [
                                        SelectableText('Varianten',
                                            style: TextStyle(fontSize: widget.schriftgroesse,
                                                fontWeight: FontWeight.bold,height: widget.zeilenabstand)),
                                        SizedBox(width: boxConstraints.maxWidth,
                                          child: SelectableTextWithLink(widget.varianten + '\n',
                                            style: TextStyle(fontSize: widget.schriftgroesse,height: widget.zeilenabstand),textAlign: TextAlign.start,database: widget.database, context: context),
                                        ),
                                      ]),

                                    if(widget.ausserdem != '' && widget.ausserdem != null)
                                      Column(children: [
                                        SelectableText('Außerdem zu beachten',
                                            style: TextStyle(fontSize: widget.schriftgroesse,
                                                fontWeight: FontWeight.bold,height: widget.zeilenabstand)),
                                        SizedBox(width: boxConstraints.maxWidth,
                                          child: SelectableTextWithLink(widget.ausserdem + '\n',
                                            style: TextStyle(fontSize: widget.schriftgroesse,height: widget.zeilenabstand),textAlign: TextAlign.start,database: widget.database, context: context),
                                        ),
                                      ]),

                                    if(widget.skizze != '')
                                      Column(children: [
                                        SelectableText('Skizze',
                                            style: TextStyle(fontSize: widget.schriftgroesse,
                                                fontWeight: FontWeight.bold,height: widget.zeilenabstand)),
                                        Image(
                                          image: AssetImage(widget.skizze),
                                          errorBuilder: (BuildContext context, Object exception, StackTrace stackTrace) {
                                            return Text('Das Bild ${widget.skizze} konnte nicht geladen werden 😢\n\n${exception.toString()}');
                                          },
                                        ), //ToDo: Image.network(widget.skizze)
                                      ]),

                                    //Persönliche Notizen
                                    DoubleDivider(),
                                    if(widget.eigeneNotizen != null)
                                      Column(children: [
                                        SelectableText('Eigene Notizen',
                                            style: TextStyle(fontSize: widget.schriftgroesse,
                                                fontWeight: FontWeight.bold,height: widget.zeilenabstand)),
                                        SizedBox(width: boxConstraints.maxWidth,
                                          child: EigeneNotiz(
                                            database: widget.database,
                                            content: widget.eigeneNotizen,
                                            title: widget.title,
                                            schriftgroesse: widget.schriftgroesse,
                                            zeilenabstand: widget.zeilenabstand,
                                          ),
                                        ),
                                      ]),

                                    //Herbert-Easteregg
                                    Random().nextInt(10) == 0
                                        ? Random().nextInt(2) == 0
                                        ? Column(children: [const Text('\n\n'), ListTile(leading: TextButton(child: Image(image: AssetImage('assets/Herbert.jpg')), onPressed: () => Herbert(widget.database).herbert(context)))])
                                        : Column(children: [const Text('\n\n'), ListTile(trailing: TextButton(child: Image(image: AssetImage('assets/Herbert.jpg')), onPressed: () => Herbert(widget.database).herbert(context)))])
                                        : Container(),
                                  ],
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
                    );
                  }
                }catch(err){
                  widget.database.sendError(err.toString()+'\n in detail_screen > Scaffold > body > FutureBuilder');
                  return SelectableText('ERROR: '+err.toString());
                }
              },
              ),
              ],
            ),
            ),
          ],
        ),
      );
    }catch(err){
      widget.database.sendError(err.toString()+'\n in detail_screen > build()');
      return Container();
    }
  }
}


class PinnedIcon extends StatefulWidget {
  final DatabaseSpiele database;
  final String title;
  final changeTo;
  bool pinned;
  PinnedIcon(this.database,this.title,this.pinned,this.changeTo);

  @override
  _PinnedIconState createState() => _PinnedIconState();
}

class _PinnedIconState extends State<PinnedIcon> {
  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Anpinnen',
      icon: widget.pinned
          ? Icon(Icons.push_pin, color: Colors.orangeAccent)
          : Icon(Icons.push_pin_outlined, color: Colors.white70),
      onPressed: () async {
        try{
          widget.changeTo(!widget.pinned);
          await widget.database.setPinned(widget.title,!widget.pinned);
          widget.database.refreshHome();
          setState(() {
            widget.pinned = !widget.pinned;
          });
        }catch(err){widget.database.sendError(err.toString()+'\n in detail_screen > Scaffold > actions: [] > FutureBuilder > IconButton(pinned)');}
      },
    );
  }
}
