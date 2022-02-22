import 'dart:math';
import 'package:flutter/material.dart';
import 'package:jokispieleapp/widget_mit_eigenem_state.dart';
import 'number_picker.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'link.dart';
import 'herbert_easteregg.dart';
import 'reminder_to_refresh.dart';
import 'database.dart';

class SettingsItem extends StatefulWidget {
  final DatabaseSpiele database;
  final toggleDarkMode;
  SettingsItem(this.database, this.toggleDarkMode);
  @override
  _SettingsItemState createState() => _SettingsItemState();
}

class _SettingsItemState extends State<SettingsItem> {
  double _schriftgroesse = 0;
  double _zeilenabstand = 0;
  List<dynamic> callback_setState = []; //setState in den Widgets, in denen sich die Schriftgröße oder der Zeilenabstand ändert

  //String _theme = 'Hell';
  //List<String> _themeauswahl = ['Hell','Dunkel'];
  Future<void> initPrefs() async {
    if(_schriftgroesse == 0)//nur beim ersten Mal
      _schriftgroesse = await widget.database.getSchriftgroesse() ?? 17;
    if(_zeilenabstand == 0)//nur beim ersten Mal
      _zeilenabstand = await widget.database.getZeilenabstand() ?? 1.5;
  }

  @override
  Widget build(BuildContext context) {
    try{
      return Scaffold(
        appBar: AppBar(
          title: const Text('Einstellungen'),
        ),
        body: FutureBuilder(
          future: initPrefs(),
          builder: (BuildContext context, AsyncSnapshot snapshot){
            try {
              bool isEditingAllowed = false;
              if (snapshot.connectionState == ConnectionState.waiting)
                return Center(child: CircularProgressIndicator());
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
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                            //color: Theme.of(context).cardColor,//Colors.transparent,
                            child: Column(
                              children: [
                                Container(//Button für Dark Mode
                                  color: Theme.of(context).buttonColor,
                                  width: 220,
                                  child: SwitchListTile(
                                    title: Text('Darkmode:',
                                        style: TextStyle(
                                          fontSize: 17,
                                          color: Theme.of(context).textTheme.bodyText2.color,
                                        )),
                                    value: Theme.of(context).brightness == Brightness.dark,
                                    onChanged: (bool value) => widget.toggleDarkMode(value),
                                  ),
                                ),
                                //const Divider(color: Colors.black, height: 40, thickness: 2, indent: 20, endIndent: 0),
                                //Builder(//DarkTheme
                                //    builder: (BuildContext context) {
                                //      return ListTile(
                                //        title: const Text('Design: ', style: TextStyle(fontSize: 17)),
                                //        trailing: DropdownButton<String>(
                                //          value: _theme,
                                //          icon: Icon(Icons.arrow_drop_down),
                                //          items: _themeauswahl.map<DropdownMenuItem<String>>((String s) {
                                //            return DropdownMenuItem<String>(
                                //              value: s,
                                //              child: Text(s),
                                //            );
                                //          }).toList(),
                                //          onChanged: (String value) {
                                //            setState(() {
                                //              _theme = value;
                                //            });
                                //          },
                                //        ),
                                //      );
                                //    }
                                //),
                                const Divider(
                                    height: 40,
                                    thickness: 2),
                                ReminderSwitch(widget.database),
                                const Divider(
                                    height: 40,
                                    thickness: 2),
                                NumberPicker(widget.database,
                                  //style: ElevatedButton.styleFrom(primary: Theme.of(context).buttonColor, onPrimary: Theme.of(context).textTheme.button.color),
                                  value: _schriftgroesse.round().toDouble(),
                                  min: 10,
                                  max: 25,
                                  stepsize: 1,
                                  integer: true,
                                  text: 'Schriftgröße: ',
                                  onChanged: (double value) {
                                    if(value != null){
                                      widget.database.setSchriftgroesse(value); // Verändert die Schriftgröße
                                      for (var callback in callback_setState) { // setState in den Widgets auf dieser Seite, die zu aktualisieren sind
                                        try {
                                          callback();
                                        } catch (err) {/*egal*/}
                                      }
                                    }
                                  },
                                ),
                                NumberPicker(widget.database,
                                  //style: ElevatedButton.styleFrom(primary: Theme.of(context).buttonColor, onPrimary: Theme.of(context).textTheme.button.color),
                                  value: _zeilenabstand,
                                  min: 1,
                                  max: 3,
                                  stepsize: 0.1,
                                  integer: false,
                                  text: 'Zeilenabstand: ',
                                  onChanged: (double value) {
                                    if(value != null){
                                        widget.database.setZeilenabstand(value); // Verändert die Schriftgröße
                                        for (var callback in callback_setState) { // setState in den Widgets auf dieser Seite, die zu aktualisieren sind
                                          try {
                                            callback();
                                          } catch (err) {/*egal*/}
                                        }
                                      }
                                    },
                                ),
                                const Divider(
                                    height: 40,
                                    thickness: 2),
                                /*EditSwitch(widget.database), //ToDo: wieder entkommentieren
                                const Divider(
                                    height: 40,
                                    thickness: 2),*/
                                /*ScreenKeepOnSwitch(widget.database),
                                const Divider(
                                    height: 40,
                                    thickness: 2),*/
                                FehlerSwitch(widget.database),
                                const Divider(
                                    height: 40,
                                    thickness: 2),
                                HiddenText(_schriftgroesse, _zeilenabstand,'FAQ - Tipps & Tricks',getFAQText,callback_setState:callback_setState, database: widget.database,),
                                const Divider(
                                    height: 40,
                                    thickness: 2),
                                HiddenText(_schriftgroesse, _zeilenabstand,'Changelog',getChangelogText,callback_setState:callback_setState, database: widget.database,),
                                /*const Divider(
                                    height: 40,
                                    thickness: 2),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(primary: Theme.of(context).buttonColor, onPrimary: Theme.of(context).textTheme.button.color),
                                  child: const Text('Lizenzen', style: TextStyle(fontSize: 17)),
                                  onPressed: () => showLicensePage(context: context, applicationIcon: const Image(image: const AssetImage("assets/icon/icon.png"),width: 30,height: 30),applicationLegalese: 'Willst Du wirklich das alles lesen? Viel Spaß dabei...'),
                                ),*/ //ToDo: wenn veröffentlichen, dann mit reinnehmen (?)
                                const Divider(
                                    height: 40,
                                    thickness: 2),
                                WidgetMitEigenemState(
                                  child: () async =>
                                    SelectableText('Made by Joachim Roscher',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: await widget.database.getSchriftgroesse(), height: await widget.database.getZeilenabstand())),
                                  callback_setState: callback_setState,
                                ),
                                Link(url:'mailto:joachim.roscher@johannes-kirchengemeinde.de', text:'joachim.roscher@johannes-kirchengemeinde.de', database:widget.database),
                                WidgetMitEigenemState(
                                  child: () async =>
                                    SelectableText('unter der Verwendung der Spieleliste der Joki-Teamerschaft.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: await widget.database.getSchriftgroesse(),height: await widget.database.getZeilenabstand())),
                                  callback_setState: callback_setState,
                                ),
                                FutureBuilder(
                                  future: widget.database.isEditingAllowed().then((value) => isEditingAllowed = value),
                                  builder: (BuildContext context, AsyncSnapshot snapshot){
                                    if(snapshot.connectionState == ConnectionState.waiting)
                                      return Container();
                                    else
                                      return isEditingAllowed
                                        ? Column(children: [
                                            const Divider(
                                                height: 40,
                                                thickness: 2),
                                            Link(url:'https://johannes-kirchengemeinde.de', database:widget.database),
                                          ])
                                        : Container();
                                  },
                                ),
                                Random().nextInt(10) == 0 //Easteregg
                                    ? Random().nextInt(2) == 0
                                    ? Column(children: [
                                  const Text('\n\n'),
                                  ListTile(leading: TextButton(child: Image(
                                      image: AssetImage('assets/Herbert.jpg')),
                                      onPressed: () =>
                                          Herbert(widget.database).herbert(context)))
                                ])
                                    : Column(children: [
                                  const Text('\n\n'),
                                  ListTile(trailing: TextButton(child: Image(
                                      image: AssetImage('assets/Herbert.jpg')),
                                      onPressed: () =>
                                          Herbert(widget.database).herbert(context)))
                                ])
                                    : Container(),
                              ],
                            ),
                          ),
                          Container( //grüne Linie am unteren Rand
                            padding: const EdgeInsets.only(bottom: 10),
                            color: Theme.of(context).scaffoldBackgroundColor,
                          ),
                        ],
                      ),
                    ),
                  ), //ScrollBar
                );
            }catch(err){
              widget.database.sendError(err.toString()+'\n in settings_item > build() > FutureBuilder()');
              return Container();
            }
          }
        ),
      );
    }catch(err){
      widget.database.sendError(err.toString()+'\n in settings_item > build()');
      return Container();
    }
  }
}



