import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'database.dart';

///Switch zum Beweisen, dass man ein Teamy der Joki ist
class EditSwitch extends StatefulWidget {
  final DatabaseSpiele database;
  bool? _editingAllowed;
  EditSwitch(this.database);
  @override
  _EditSwitchState createState() => _EditSwitchState();
}

class _EditSwitchState extends State<EditSwitch> {
  Future<void> initData() async {
    if(widget._editingAllowed == null)
      widget._editingAllowed = await widget.database.isEditingAllowed();
  }

  Future<void> check(String value) async {
    Navigator.pop(context);
    if (await Connectivity()
        .checkConnectivity() !=
        ConnectivityResult.none) {
      if (await widget.database.checkEditPassword(value)) {
        await widget.database.setEditingAllowed(true);
        await widget.database.resetEditingTimer();
        await widget.database.refreshHome();
        setState(() {
          widget._editingAllowed = true;
        });
      } else {
        widget.database.setEditingTimerToNextValue();
        final int timeLeft = await widget.database.getEditingTimer(); // time left to wait (in seconds)
        showDialog<void>(
            context: context,
            builder: (
                BuildContext context) =>
                AlertDialog(
                    content: Text(
                        'Leider falsch. Versuche es in $timeLeft Sekunde${timeLeft == 1 ? 'n' : ''} erneut.')));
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
                  color: Theme.of(context).dialogBackgroundColor,
                  child: SwitchListTile(
                    title: Text('Bearbeitungsmodus aktiv:',
                        style: TextStyle(
                          fontSize: 17,
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        )),
                    value: widget._editingAllowed ?? false,
                    onChanged: (bool value) async {
                      try {
                        if(value) {
                          if (!await widget.database.editingTimerSaysOK()) { // wenn der Verzögerungs-Timer noch nicht abgelaufen ist
                            final int timeLeft = await widget.database.getEditingTimer(); // time left to wait (in seconds)
                            showDialog<void>(
                                context: context,
                                builder: (
                                    BuildContext context) =>
                                    AlertDialog(
                                        content: Text(
                                            'Leider musst du noch $timeLeft Sekunde${timeLeft == 1 ? 'n' : ''} bis zum nächsten Versuch warten :(')));

                          } else { // wenn der Verzögerungs-Timer schon abgelaufen ist
                            TextEditingController _textController = TextEditingController();
                            final String question = await widget.database
                                .getEditingQuestion();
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
                                            onSubmitted: (newValue) {
                                              check(newValue);
                                            },
                                          ),
                                        ),
                                        TextButton(
                                          child: Text(
                                              'Bestätigen', style: TextStyle(
                                              color: Colors.green)),
                                          onPressed: () {
                                            check(_textController.text);
                                          },
                                        ),
                                      ],
                                    ));
                          }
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