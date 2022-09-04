import 'dart:math';

import 'package:flutter/material.dart';
import 'database.dart';
import 'add_items.dart';
import 'herbert_progress_indicator.dart';

/// An sich nur ein Textfeld, aber wegen setState in ein stateful widget ausgelagert.
class EigeneNotiz extends StatefulWidget {
  final double schriftgroesse, zeilenabstand;
  String content;
  final String title;
  final DatabaseSpiele database;
  bool gets_edited = false;
  EigeneNotiz({@required this.schriftgroesse,@required this.zeilenabstand, @required this.content, @required this.database, @required this.title});

  @override
  State<EigeneNotiz> createState() => _EigeneNotizState();
}

class _EigeneNotizState extends State<EigeneNotiz> {
  final emptyContent = '-- Hier ist Platz für alles, was Du dir zu diesem Spiel merken möchtest. --';

  Future<void> initContent() async {
    widget.content = await widget.database.getEigeneNotizen(widget.title) ?? '-- Hier ist Platz für dich. --';
    if (widget.content == '')
      widget.content = null; // Wird später durch emptyContent ersetzt.
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: initContent(),
        builder: (BuildContext context, AsyncSnapshot snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return HerbertCircularProgressIndicator();

          else if(!widget.gets_edited)
            // Die normale Darstellung (ein einfacher Textblock, den man anklicken kann, um ihn zu ändern)
            return TextButton(
              child: Text((widget.content ?? emptyContent) + '\n',
                style: TextStyle(
                    fontSize: widget.schriftgroesse,
                    height: widget.zeilenabstand,
                    color: Theme.of(context).textTheme.bodyText2.color),
                textAlign: TextAlign.start,),
              onPressed: () => setState(() => widget.gets_edited = true),
            );

          else {
            // Die Möglichkeit, die eigenen Notizen zu ändern
            OpenStringItem tf = OpenStringItem(widget.database, '',
              hintText: Random().nextInt(2) == 0
                  ? 'Die große Wiese eignet sich gut.'
                  : 'Lieblingsspiel der Konfis 2021',
              initialValue: widget.content,
            );
            return Column(
              children: [
                SelectableText('Eigene Notizen'),
                tf,
                ButtonBar(
                  children: [
                    // Abbrechen -> old_value wird wieder genommen
                    TextButton(
                      child: Text(
                          'Abbrechen', style: TextStyle(color: Colors.red)),
                      onPressed: () {
                        widget.database.setEigeneNotizen(
                            widget.title, widget.content);
                        setState(() => widget.gets_edited = false);
                      },
                    ),
                    // Fertig -> new_value wurde schon beim Eintragen abgespeichert
                    TextButton(
                      child: Text(
                          'Fertig', style: TextStyle(color: Colors.green)),
                      onPressed: () {
                        String new_content = tf.getOutput();
                        if (new_content != null)
                          widget.database.setEigeneNotizen(widget.title, new_content.trim());
                        setState(() => widget.gets_edited = false);
                      },
                    ),
                  ],
                ),
              ],
            );
          }
        }
    );
  }
}


Future<void> showEditEigeneNotiz(DatabaseSpiele database, String title, refresh, context) async {
  final String old_value = await database.getEigeneNotizen(title);
  OpenStringItem tf = OpenStringItem(database, '',
    hintText: Random().nextInt(2) == 0 ? 'Die große Wiese eignet sich gut.' : 'Lieblingsspiel der Konfis 2021',
    initialValue: old_value,
    changed: (String new_value) {
      if (new_value == null) return;
      database.setEigeneNotizen(title,new_value.trim());
      refresh();
    },
  ); // text field
  await showDialog<String>(
    context: context,
    builder: (BuildContext context) =>
        AlertDialog(
          title: SelectableText('Eigene Notizen'),
          content: tf,
          actions: [
            // Abbrechen -> old_value wird wieder genommen
            TextButton(
              child: Text('Abbrechen',style: TextStyle(color: Colors.red)),
              onPressed: () {
                database.setEigeneNotizen(title, old_value);
                refresh();
                Navigator.pop(context);
              },
            ),
            // Fertig -> new_value wurde schon beim Eintragen abgespeichert
            TextButton(
              child: Text('Fertig',style: TextStyle(color: Colors.green)),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
  );
}