///Switch zum Beweisen, dass man Teamer der Joki ist
class EditSwitch extends StatefulWidget {
  final DatabaseSpiele database;
  bool _editingAllowed;
  EditSwitch(this.database);
  @override
  _EditSwitchState createState() => _EditSwitchState();
}

class _EditSwitchState extends State<EditSwitch> {
  Future<void> initData() async {
    if(widget._editingAllowed == null)
      widget._editingAllowed = await widget.database.isEditingAllowed() ?? false;
  }

  Future<void> check(String value) async {
      Navigator.pop(context);
      if (await Connectivity()
          .checkConnectivity() !=
          ConnectivityResult.none) {
        if (await widget.database.checkEditPassword(value)) {
          await widget.database.setEditingAllowed(true);
          await widget.database.refreshHome();
          setState(() {
            widget._editingAllowed = true;
          });
        } else {
          showDialog<void>(
              context: context,
              builder: (
                  BuildContext context) =>
                  AlertDialog(
                      content: Text(
                          'Leider falsch. Versuche es erneut.')));
        }
      } else {
        showDialog<void>(context: context,
            builder: (
                BuildContext context) =>
                AlertDialog(content: Text(
                    'Verbinde dich bitte mit dem Internet und versuche es dann erneut.')));
      }
  }

