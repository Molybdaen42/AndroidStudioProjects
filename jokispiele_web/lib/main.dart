import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'querkant_swipebuttons.dart';
import 'schwarzes_brett.dart';
import 'herbert_progress_indicator.dart';
import 'kategorie_item.dart';
import 'database.dart';
import 'search.dart';
import 'settings_item.dart';
import 'spiele_widgets.dart';
import 'zeug.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  SharedPreferences shPref = await SharedPreferences.getInstance();
  runApp(JokiSpieleapp(
    initDarkModeValue: shPref.containsKey('darkmode')
        ? shPref.getBool('darkmode') ?? true
        : true,
  ));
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
      themeMode: /*darkMode == null ? ThemeMode.system :*/ (darkMode??true ? ThemeMode.dark : ThemeMode.light),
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
          WillPopScope(onWillPop: () {widget._pageController.jumpToPage(1); return Future.value(false);},child: Search(swipeRight)),//nach links wischen
          Spiele(toggleDarkMode: toggleDarkMode, swipeLeft: swipeLeft, swipeRight: swipeRight),
          WillPopScope(onWillPop: () {widget._pageController.jumpToPage(1); return Future.value(false);},child: SchwarzesBrett(DatabaseSpiele(),() => {widget._pageController.jumpToPage(1)}, swipeLeft, toggleDarkMode)),//nach rechts wischen;
        ],
      ),
    );
  }
  void swipeLeft(){
    widget._pageController.jumpToPage(widget._pageController.page.round()-1);
  }
  void swipeRight(){
    widget._pageController.jumpToPage(widget._pageController.page.round()+1);
  }
}

class Spiele extends StatefulWidget {
  final toggleDarkMode, swipeLeft, swipeRight;
  Spiele({Key key, this.toggleDarkMode, this.swipeLeft, this.swipeRight}) : super(key: key);
  @override
  _SpieleState createState() => _SpieleState();
}

class _SpieleState extends State<Spiele> with WidgetsBindingObserver {
  final DatabaseSpiele database = DatabaseSpiele();
  double _heightOfGrid;
  ScrollController _startseitencontroller = ScrollController(initialScrollOffset: 1);
  final TextEditingController _controller = TextEditingController();//zum Löschen des Suchtextes benötigt
  bool hochkant = true;
  Spielewidgetliste spieleWidgets;

  @override
  void dispose() {
    _startseitencontroller.dispose();
    _controller.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextButton(
          child: Text(
              'Joki-Spielekartei',
              style: AppBarTheme.of(context).textTheme.headline6),
          onPressed: () async {//refresh bei Druck auf Appnamen
            FocusScope.of(context).unfocus();
            _controller.clear();
            if(spieleWidgets != null) {
              spieleWidgets.updateSpieleliste();
              setState(() {});
            }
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

Alle weiteren Infos befinden sich in den FAQ auf der Einstellungsseite. 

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
              tooltip: 'Einstellungen',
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
              TextButton(child: Text(' <- Suche',style: TextStyle(color: Colors.white)), onPressed: widget.swipeLeft),
              TextButton(child: Text('Schwarzes Brett -> ',style: TextStyle(color: Colors.white)), onPressed: widget.swipeRight),],
            mainAxisSize: MainAxisSize.max,mainAxisAlignment: MainAxisAlignment.spaceBetween),
        ),
        backgroundColor: Theme.of(context).brightness == Brightness.dark ? Color.fromRGBO(0x77,0x0E,0x8A,0.8)/*Colors.deepPurple*/ : Colors.deepPurpleAccent,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await database.syncCloud(context);
          setState(() {});
        },
        child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints boxConstraints) {
              _heightOfGrid = boxConstraints.maxWidth * 0.46875 + 25; //17.75;
              _startseitencontroller.dispose();
              _startseitencontroller = ScrollController(initialScrollOffset: 1);

              if(isHandy() /*MediaQuery.of(context).size.shortestSide < 600*/){ // Handyformat
                hochkant = true;
                spieleWidgets = Spielewidgetliste(hochkant,_heightOfGrid,_controller,_startseitencontroller,database,()=>setState((){}));
                return Scrollbar(
                  child: SingleChildScrollView(
                    controller: _startseitencontroller,
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      children: [SizedBox(child: WidgetGrid(4), height: _heightOfGrid),
                        Container(height: 10),
                        spieleWidgets,
                        Container(height: boxConstraints.maxHeight-60)],
                    ),
                  ),
                );
              }else{ //größeres Format als ein Handy (z.B. wenn auf PC-Bildschirm)
                hochkant = false;
                spieleWidgets = Spielewidgetliste(hochkant,_heightOfGrid,_controller,_startseitencontroller,database,()=>setState((){}));
                return SwipeButton(
                  buttonLeft: TextButton(child: Text('<-\n\nS\nu\nc\nh\ne\n\n<-',style: TextStyle(color: Colors.white)), onPressed: widget.swipeLeft),
                  buttonRight: TextButton(child: Text('->\n\nS\nc\nh\nw\na\nr\nz\ne\ns\n \nB\nr\ne\nt\nt\n\n->',style: TextStyle(color: Colors.white)), onPressed: widget.swipeRight),
                  database: database,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Scrollbar(
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Row(
                            children: <Widget>[
                              SizedBox(child: WidgetGrid(3),
                                width: boxConstraints.maxWidth / 2 - 50,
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
                            width: boxConstraints.maxWidth / 2 - 50,
                            child: Column(
                              children: [
                                Container(height: 20),
                                spieleWidgets,
                                Container(height: 20)],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }
            },
          ),
      ),
    );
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
