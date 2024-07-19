import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
//import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
//import 'package:cloud_firestore/cloud_firestore.dart';
//import 'package:connectivity_plus/connectivity_plus.dart';
//import 'package:screen_keep_on/screen_keep_on.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'reminder_to_refresh.dart';
import 'schwarzes_brett.dart';
import 'herbert_progress_indicator.dart';
import 'spiele_widgets.dart';
import 'kategorie_item.dart';
import 'database.dart';
import 'search.dart';
import 'settings_item.dart';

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
  JokiSpieleapp({Key? key, required this.initDarkModeValue}) : super(key: key);
  @override
  _JokiSpieleappState createState() => _JokiSpieleappState(darkMode: initDarkModeValue);
}

class _JokiSpieleappState extends State<JokiSpieleapp> {
  bool darkMode;
  _JokiSpieleappState({required this.darkMode});
  Future<void> toggleDarkMode (bool value) async {
    setState(() {
      darkMode = value;
    });
    (await SharedPreferences.getInstance()).setBool('darkmode', value);
  }
  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Joki-Spielekartei',color: Colors.deepPurple,
      themeMode: /*darkMode == null ? ThemeMode.system :*/ (darkMode ? ThemeMode.dark : ThemeMode.light),
      theme: ThemeData(
        appBarTheme: AppBarTheme(
            toolbarTextStyle: TextTheme(titleLarge: GoogleFonts.roboto(color: Colors.white,fontWeight: FontWeight.w600,fontSize: 19)).bodyMedium,
            titleTextStyle: TextTheme(titleLarge: GoogleFonts.roboto(color: Colors.white,fontWeight: FontWeight.w600,fontSize: 19)).titleLarge),
        textTheme: GoogleFonts.robotoSlabTextTheme(),
        scaffoldBackgroundColor: Colors.teal,
        cardColor: Colors.white,//umfunktioniert zu Hintergrundefarbe der Container
        dividerColor: Colors.black,
      ),
      darkTheme: ThemeData(
        scaffoldBackgroundColor: Color.fromRGBO(53, 6, 62, 1),
        brightness: Brightness.dark,
        appBarTheme: AppBarTheme(
            centerTitle: true,
            toolbarTextStyle: TextTheme(titleLarge: GoogleFonts.roboto(color: Colors.white,fontWeight: FontWeight.w600,fontSize: 19)).bodyMedium,
            titleTextStyle: TextTheme(titleLarge: GoogleFonts.roboto(color: Colors.white,fontWeight: FontWeight.w600,fontSize: 19)).titleLarge),
        textTheme: TextTheme(
          bodyLarge: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          bodyMedium: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),//Standardtext
          bodySmall: GoogleFonts.robotoSlab(color: Colors.white),
          displayLarge: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          displayMedium: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          displaySmall: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          headlineMedium: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          headlineSmall: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          titleLarge: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          labelSmall: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          titleMedium: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          titleSmall: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          labelLarge: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
        ),
        bannerTheme: MaterialBannerThemeData(backgroundColor: Colors.deepOrange),
        dialogBackgroundColor: Colors.grey[700],//Colors.indigo[800],//Color.fromRGBO(53, 6, 62, 1),
        cardColor: Colors.black87,//umfunktioniert zu Hintergrundefarbe der Container
        dividerColor: Colors.white70,
      ),
      home: PageView(
        controller: widget._pageController,
        children: [
          PopScope(//nach links wischen
              canPop: false, // prevent back
              onPopInvoked: (_) async => widget._pageController.jumpToPage(1),
              child: Search(swipeRight)
          ),
          Spiele(toggleDarkMode: toggleDarkMode, swipeLeft: swipeLeft, swipeRight: swipeRight),
          PopScope(//nach rechts wischen
              canPop: false, // prevent back
              onPopInvoked: (_) async => widget._pageController.jumpToPage(1),
              child: SchwarzesBrett(DatabaseSpiele(),() => {widget._pageController.jumpToPage(1)}, swipeLeft, toggleDarkMode)
          ),
        ],
      ),
    );
  }
  void swipeLeft(){
    final int currentPage = widget._pageController.page?.round() ?? widget._pageController.initialPage;
    widget._pageController.jumpToPage(currentPage-1);
  }
  void swipeRight(){
    final int currentPage = widget._pageController.page?.round() ?? widget._pageController.initialPage;
    widget._pageController.jumpToPage(currentPage+1);
  }
}