  @override
  Widget build(BuildContext context) {
    try{
      return FutureBuilder(
          future: initData(),
          builder: (context, snapshot) {
            if(snapshot.connectionState == ConnectionState.waiting)
              return Center(child: CircularProgressIndicator(),heightFactor: 1.55);
            else {
              try{
                return Container(//Button für Fehlermeldungen
                  color: Theme.of(context).buttonColor,
                  child: SwitchListTile(
                    title: Text('Bearbeitungsmodus aktiv:',
                        style: TextStyle(
                          fontSize: 17,
                          color: Theme.of(context).textTheme.bodyText2.color,
                        )),
                    value: widget._editingAllowed,
                    onChanged: (bool value) async {
                      try {
                        if(value) {
                          TextEditingController _textController = TextEditingController();
                          final String question = await widget.database.getEditingQuestion();
                          showDialog<void>(
                              context: context,
                              builder: (BuildContext context) =>
                                  AlertDialog(
                                    title: Text(
                                        'Aktivieren der Be​ar​bei​tungs​mög​lich​keit'),
                                    content: SingleChildScrollView(
                                      child: Text(question),
                                    ),
                                    actions: <Widget>[
                                      SizedBox(
                                        width: 150,
                                        height: 40,
                                        child: TextField(
                                          controller: _textController,
                                          maxLines: 1,
                                          onSubmitted: (newValue) {check(newValue);},
                                        ),
                                      ),
                                      TextButton(
                                        child: Text('Bestätigen', style: TextStyle(
                                            color: Colors.green)),
                                        onPressed: () {
                                          check(_textController.text);
                                        },
                                      ),
                                    ],
                                  ));
                        } else //wenn value == false
                          widget.database.setEditingAllowed(value).then((v) => setState((){widget._editingAllowed = value;}));
                      } catch (err) {
                        widget.database.sendError(err.toString() +
                            '\n in settings_item > EditSwitch() > SwitchListTile()');
                      }
                    },
                  ),
                );
              }catch(err){
                widget.database.sendError(err.toString()+'\n in settings_item > EditSwitch() > FutureBuilder');
                return Text('ERROR: '+err.toString());
              }
            }
          }
      );
    }catch(err){
      widget.database.sendError(err.toString()+'\n in settings_item > EditSwitch() > build()');
      return Text('ERROR: '+err.toString());
    }
  }
}


