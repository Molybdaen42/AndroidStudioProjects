import 'dart:async';
import 'dart:html' as darthtml;
import 'dart:io';
import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jokispieleapp/schwarzes_brett.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'herbert_progress_indicator.dart';
import 'kategorie_item.dart';
import 'spiel_item.dart';
import 'database.dart';
import 'search.dart';
import 'add.dart';
import 'settings_item.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(JokiSpieleapp(initDarkModeValue: (await SharedPreferences.getInstance()).getBool('darkmode') ?? true,));
}

class JokiSpieleapp extends StatefulWidget {
  final bool initDarkModeValue;
  final PageController _pageController = PageController(initialPage: 1);
  JokiSpieleapp({Key key, this.initDarkModeValue}) : super(key: key);
  @override
  _JokiSpieleappState createState() => _JokiSpieleappState(darkMode: initDarkModeValue);
}

class _JokiSpieleappState extends State<JokiSpieleapp> {
  bool darkMode;
  _JokiSpieleappState({this.darkMode});
  Future<void> toggleDarkMode (bool value) async {
    setState(() {
      darkMode = value;
    });
    (await SharedPreferences.getInstance()).setBool('darkmode', value);
  }
  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Joki-Spiele',color: Colors.deepPurple,
      themeMode: darkMode == null ? ThemeMode.system : (darkMode ? ThemeMode.dark : ThemeMode.light),
      theme: ThemeData(
        appBarTheme: AppBarTheme(textTheme: TextTheme(headline6: GoogleFonts.roboto(color: Colors.white,fontWeight: FontWeight.w600,fontSize: 19))),
        textTheme: GoogleFonts.robotoSlabTextTheme(),
        scaffoldBackgroundColor: Colors.teal,
        cardColor: Colors.white,//umfunktioniert zu Hintergrundefarbe der Container
        dividerColor: Colors.black,
      ),
      darkTheme: ThemeData(
        scaffoldBackgroundColor: Color.fromRGBO(53, 6, 62, 1),
        brightness: Brightness.dark,
        appBarTheme: AppBarTheme(centerTitle: true,textTheme: TextTheme(headline6: GoogleFonts.roboto(color: Colors.white,fontWeight: FontWeight.w600,fontSize: 19))),
        textTheme: TextTheme(
          bodyText1: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          bodyText2: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),//Standardtext
          caption: GoogleFonts.robotoSlab(color: Colors.white),
          headline1: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          headline2: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          headline3: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          headline4: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          headline5: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          headline6: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          overline: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          subtitle1: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          subtitle2: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          button: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
        ),
        snackBarTheme: SnackBarThemeData(backgroundColor: Colors.black87, actionTextColor: Colors.white70, contentTextStyle: TextStyle(color: Colors.white70)),
        bannerTheme: MaterialBannerThemeData(backgroundColor: Colors.deepOrange),
        buttonColor: Colors.grey[700].withOpacity(0.4),//Colors.indigo[800],//Color.fromRGBO(53, 6, 62, 1),
        cardColor: Colors.black87,//umfunktioniert zu Hintergrundefarbe der Container
        dividerColor: Colors.white70,
      ),
      home: PageView(
        controller: widget._pageController,
        children: [
          WillPopScope(onWillPop: () {widget._pageController.jumpToPage(1); return Future.value(false);},child: Search(wipeRight)),//nach links wischen
          Spiele(toggleDarkMode: toggleDarkMode, wipeLeft: wipeLeft, wipeRight: wipeRight),
          WillPopScope(onWillPop: () {widget._pageController.jumpToPage(1); return Future.value(false);},child: SchwarzesBrett(DatabaseSpiele(),() => {widget._pageController.jumpToPage(1)}, wipeLeft)),//nach rechts wischen;
        ],
      ),
    );
  }
  void wipeLeft(){
    widget._pageController.jumpToPage(widget._pageController.page.round()-1);
  }
  void wipeRight(){
    widget._pageController.jumpToPage(widget._pageController.page.round()+1);
  }
}

class Spiele extends StatefulWidget {
  final toggleDarkMode, wipeLeft, wipeRight;
  Spiele({Key key, this.toggleDarkMode, this.wipeLeft, this.wipeRight}) : super(key: key);
  @override
  _SpieleState createState() => _SpieleState();
}