class Spiele extends StatefulWidget {
  final toggleDarkMode, swipeLeft, swipeRight;
  Spiele({Key? key, this.toggleDarkMode, this.swipeLeft, this.swipeRight}) : super(key: key);
  @override
  _SpieleState createState() => _SpieleState();
}

class _SpieleState extends State<Spiele> with WidgetsBindingObserver {
  final DatabaseSpiele database = DatabaseSpiele();
  late double _heightOfGrid;
  ScrollController _startseitencontroller = ScrollController();
  final TextEditingController _controller = TextEditingController();//zum Löschen des Suchtextes benötigt
  bool editingAllowed = false;
  Spielewidgetliste? spieleWidgets;

  @override
  initState(){
    super.initState();
    checkReminder(database,context);
  }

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
              'Joki-Spieleapp',
              style: AppBarTheme.of(context).titleTextStyle),
          onPressed: () {//refresh bei Druck auf Appnamen
            FocusScope.of(context).unfocus();
            _controller.clear();
            if(spieleWidgets != null) {
              spieleWidgets!.updateSpieleliste();
              setState(() {});
            }
          }
        ),
        leading: Padding(
          padding: const EdgeInsets.only(top: 5, bottom: 5),
          child: Container(
            child: Image(image: AssetImage('assets/icon/icon.png')),
            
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
          mainAxisSize: MainAxisSize.max,mainAxisAlignment: MainAxisAlignment.spaceBetween)
        ),
        backgroundColor: Theme.of(context).brightness == Brightness.dark ? Color.fromRGBO(0x77,0x0E,0x8A,0.9)/*Colors.deepPurple*/ : Colors.deepPurpleAccent,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          editingAllowed = await database.isEditingAllowed();
          await database.syncCloud(context);
          setState(() {});
        },
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints boxConstraints) {
            bool darkmode = Theme.of(context).brightness == Brightness.dark;
            _heightOfGrid = boxConstraints.maxWidth * 0.46875 + 25; //17.75;
            _startseitencontroller.dispose();
            _startseitencontroller = ScrollController(initialScrollOffset: 1);
            if(MediaQuery.of(context).size.aspectRatio < 1){ //if (width < height) // Hochformat
              bool hochkant = true;
              spieleWidgets = Spielewidgetliste(hochkant,_heightOfGrid,_controller,_startseitencontroller,database,()=>setState((){}));
              return Scrollbar(
                child: SingleChildScrollView(
                  controller: _startseitencontroller,
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [SizedBox(child: WidgetGrid(4,darkmode), height: _heightOfGrid),
                      Container(height: 10),
                      spieleWidgets ?? const Text('Bitte lade die Seite neu, indem du oben auf "Joki-Spieleapp" tippst.'), // sollte eig. nie null sein
                      Container(height: boxConstraints.maxHeight-60)],
                  ),
                ),
              );
            }else{ //Querformat
              bool hochkant = false;
              spieleWidgets = Spielewidgetliste(hochkant,_heightOfGrid,_controller,_startseitencontroller,database,()=>setState((){}));
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Scrollbar(
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Row(
                        children: <Widget>[
                          SizedBox(child: WidgetGrid(3,darkmode),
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
                          children: [
                            Container(height: 20),
                            spieleWidgets ?? const Text('Bitte lade die Seite neu, indem du oben auf "Joki-Spieleapp" tippst.'), // sollte eig. nie null sein
                            Container(height: 20)],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }
          }
        ),
      ),
    );
  }
}

class WidgetGrid extends StatelessWidget {
  final DatabaseSpiele database = DatabaseSpiele();
  final int numberColumns;
  final bool darkmode;
  late List<Widget> gridItems;
  WidgetGrid(this.numberColumns,this.darkmode);

  Future<void> initGrid(BuildContext context) async {
    try{
      gridItems = [];
      for(String s in await database.getAlleSpielkategorien()){
        gridItems.add(Container(
          decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.elliptical(45, 30)),
              color: darkmode
                  ? Color.alphaBlend(
                  Random().nextBool() ? Colors.red.withOpacity(0.4) : Colors.orange[700]!.withOpacity(0.4),
                  Color.fromRGBO(Random().nextInt(56)+70, Random().nextInt(56)+10, Random().nextInt(56)+10, 1))
                  : Colors.orange.withOpacity(0.8)//Theme.of(context).dialogBackgroundColor,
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