///Switch für's Erlauben, dass Fehlermeldungen an mich verschickt werden
class FehlerSwitch extends StatefulWidget {
  final DatabaseSpiele database;
  bool _fehlerWerdenHochgeladen;
  FehlerSwitch(this.database);
  @override
  _FehlerSwitchState createState() => _FehlerSwitchState();
}

class _FehlerSwitchState extends State<FehlerSwitch> {
  Future<void> initData() async {
    if(widget._fehlerWerdenHochgeladen == null)
      widget._fehlerWerdenHochgeladen = await widget.database.getFehlerWerdenHochgeladen() ?? false;
  }
  @override
  Widget build(BuildContext context) {
    try{
      return FutureBuilder(
        future: initData(),
        builder: (context, snapshot) {
          if(snapshot.connectionState == ConnectionState.waiting)
            return Center(child: CircularProgressIndicator(),heightFactor: 1.55);
          else {
            try{
              return Container(//Button für Fehlermeldungen
                color: Theme.of(context).buttonColor,
                child: SwitchListTile(
                  title: Text('Fehlermeldungen an Joachim schicken:',
                      style: TextStyle(
                        fontSize: 17,
                        color: Theme.of(context).textTheme.bodyText2.color,
                      )),
                  value: widget._fehlerWerdenHochgeladen,
                  onChanged: (bool value) {
                    try {
                      widget.database.setFehlerWerdenHochgeladen(value).then((v) => setState((){widget._fehlerWerdenHochgeladen = value;}));
                    } catch (err) {
                      widget.database.sendError(err.toString() +
                          '\n in settings_item > FehlerSwitch() > SwitchListTile()');
                    }
                  },
                ),
              );
            }catch(err){
              widget.database.sendError(err.toString()+'\n in settings_item > FehlerSwitch() > FutureBuilder');
              return Text('ERROR: '+err.toString());
            }
          }
        }
      );
    }catch(err){
      widget.database.sendError(err.toString()+'\n in settings_item > FehlerSwitch() > build()');
      return Text('ERROR: '+err.toString());
    }
  }
}

///Switch für ScreenKeepOn
class ScreenKeepOnSwitch extends StatefulWidget {
  final DatabaseSpiele database;
  bool _screenKeepOn;
  ScreenKeepOnSwitch(this.database);
  @override
  _ScreenKeepOnSwitchState createState() => _ScreenKeepOnSwitchState();
}