class _SpieleState extends State<Spiele> with WidgetsBindingObserver {
  final DatabaseSpiele database = DatabaseSpiele();
  List<String> spieleliste;
  List<Widget> _listItems;
  double _heightOfGrid;
  final ScrollController _startseitencontroller = ScrollController(initialScrollOffset: 1);
  final TextEditingController _controller = TextEditingController();//zum Löschen des Suchtextes benötigt
  bool editingAllowed = false;
  bool hochkant = true;

  Future<void> connectToFirebase() async{
    try {
      if(FirebaseAuth.instance.currentUser == null || !FirebaseAuth.instance.currentUser.isAnonymous) {//d.h. beim Starten der App
        /*//Frage nach Dark Mode
        showDialog(
            context: context,
            builder: (BuildContext context) => AlertDialog(
              title: const Text('Dark Mode'),
              content: const Text(
                  'Willst Du den Dark Mode verwenden?\nDie Einstellung kann jederzeit geändert werden.'),
              actions: [
                FlatButton(
                  child: Text('JA', style: TextStyle(
                      fontSize: 15, color: Colors.green[900])),
                  onPressed: () {
                    widget.initDarkMode(true);
                    Navigator.pop(context);
                  },
                ),
                FlatButton(
                  child: const Text('NEIN', style: TextStyle(
                      fontSize: 15, color: Colors.lightGreen)),
                  onPressed: () {
                    widget.initDarkMode(false);
                    Navigator.pop(context);
                  },
                ),
              ],
            )
        );*/

        FirebaseFirestore.instance.settings = Settings(persistenceEnabled: true,cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED);//Einstellungen in Firebase für den (Offline-)Cache
        await FirebaseAuth.instance.signInAnonymously();
        await database.syncCloud(context); //await nutzt vllt. nichts. Es wartet nur auf den erfolgreichen Bau des AlertDialogs, aber nicht auf die fertige Synchronisierung
        if ((await database.getAlleNamen() ?? []).isNotEmpty)
          await updateSpieleliste();
        else {
          _listItems = [
            ListTile(title: SelectableText(
                'Ziehen, um die Spiele zu laden.\nWenn das nicht hilft, kannst Du dich gerne an Joachim wenden (joachim_roscher@gmx.de) ...'))
          ];
        }
        //await ScreenKeepOn.turnOn(true); //Bildschirm bleibt an. Wegen web ausgeklammert
      }else if (spieleliste == null)
        await updateSpieleliste();

      editingAllowed = await database.isEditingAllowed() ?? editingAllowed;
      database.setRefreshHomepage(updateSpieleliste);
    }catch(err){
      database.sendError(err.toString()+'\n in main > connectToFirebase()');
    }
  }

  Future<void> updateSpieleliste() async {
    try{
      spieleliste = [];
      Map<String,bool> geliked = {};
      for(String key in await database.getAlleNamen() ?? [])
        if(key.toUpperCase().contains((_controller.text ?? '').toUpperCase().trim())) {
          spieleliste.add(key);
          geliked.addAll({key: await database.geliked(key)});
        }

      spieleliste.sort((a, b) {
        final bool aBeginsWithSearchedText = a.toUpperCase().startsWith((_controller.text ?? '').toUpperCase().trim());
        final bool bBeginsWithSearchedText = b.toUpperCase().startsWith((_controller.text ?? '').toUpperCase().trim());
        if (geliked[a] && !geliked[b])
          return -1;
        if (!geliked[a] && geliked[b])
          return 1;
        if (aBeginsWithSearchedText && !bBeginsWithSearchedText)
          return -1;
        if (!aBeginsWithSearchedText && bBeginsWithSearchedText)
          return 1;
        return a.toUpperCase().compareTo(b.toUpperCase());
      });
      //if(mounted)
      setState(() {});
    }catch(err){database.sendError(err.toString()+'\n in main > updateSpieleliste()');}
  }

