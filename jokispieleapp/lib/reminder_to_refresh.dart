import 'package:flutter/material.dart';
import 'package:jokispieleapp/database.dart';

///Aufgerufen beim Start. Prüft, ob Nachricht an der Zeit ist und sendet diese dann.
void checkReminder(DatabaseSpiele database, BuildContext context) async {
  DateTime? timer = await database.getReminderTimer();
  if(timer != null){ //sonst kam Fehler auf oder Reminder ist nicht aktiv
    DateTime now = DateTime.now();
    if( ! timer.add(Duration(days: 10)).isAfter(now)) //Klingeling!!!
      sagBescheid(database,context,now.difference(timer).inDays);
  }
}

void sagBescheid(DatabaseSpiele database, BuildContext context,int passedDays){
  try{
    showDialog<void>(
        context: context,
        builder: (BuildContext context) =>
            AlertDialog(
                scrollable: true,
                title: Text('Klingelingeling'),
                content: Text('Moin, du hast die Spieleliste zuletzt vor $passedDays Tagen aktualisiert. Vielleicht ist ein neues Spiel hochgeladen oder ein altes überarbeitet worden.\nBitte refreshe die Kartei, indem du hochscrollst.\nDu kannst deine Entscheidung jederzeit im Einstellungsbereich ändern.'),
                actions: <Widget>[
                  TextButton(
                    child: Text(
                        'Ausführen und in 10 Tagen erneut erinnern.', style: TextStyle(color: Colors.green)),
                    onPressed: () {
                      database.syncCloud(context);
                      Navigator.pop(context);
                    }),
                  TextButton(
                      child: Text(
                          'In 10 Tagen erneut erinnern.', style: TextStyle(color: Colors.yellow)),
                      onPressed: () {
                        database.resetReminderTimer(true);
                        Navigator.pop(context);
                      }),
                  TextButton(
                    child: Text(
                        'Ist mir egal, lass mich für immer in Ruhe!', style: TextStyle(color: Colors.red)),
                    onPressed: () {
                      database.resetReminderTimer(false);
                      Navigator.pop(context);
                    }),
                ]));
  }catch(err){database.sendError(err.toString()+'\n in settings_item > FehlerSwitch() > build()');}
}

///Reminder-Switch, die aktiviert, dass man regelmäßig eine Nachricht bekommt, wenn man nicht mit der Cloud synchronisiert
class ReminderSwitch extends StatefulWidget {
  final DatabaseSpiele database;
  bool? _active;
  ReminderSwitch(this.database);
  @override
  _ReminderSwitchState createState() => _ReminderSwitchState();
}

class _ReminderSwitchState extends State<ReminderSwitch> {
  Future<void> initData() async {
    if(widget._active == null)
      widget._active = (await widget.database.getReminderTimer() != null);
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
                color: Theme.of(context).dialogBackgroundColor,
                child: SwitchListTile(
                  title: Text('Regelmäßige Erinnerung, die Spieleliste zu aktualisieren:',
                      style: TextStyle(
                        fontSize: 17,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      )),
                  value: widget._active ?? false,
                  onChanged: (bool value) {
                    try {
                      widget.database.resetReminderTimer(value).then((v) => setState((){widget._active = value;}));
                    } catch (err) {
                      widget.database.sendError(err.toString() +
                          '\n in reminder_to_refresh > ReminderSwitch() > SwitchListTile()');
                    }
                  },
                ),
              );
            }catch(err){
              widget.database.sendError(err.toString()+'\n in reminder_to_refresh > ReminderSwitch() > FutureBuilder');
              return Text('ERROR: '+err.toString());
            }
          }
        }
      );
    }catch(err){
      widget.database.sendError(err.toString()+'\n in reminder_to_refresh > ReminderSwitch() > build()');
      return Text('ERROR: '+err.toString());
    }
  }
}