class _ScreenKeepOnSwitchState extends State<ScreenKeepOnSwitch> {
  Future<void> initData() async {
    if(widget._screenKeepOn == null)
      widget._screenKeepOn = await widget.database.getScreenKeepOn() ?? false;
  }
  @override
  Widget build(BuildContext context) {
    try{
      return FutureBuilder(
          future: initData(),
          builder: (context, snapshot) {
            if(snapshot.connectionState == ConnectionState.waiting)
              return Center(child: CircularProgressIndicator(),heightFactor: 1.55);
            else {
              try{
                return Container(//Button für ScreenKeepOn
                  color: Theme.of(context).buttonColor,
                  child: SwitchListTile(
                    title: Text('Hindere den Bildschirm am automatischen Abschalten:',
                        style: TextStyle(
                          fontSize: 17,
                          color: Theme.of(context).textTheme.bodyText2.color,
                        )),
                    value: widget._screenKeepOn,
                    onChanged: (bool value) {
                      try {
                        widget.database.setScreenKeepOn(value).then((v) => setState((){widget._screenKeepOn = value;}));
                      } catch (err) {
                        widget.database.sendError(err.toString() +
                            '\n in settings_item > ScreenKeepOnSwitch() > SwitchListTile()');
                      }
                    },
                  ),
                );
              }catch(err){
                widget.database.sendError(err.toString()+'\n in settings_item > FehlerSwitch() > FutureBuilder');
                return Text('ERROR: '+err.toString());
              }
            }
          }
      );
    }catch(err){
      widget.database.sendError(err.toString()+'\n in settings_item > ScreenKeepOnSwitch() > build()');
      return Text('ERROR: '+err.toString());
    }
  }
}


class HiddenText extends StatefulWidget {
  DatabaseSpiele database;
  double schriftgroesse, zeilenabstand;
  final String title;
  final Function contentWidget;
  bool _showText = false;
  List<dynamic> callback_setState;
  HiddenText(this.schriftgroesse,this.zeilenabstand,this.title,this.contentWidget, {this.database,this.callback_setState});
  @override
  _HiddenTextState createState() => _HiddenTextState();
}

class _HiddenTextState extends State<HiddenText> {
  void cb() async {
    try {
      if (widget.database == null)
        widget.database = DatabaseSpiele();
      widget.schriftgroesse = await widget.database.getSchriftgroesse();
      widget.zeilenabstand = await widget.database.getZeilenabstand();
      setState(() {});
    } catch (err) {}
  }
  @override
  void initState() {
    if(widget.callback_setState != null)
      widget.callback_setState.add(cb);
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(primary: Theme.of(context).buttonColor, onPrimary: Theme.of(context).textTheme.button.color),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon((widget._showText ?? false)
                  ? Icons.arrow_drop_down
                  : Icons.arrow_right,
                  color: Theme.of(context).textTheme.button.color),
              Text(widget.title,
                  style: TextStyle(fontSize: 17,color: Theme.of(context).textTheme.button.color)),
            ],
          ),
          onPressed: () => setState(() {widget._showText = !widget._showText;}),
        ),
        if(widget._showText ?? false)
            widget.contentWidget(widget.schriftgroesse,widget.zeilenabstand),
        if(widget._showText ?? false)
          TextButton(child: Text(widget.title + ' einklappen'),
            onPressed: () => setState(() {widget._showText = !widget._showText;}),)
      ],
    );
  }
}


