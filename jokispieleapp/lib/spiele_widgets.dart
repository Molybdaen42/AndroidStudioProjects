import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'database.dart';
import 'spiel_item.dart';
import 'add.dart';
import 'herbert_progress_indicator.dart';


class Spielewidgetliste extends StatefulWidget {
  final bool hochkant;
  final double _heightOfGrid;
  List<String>? spieleliste;
  late List<Widget> _listItems;
  final TextEditingController _controller;
  final ScrollController _startseitencontroller;
  final DatabaseSpiele database;
  Function? callbackRefreshState;
  final Function? reloadStartseite;
  Spielewidgetliste(this.hochkant, this._heightOfGrid, this._controller, this._startseitencontroller, this.database, this.reloadStartseite);

  Future<void> connectToFirebase(BuildContext context) async{
    try {
      if(FirebaseAuth.instance.currentUser == null || !FirebaseAuth.instance.currentUser!.isAnonymous) {//d.h. beim Starten der App
        FirebaseFirestore.instance.settings = Settings(persistenceEnabled: true,cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED);//Einstellungen in Firebase für den (Offline-)Cache
        await FirebaseAuth.instance.signInAnonymously();
        await database.syncCloud(context); //await nutzt vllt. nichts. Es wartet nur auf den erfolgreichen Bau des AlertDialogs, aber nicht auf die fertige Synchronisierung
        if ((await database.getAlleNamen()).isNotEmpty) {
          await updateSpieleliste();
          if (reloadStartseite != null)
            reloadStartseite!();
        } else {
          _listItems = [
            ListTile(title: SelectableText(
                'Ziehen, um die Spiele zu laden.\nWenn das nicht hilft, kannst Du dich gerne an Joachim wenden (joachim.roscher@johannes-kirchengemeinde.de) ...'))
          ];
        }
        //await ScreenKeepOn.turnOn(true); //Bildschirm bleibt an.
      }else if (spieleliste == null)
        await updateSpieleliste();

      database.setRefreshHomepage(refreshHomepage);
    }catch(err){
      database.sendError(err.toString()+'\n in main > Spielewidgetliste() > connectToFirebase()');
    }
  }

  Future<void> refreshHomepage() async {
    await updateSpieleliste();
    if(callbackRefreshState != null)
      callbackRefreshState!();
  }

  Future<void> updateSpieleliste() async {
    try{
      spieleliste = [];
      Map<String,bool> geliked = {};
      for(String key in await database.getAlleNamen())
        if(key.toUpperCase().contains((_controller.text).toUpperCase().trim())) {
          spieleliste!.add(key);
          geliked.addAll({key: await database.isPinned(key)});
        }

      spieleliste!.sort((a, b) {
        final bool aBeginsWithSearchedText = a.toUpperCase().startsWith((_controller.text).toUpperCase().trim());
        final bool bBeginsWithSearchedText = b.toUpperCase().startsWith((_controller.text).toUpperCase().trim());
        if (geliked[a]! && !geliked[b]!)
          return -1;
        if (!geliked[a]! && geliked[b]!)
          return 1;
        if (aBeginsWithSearchedText && !bBeginsWithSearchedText)
          return -1;
        if (!aBeginsWithSearchedText && bBeginsWithSearchedText)
          return 1;
        return a.toUpperCase().compareTo(b.toUpperCase());
      });

      _listItems = [];
      if (spieleliste!.isNotEmpty) {
        //zeige nur die "alten" Spiele an
        for (String value in database.getNeueNamen()) {
          spieleliste!.remove(value);
        }
        //kreiere eine Widget-Liste aus der String-Liste
        for (String key in spieleliste!) {
          _listItems.add(SpielItem(database, key, true));
        }
      }else
        _listItems.add(ListTile(title: Text(
            'Ein Spiel mit diesem Namen existiert noch nicht in dieser Kartei.\n'
                'Bitte füge es hinzu, wenn du Zeit, Lust und/oder Angst vor einer erneuten Erinnerungskampagne von Elias hast.')));

      //if(mounted)
      //setState(() {});
    }catch(err){database.sendError(err.toString()+'\n in main > Spielewidgetliste() > updateSpieleliste()');}
  }

  @override
  _SpielewidgetlisteState createState() => _SpielewidgetlisteState();
}