  @override
  void dispose() {
    _startseitencontroller.dispose();
    _controller.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    try{
      _listItems = [];
      if ((spieleliste ?? []).isNotEmpty) {
        for (String key in spieleliste) {
          _listItems.add(SpielItem(database, key, true));
        }
      }else
        _listItems.add(ListTile(title: Text(
            'Ein Spiel mit diesem Namen existiert noch nicht in dieser Kartei.\n'
                'Bitte füge es hinzu, wenn du Zeit, Lust und/oder Angst vor einer erneuten Erinnerungskampagne von Elias hast.')));
    }catch(err){database.sendError(err.toString()+'\n in main > build() > Anfang');}

    return Scaffold(
      appBar: AppBar(
        title: TextButton(
          child: Text(
              'Joki-Spielekartei',
              style: AppBarTheme.of(context).textTheme.headline6),
          onPressed: () async {//refresh bei Druck auf Appnamen
            FocusScope.of(context).unfocus();
            _controller.clear();
            await updateSpieleliste();
          }
        ),
        //Willkommensnachricht
        leading: Container(
          decoration: BoxDecoration(
            color: Colors.lightBlueAccent.withOpacity(0.2),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white54,width: 1),
          ),
          child: TextButton(
            child: Text('?',style: Theme.of(context).textTheme.bodyText2.copyWith(fontSize: 20)),
            onPressed: () async {
              try{
                showDialog<void>(
                    context: context,
                    builder: (BuildContext context) =>
                        AlertDialog(
                            scrollable: true,
                            title: Text('WILLKOMMEN in der JOKI-SPIELEKARTEI!!!'),
                            content: Text(
'''Ich bitte um ein wenig Aufmerksamkeit.

Wenn man nach links wischt, kann man nach Spielen suchen.
Und auf der rechten Seite findest Du das schwarze Brett der Joki-Teamerschaft!

Der Dark Mode ist voreingestellt. In den Einstellungen kannst Du ihn ausstellen, wenn Du lieber auf der hellen Seite des Lebens lebst.

Alle weiteren Infos befinden sich im FAQ auf der Einstellungsseite. 

Psst: Es gibt ein kleines schweinisches Easter-Egg... ;-)'''
                            ),
                            actions: <Widget>[
                              TextButton(
                                  child: Text('verstanden',style: TextStyle(color: Colors.green)),
                                  onPressed: () {
                                    Navigator.pop(context);
                                  })]));
              }catch(err){database.sendError(err.toString()+'\n in main > Scaffold > AppBar: schwarzes Brett');}
            },
          ),
        ),
        actions: <Widget>[
          IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                try{
                  FocusScope.of(context).unfocus();
                  Navigator.push<Widget>(
                      context,
                      MaterialPageRoute<Widget>(
                          builder: (BuildContext context) =>
                              SettingsItem(database,widget.toggleDarkMode,)));
                }catch(err){database.sendError(err.toString()+'\n in main > Scaffold > AppBar: settings');}
              }
          ),
        ],
        bottom: PreferredSize(preferredSize: Size.fromHeight(30),child: Row(
            children: [
              TextButton(child: Text(' <- Suche',style: TextStyle(color: Colors.white)), onPressed: widget.wipeLeft),
              TextButton(child: Text('Schwarzes Brett -> ',style: TextStyle(color: Colors.white)), onPressed: widget.wipeRight),],
            mainAxisSize: MainAxisSize.max,mainAxisAlignment: MainAxisAlignment.spaceBetween)
        ),
        backgroundColor: Theme.of(context).brightness == Brightness.dark ? Colors.deepPurple : Colors.deepPurpleAccent,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          editingAllowed = await database.isEditingAllowed() ?? editingAllowed;
          await database.syncCloud(context);
        },
        child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints boxConstraints) {
              if(boxConstraints.maxHeight >= boxConstraints.maxWidth){ //Hochformat
                hochkant = true;
                _heightOfGrid = boxConstraints.maxWidth * 0.46875 + 25; //17.75;
                return Scrollbar(
                  child: SingleChildScrollView(
                    controller: _startseitencontroller,
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      children: <Widget>[SizedBox(child: WidgetGrid(4), height: _heightOfGrid), Container(height: 10)] +
                        widgetListe(editingAllowed) +
                        [Container(height: 500)],
                    ),
                  ),
                );
              }else{ //Querformat (d.h. wenn auf PC-Bildschirm)
                hochkant = false;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Scrollbar(
                      child: SingleChildScrollView(
                        controller: _startseitencontroller,
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Row(
                          children: <Widget>[
                            SizedBox(child: WidgetGrid(3),
                              width: boxConstraints.maxWidth / 2,
                              height: boxConstraints.maxHeight,),
                          ],
                        ),
                      ),
                    ),
                    Scrollbar(
                      child: SingleChildScrollView(
                        controller: _startseitencontroller,
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: SizedBox(
                          width: boxConstraints.maxWidth / 2,
                          child: Column(
                            children:
                              <Widget>[Container(height: 20)]
                              + widgetListe(editingAllowed)
                              + <Widget>[Container(height: 20)],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }
            },
          ),
      ),
    );
  }

  List<Widget> widgetListe(bool editingAllowed) {
    return [
        //Suchtextfeld
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextFormField(
            controller: _controller,
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              fillColor: Theme.of(context).brightness == Brightness.dark ? Colors.transparent : Colors.white54,//new Color.fromRGBO(0, 0, 1, 240),
              filled: true,
              labelText: 'schnelle Suche 🔍',
              suffixIcon: IconButton( //zum Löschen des Suchtextes
                onPressed: () {
                  //FocusScope.of(this.context).unfocus();
                  _controller.clear();
                  updateSpieleliste().then((value) => {if (hochkant ?? true) _startseitencontroller.jumpTo(1)});
                },
                icon: Icon(Icons.clear),
              ),
            ),
            keyboardType: TextInputType.text,
            onChanged: (String value) {
              updateSpieleliste().then((value) => {if (hochkant ?? true) _startseitencontroller.jumpTo(_heightOfGrid)});
            },
            onFieldSubmitted: (String value) => {if (hochkant ?? true) _startseitencontroller.jumpTo(1)},
            onTap: () => {if (hochkant ?? true) _startseitencontroller.jumpTo(_heightOfGrid)},
          ),
        ),
        if(editingAllowed)
          Container(//neues Spiel hinzufügen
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
                  color: Theme.of(context).textTheme.bodyText2.color,
                ),
              ),
              onTap: () {
                try{
                  FocusScope.of(context).unfocus();
                  Navigator.push<Widget>(
                      context,
                      MaterialPageRoute<Widget>(
                          builder: (BuildContext context) =>
                              AddSpiel(database)));
                }catch(err){database.sendError(err.toString()+'\n in main > widgetListe() > AddSpiel()');}
              },
            ),
          ),
        FutureBuilder(
          future: connectToFirebase(),
          builder: (BuildContext context, AsyncSnapshot snapshot){
            if(snapshot.connectionState == ConnectionState.waiting)
              return Center(child: HerbertCircularProgressIndicator());
            else {
              try{
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(children: _listItems),
                );
              }catch(err){
                database.sendError(err.toString()+'\n in main > widgetListe()');
                return Text('ERROR: '+err.toString());
              }
            }
          },
        ),
      ];//,
    //);
  }
}