Widget getChangelogText(double schriftgroesse, double zeilenabstand){//muss direkt am linken Rand stehen
  return Column(
    children: [
      SelectableText('''
Was hat sich verändert und welche neuen Möglichkeiten habe ich? Das und noch viel mehr kommt ... JETZT!
''',
        textAlign: TextAlign.start,
        style: TextStyle(fontSize: schriftgroesse,height: zeilenabstand),),
      HiddenText(schriftgroesse,zeilenabstand,'Version 1.2.0',(double egal, double egal2)=>SelectableText('''
- Du wirst nun nicht mehr beim Schließen des Bearbeitungsmodus' gewarnt, wenn du gar nichts verändert hast.

- Die Suchfunktion unterstützt nun auch die Möglichkeit, die Anleitungen an sich durchforsten zu lassen.

- Zudem sollte die zum Suchen benötigte Zeit nun kürzer sein (Wozu studiert man denn Informatik im Nebenfach, wenn nicht, um Multithreading zu lernen?).

- Im Herbert'schen Easteregg kann man nun gegen ihn Tic-Tac-Toe spielen.

- Auf der Startseite kann man sich nun die Anleitungen in einer zufälligen Reihenfolge anzeigen lassen.''',
        textAlign: TextAlign.start,
        style: TextStyle(fontSize: schriftgroesse,height: zeilenabstand),),),
      HiddenText(schriftgroesse,zeilenabstand,'Version 1.1.4',(double egal, double egal2)=>SelectableText('''
- Du hast dich schon gefragt, warum du es nicht mitbekommst, wenn eine neue Spielanleitung hinzugefügt wird? Das musst du ab sofort nicht mehr tun! Denn diese wird jetzt bei jedem Reload ganz oben in der Liste angezeigt! 

- Nun benachrichtigt dich die App, wenn die Spieleliste schon lange nicht mehr refresht wurde. Aber natürlich kannst du die Meldungen auch deaktivieren, wenn sie dich nerven :)

- Dich hat es schon immer gestört, dass der Bildschirm einfach nicht ausgehen will, solange die App offen ist? Dann wirst du dich sicherlich über einen neuen Button oben in den Einstellungen freuen!''',
        textAlign: TextAlign.start,
        style: TextStyle(fontSize: schriftgroesse,height: zeilenabstand),),),
      /*HiddenText(schriftgroesse,zeilenabstand,'Version 1.1.3',SelectableText('''
- Nach einer Bearbeitung refresht sich die Anleitungsseite.

- Das Pinnen auf der Anleitungsseite wurde ausgebessert.

- Es spricht nichts mehr dagegen, Punkte, Schrägstriche u.Ä. zu verwenden. Außerdem kann man ab sofort Links einfügen und öffnen.''',
        textAlign: TextAlign.start,
        style: TextStyle(fontSize: schriftgroesse,height: zeilenabstand),),),
      HiddenText(schriftgroesse,zeilenabstand,'Version 1.1.2',SelectableText('''
- Die FAQ und der Changelog wurden etwas bedienbarer gestaltet.

- Die Wegweiser oben in der Leiste sind ab sofort intuitiverweise anklickbar.''',
        textAlign: TextAlign.start,
        style: TextStyle(fontSize: schriftgroesse,height: zeilenabstand),),),
      HiddenText(schriftgroesse,zeilenabstand,'Version 1.1.1',SelectableText('''
- Die gepinnten Anleitungen werden nun in der Auflistung der Spiele immer zuoberst angezeigt.

- Das Schwarze Brett befindet sich da, wo vorher die Favoriten waren (wische auf der Startseite nach rechts).

- Bei den Anleitungen kann man auf Knopfdruck schnell die Schriftgröße verändern und muss nicht mehr die Einstellungsseite aufsuchen. Aber für den Feinschliff ist das natürlich noch immer möglich ;)

- Beim zweiten App-Update wurde es endgültig Zeit für ein Changelog, welches prompt hinzugefügt wurde.''',
        textAlign: TextAlign.start,
        style: TextStyle(fontSize: schriftgroesse,height: zeilenabstand),),),
      HiddenText(schriftgroesse,zeilenabstand,'Version 1.1.0',SelectableText('''
Die Joki-Spieleapp wurde stilistisch ein bisschen aufgefrischt, aber die hauptsächliche Änderung ist:
- Es gibt nun ein schwarzes Brett. Dieses befindet sich auf der Startseite oben links.

- Außerdem hat das Herbertsche Easter Egg eine kleine Erweiterung bekommen.''',
        textAlign: TextAlign.start,
        style: TextStyle(fontSize: schriftgroesse,height: zeilenabstand),),),*/
  ]);
}