class _SpielewidgetlisteState extends State<Spielewidgetliste> {
  void refreshState() {
    setState(() {});
  }
  @override
  Widget build(BuildContext context) {
    widget.callbackRefreshState = this.refreshState;
    late bool editingAllowed;
    return LayoutBuilder(
      builder: (context,boxConstraints) {
        return Column(
          children: [
            //Suchtextfeld
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: boxConstraints.maxWidth-2*80, // Die 2*80 Pixel sind für den Shuffle- und den Sort-Button hierhinter reserviert
                    child: TextFormField(
                      controller: widget._controller,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        fillColor: Theme.of(context).brightness == Brightness.dark ? Colors.transparent : Colors.white54,//new Color.fromRGBO(0, 0, 1, 240),
                        filled: true,
                        labelText: 'schnelle Suche 🔍',
                        suffixIcon: IconButton( //zum Löschen des Suchtextes
                          tooltip: 'Löscht den Suchtext',
                          icon: Icon(Icons.clear),
                          onPressed: () async {
                            FocusScope.of(this.context).unfocus();
                            widget._controller.clear();
                            await widget.updateSpieleliste().then((value) => {if (widget.hochkant) widget._startseitencontroller.jumpTo(1)});
                          },
                        ),
                      ),
                      keyboardType: TextInputType.text,
                      onChanged: (String value) async {
                        await widget.updateSpieleliste().then((value) => {if (widget.hochkant) widget._startseitencontroller.jumpTo(widget._heightOfGrid)});
                        setState(() {});
                      },
                      onFieldSubmitted: (String value) => {if (widget.hochkant) widget._startseitencontroller.jumpTo(1)},
                      onTap: () => {if (widget.hochkant) widget._startseitencontroller.jumpTo(widget._heightOfGrid)},
                    ),
                  ),

                  Container(width: 10,),

                  // Randomisiere die Spieleliste
                  IconButton(
                    tooltip: 'Zufällige Reihenfolge',
                    icon: Icon(Icons.wifi_protected_setup),
                    onPressed: () {
                      widget._listItems.shuffle();
                      setState(() {});
                    },
                  ),

                  Container(width: 10,),

                  // Randomisiere die Spieleliste
                  IconButton(
                    tooltip: 'Lexikalisch sortieren',
                    icon: Icon(Icons.abc),
                    onPressed: () {
                      widget.updateSpieleliste();
                      setState(() {});
                    },
                  ),
                ],
              ),
            ),
            FutureBuilder(
              future: () async {editingAllowed = await widget.database.isEditingAllowed();}(),
              builder: (BuildContext context, AsyncSnapshot snapshot){
                if(snapshot.connectionState == ConnectionState.waiting)
                  return Container();
                if(editingAllowed)
                  return Container(//neues Spiel hinzufügen
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      border: Border.all(color: Theme.of(context).scaffoldBackgroundColor,width: 2),
                    ),
                    child: ListTile(
                      tileColor: Theme.of(context).brightness == Brightness.dark ? Colors.brown[900] : Theme.of(context).cardColor,
                      trailing: Container(
                          child: Icon(Icons.add, color: Colors.grey,size: 30),
                          constraints: const BoxConstraints(minWidth: kMinInteractiveDimension, minHeight: kMinInteractiveDimension)),
                      title: Text('neues Spiel',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).textTheme.bodySmall?.color, //deckendes Weiss dank caption anstelle von bodyText2
                        ),
                      ),
                      onTap: () {
                        try{
                          FocusScope.of(context).unfocus();
                          Navigator.push<Widget>(
                              context,
                              MaterialPageRoute<Widget>(
                                  builder: (BuildContext context) =>
                                      AddSpiel(widget.database)));
                        }catch(err){widget.database.sendError(err.toString()+'\n in main > Spielewidgetliste() > AddSpiel');}
                      },
                    ),
                  );
                return Container();
              },
            ),
            FutureBuilder(
              future: widget.connectToFirebase(context),
              builder: (BuildContext context, AsyncSnapshot snapshot){
                if(snapshot.connectionState == ConnectionState.waiting)
                  return Center(child: HerbertCircularProgressIndicator());
                else {
                  try{
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(children: widget._listItems),
                    );
                  }catch(err){
                    widget.database.sendError(err.toString()+'\n in main > Spielewidgetliste()');
                    return Text('ERROR: '+err.toString());
                  }
                }
              },
            ),
          ],
        );
      }
    );
  }
}