class WidgetGrid extends StatelessWidget {
  final DatabaseSpiele database = DatabaseSpiele();
  final int numberColumns;
  List<Widget> gridItems;
  WidgetGrid(this.numberColumns);

  Future<void> initGrid(BuildContext context) async {
    try{
    gridItems = [];
    for(String s in (await database.getAlleSpielkategorien() ?? ['Unbekannter Fehler'])){
      gridItems.add(Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.all(Radius.elliptical(45, 30)),
            color: Theme.of(context).brightness == Brightness.dark
                ? Color.alphaBlend(
                Random().nextBool() ? Colors.red.withOpacity(0.4) : Colors.orange[700].withOpacity(0.4),
                Color.fromRGBO(Random().nextInt(56)+70, Random().nextInt(56)+10, Random().nextInt(56)+10, 1))
                : Colors.orange.withOpacity(0.8)//Theme.of(context).buttonColor,
        ),
        child: KategorieItem(database,s),
      ));
    }
    }catch(err){
      database.sendError(err.toString() + '\n in main > WidgetGrid() > initGrid()');
    }
  }
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: initGrid(context),
      builder: (BuildContext context, AsyncSnapshot snapshot){
        if(snapshot.connectionState == ConnectionState.waiting)
          return Center(child: HerbertCircularProgressIndicator());
        else
          try{
            return Container(
              decoration: BoxDecoration(
                  image: DecorationImage(image: AssetImage('assets/joki.jpg'),fit: BoxFit.cover,repeat: ImageRepeat.repeat),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: GridView.count(
                physics: gridItems.length <= 12 && numberColumns == 4 ? const NeverScrollableScrollPhysics() : const AlwaysScrollableScrollPhysics(),
                //padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                crossAxisCount: numberColumns, crossAxisSpacing: 6.0, mainAxisSpacing: 8.0, childAspectRatio: 1.6,
                children: gridItems,
              ),
            );
          }catch(err){
            database.sendError(err.toString()+'\n in main > WidgetGrid() > build() > FutureBuilder()');
            return Text('ERROR: '+err.toString());
          }
      },
    );
  }
}