Widget getFAQText(double schriftgroesse, double zeilenabstand){//muss direkt am linken Rand stehen
  return Column(
    children: [
      SelectableText('''
Willkommen in der Joki-Spielekartei!
Hier findest Du einige FAQ.
''',
        textAlign: TextAlign.start,
        style: TextStyle(fontSize: schriftgroesse,height: zeilenabstand),),
      HiddenText(schriftgroesse,zeilenabstand,'Suchfunktion',(double egal, double egal2)=>SelectableText('''
Wenn man auf der Hauptseite nach links wischt, kann man nach Spielen suchen.
 - Aber nicht nur die Suche nach dem Namen ist möglich. Nein, auch nach bestimmten Gruppenphasen, Spielkategorien, dem Alter usw. usf. kann man suchen. Selbst die Gruppengröße lässt sich eintragen!
 - Es werden nur die Spiele ausgegeben, die allen Suchkategorien gerecht werden, deren Felder nicht leer gelassen wurden.
 - kleine Anmerkung zu "Material":
      - "keine Auswahl": Kein Spiel wird aussortiert.
      - "Ja": Es werden alle die Spiele aussortiert, bei denen bei Material nichts eingetragen wurde.
      - "Nein": Es werden alle Spiele aussortiert, die dort irgendetwas stehen haben (und sei es "keine Materialien benötigt").
    Soll Joachim eine Möglichkeit schaffen, dass nur aus den gelikten Spielen (s.u.) Ergebnisse gezogen werden? Dann sag ihm das doch bitte :-)''',
        textAlign: TextAlign.start,
        style: TextStyle(fontSize: schriftgroesse,height: zeilenabstand),),),
      HiddenText(schriftgroesse,zeilenabstand,'Pinnen',(double egal, double egal2)=>SelectableText('''
Man kann ein Spiel an verschiedenen Stellen pinnen und auch wieder entpinnen.
Der einzige Verwendungszweck ist, dass einem seine angepinnten Spiele zuoberst anzeigt werden.
Mit dieser Funktion kann man sich Spiele vormerken, die man am nächsten Tag spielen will.''',
        textAlign: TextAlign.start,
        style: TextStyle(fontSize: schriftgroesse,height: zeilenabstand),),),
      HiddenText(schriftgroesse,zeilenabstand,'Synchronisierung mit der Cloud',(double egal, double egal2)=>SelectableText('''
Die Daten zu den Spielen (nicht aber der Pinnzustand, der Zeilenabstand oder die Schriftgröße) werden in einer Cloud gespeichert.
Dadurch können alle Teamer von Deinen neu hinzugefügten/bearbeiteten Spielanleitungen profitieren.
Das heißt aber auch: Sei Dir bei einer Bearbeitung (s.u.) sicher, weil sie alle Teamer betreffen wird!
Nun aber zu der Funktionsweise:
    Die Spieledaten werden runtergeladen und sind dann offline auf Deinem Handy gespeichert.
    Das hat den großen Vorteil, dass Du kein Internet brauchst und die Anleitungen schneller laden.
    Aber sie aktualisieren sich halt nicht von alleine, wenn ein anderer Teamer ein Spiel bearbeitet oder ein neues hinzufügt. Eben dafür ist eine Möglichkeit eingebaut:
    Wenn man diese typische Runterzieh-Aktualisierungs-Aktion auf der Startseite durchführt, werden die neuen und bearbeiteten Spiele direkt auf Dein Handy geladen!''',
        textAlign: TextAlign.start,
        style: TextStyle(fontSize: schriftgroesse,height: zeilenabstand),),),
      HiddenText(schriftgroesse,zeilenabstand,'Datenschutz & co',(double egal, double egal2)=>SelectableText('''
 - Das Cloudsystem Firebase ist von Google, also wahrscheinlich eine Datenkrake.
Allerdings sind die Informationen über eure Endgeräte, die sich mit der Cloud verbinden, anonymisiert. Zudem benutzen auch professionelle Apps wie die Tageschau-App oder NINA Firebase.
 - Eventuelle Fehlermeldungen werden bei entsprechender Einstellung auch auf die Cloud hochgeladen, damit Joachim nachschauen kann, was ungefähr falsch lief. Er kann nur sehen, bei welcher Funktion (d.h. die Fehlerquelle) und um wie viel Uhr der Fehler auftrat sowie natürlich die Fehlermeldung selber.
 - Google Analytics sind für die App deaktiviert, aber keine Ahnung, wie viel Nutzerverhalten o.ä. trotzdem an Google o.ä. gesendet wird.
 - Die Schriftgröße, der Zeilenabstand und die Pinnzustände werden nur auf Deinem Gerät gespeichert, d.h. auf diese Daten hat niemand Zugriff.''',
        textAlign: TextAlign.start,
        style: TextStyle(fontSize: schriftgroesse,height: zeilenabstand),),),
      HiddenText(schriftgroesse,zeilenabstand,'Neues Spiel hinzufügen',(double egal, double egal2)=>SelectableText('''
Auf der Hauptseite direkt unter der Schnellsuche befindet sich ein Button, mit dem man eine neue Spielanleitung erstellen kann.
Aber Achtung:
 - Es ist möglich, einige Felder freizulassen. Dann werden diese Kategorien nicht angezeigt. Vorsicht: Bei den Zahlenfeldern bitte jeweils keines oder beide freilassen!
 - Beachte, dass man beim Hinzufügen einer Gruppenphase oder einer Spielkategorie <OK> bzw. <ENTER> drücken muss.
 - Leider nur für Joki-Teamer.''',
        textAlign: TextAlign.start,
        style: TextStyle(fontSize: schriftgroesse,height: zeilenabstand),),),
      HiddenText(schriftgroesse,zeilenabstand,'Bearbeitungsmodus',(double egal, double egal2)=>SelectableText('''
Auf der Detailseite eines Spiels befindet sich in der oberen Leiste ein Stift. Mit diesem kann man die Spielanleitung (auch den Namen) bearbeiten.
Doch Vorsicht:
 - Wenn Felder frei gelassen werden, werden die dazugehörigen ursprünglichen Daten gelöscht!
 - Das Verändern der Spielanleitung beeinflusst auch alle anderen Appnutzer! Deshalb wird ausdrücklich darum gebeten, verantwortlich mit dieser Funktion umzugehen, und ist sie leider nur für Joki-Teamern vorgesehen.
 - Das Bestätigen der Änderungen nicht vergessen! Dazu rechts oben oder mittig unten das Häkchen drücken.''',
        textAlign: TextAlign.start,
        style: TextStyle(fontSize: schriftgroesse,height: zeilenabstand),),),
      HiddenText(schriftgroesse,zeilenabstand,'Löschen',(double egal, double egal2)=>SelectableText('''
Die Löschfunktion ist deaktiviert.
Stattdessen kann man die Spielanleitungen bearbeiten (s.o.).
Wenn Du ein Spiel aus Versehen erstellt haben solltest und es gelöscht haben möchtest, kümmert sich Joachim gerne darum. Das sind nur ein paar Klicks, zeig' also keine Scheu, ihn zu kontaktieren!''',
        textAlign: TextAlign.start,
        style: TextStyle(fontSize: schriftgroesse,height: zeilenabstand),),),
      HiddenText(schriftgroesse,zeilenabstand,'Schwarzes Brett',(double egal, double egal2)=>SelectableText('''
Pinnwand für Teamer-Infos und -Termine.
Nur für Joki-Teamer verfügbar. Dafür aktiviere bitte den Bearbeitungsmodus weiter oben auf dieser Seite.''',
        textAlign: TextAlign.start,
        style: TextStyle(fontSize: schriftgroesse,height: zeilenabstand),),),
      HiddenText(schriftgroesse,zeilenabstand,'Sonstiges',(double egal, double egal2)=>SelectableText('''
Sorry, falls einige Textzeilen abgeschnitten sind bzw. seltsame Umbrüche haben (z.B. bei längeren einzeiligen Wörtern).
Dann macht doch bitte Joachim darauf aufmerksam :)
Ansonsten schafft oft das Querlegen des Handys Abhilfe.


Rückmeldungen, Bugreports, Verbesserungsvorschläge etc. sind wirklich gerne gesehen :-}.


Du-Weißt-Schon-Wer:
Begib dich auf die Suche nach einem schweinischen Easter Egg...
Tipp: Halte eine paar Knöpfe gedrückt =)''',
      textAlign: TextAlign.start,
      style: TextStyle(fontSize: schriftgroesse,height: zeilenabstand),),),
    ]
  );
}