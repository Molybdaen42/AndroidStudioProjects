import 'package:flutter/material.dart';
import 'database.dart';

///Ein AlertDialog für das Löschen eines Spiels (Abfrage inkl.)
class DeleteDialog {
  Future<bool> deleteDialog(DatabaseSpiele database,String title,context) async {
    bool loeschen;
    try{
      await showDialog<void>(
        context: context,
        builder: (BuildContext context) =>
          AlertDialog(
            title: Text('Willst du diese Notiz ($title) wirklich löschen?'),
            content: SingleChildScrollView(
              child: Text('Du löschst sie für alle Teamer und leider gibt\'s keine Sicherungskopie.'),
            ),
            actions: <Widget>[
              TextButton(
                child: Text('Teufel, weiche von mir!',style: TextStyle(color: Colors.red)),
                onPressed: () {
                  loeschen = false;
                  Navigator.pop(context);
                },
              ),
              TextButton(
                child: Text('Ja, mit Gottes Hilfe',style: TextStyle(color: Colors.green)),
                onPressed: () {
                  database.deleteSpiel(title);//löscht das Spiel aus der Database
                  loeschen = true;
                  Navigator.pop(context);
                },
              ),
            ],
          ));
    }catch(err){database.sendError(err.toString()+'\n in delete_dialog > deleteDialog()');}
    return loeschen ?? false;
  }
}
