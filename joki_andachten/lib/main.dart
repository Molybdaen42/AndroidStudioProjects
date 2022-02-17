import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:screen_keep_on/screen_keep_on.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ScreenKeepOn.turnOn(true); //Bildschirm bleibt an.
  runApp(MyApp(initDarkModeValue: (await SharedPreferences.getInstance()).getBool('darkmode65460654012610') ?? true));
}

class MyApp extends StatefulWidget {
  final bool initDarkModeValue;
  MyApp({Key key, this.initDarkModeValue}) : super(key: key);
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool darkMode;
  _MyAppState({this.darkMode});
  Future<void> toggleDarkMode (bool value) async {
    setState(() {
      darkMode = value;
    });
    (await SharedPreferences.getInstance()).setBool('darkmode65460654012610', value);
  }
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Joki-Andachten',color: Colors.deepPurple,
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
        appBarTheme: AppBarTheme(textTheme: TextTheme(headline6: GoogleFonts.roboto(color: Colors.white,fontWeight: FontWeight.w600,fontSize: 19))),
        textTheme: TextTheme(
          bodyText1: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8)),
          bodyText2: GoogleFonts.robotoSlab(color: Color.fromRGBO(255, 255, 255, 0.8),fontWeight: FontWeight.w300),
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
        bannerTheme: MaterialBannerThemeData(backgroundColor: Colors.deepOrange),
        buttonColor: Colors.black,//Colors.indigo[800],//Color.fromRGBO(53, 6, 62, 1),
        cardColor: Colors.black87,//umfunktioniert zu Hintergrundefarbe der Container
        dividerColor: Colors.white70,
      ),
      home: MyHomePage(),
    );
  }
}


class MyHomePage extends StatefulWidget {
  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() async {
    await AudioElement('https://open.spotify.com/show/7zGUOPqlzLqiBhcfN4gGAA').play();
    setState(() {
      // This call to setState tells the Flutter framework that something has
      // changed in this State, which causes it to rerun the build method below
      // so that the display can reflect the updated values. If we changed
      // _counter without calling setState(), then the build method would not be
      // called again, and so nothing would appear to happen.
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Joki-Andachtskatalog'),
      ),
      body: Center(
        child: Column(
          // Column is also a layout widget. It takes a list of children and
          // arranges them vertically. By default, it sizes itself to fit its
          // children horizontally, and tries to be as tall as its parent.
          //
          // Invoke "debug painting" (press "p" in the console, choose the
          // "Toggle Debug Paint" action from the Flutter Inspector in Android
          // Studio, or the "Toggle Debug Paint" command in Visual Studio Code)
          // to see the wireframe for each widget.
          //
          // Column has various properties to control how it sizes itself and
          // how it positions its children. Here we use mainAxisAlignment to
          // center the children vertically; the main axis here is the vertical
          // axis because Columns are vertical (the cross axis would be
          // horizontal).
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              'You have pushed the button this many times:',
            ),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headline4,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: Icon(Icons.add),
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}
