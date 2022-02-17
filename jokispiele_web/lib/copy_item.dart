import 'package:clipboard/clipboard.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'database.dart';

class CopySpiel {
  void copySpiel(DatabaseSpiele database,BuildContext context,String title,
      int gruppengroesseMin, int gruppengroesseMax, String gruppengroesseZusatz, String ort, int alterMin, int alterMax, String alterZusatz, int dauerMin,
      int dauerMax, String dauerZusatz, String materialien, String vorbereitung, String ablauf, String varianten, String ausserdem) async {

    String gruppenphase = '';
    String spielkategorie = '';
    try {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Das Kopieren wurde gestartet. Doof, dass das Internet so schlecht ist, was?'),));

      List<String> gruppenphaseList = await database.gruppenphase(title) ?? [];
      if (gruppenphaseList.length != 0) {
        for (int i = 1; i < gruppenphaseList.length; i++)
          gruppenphase += gruppenphaseList[i] + ', ';
        gruppenphase += gruppenphaseList[0];
      }
      List<String> spielkategorieList = await database.spielkategorie(title) ?? [];
      if (spielkategorieList.length != 0) {
        for (int i = 1; i < spielkategorieList.length; i++)
          spielkategorie += spielkategorieList[i] + ', ';
        spielkategorie += spielkategorieList[0];
      }
    }catch(err){
      gruppenphase = '';
      spielkategorie = '';
      database.sendError(err.toString()+'\n in copy_item > copySpiel() > gruppenphase+spielkategorie');
    }
    try{
      //wenn die Variablen noch nicht geladen wurden im Detailscreen, dann werden sie es jetzt
      if(gruppengroesseMin == null) gruppengroesseMin = await database.gruppengroesseMin(title) ?? 0;
      if(gruppengroesseMax == null) gruppengroesseMax = await database.gruppengroesseMax(title) ?? 0;
      if(gruppengroesseZusatz == null) gruppengroesseZusatz = await database.gruppengroesseZusatz(title) ?? '';
      if(ort == null) ort = await database.ort(title) ?? '';
      if(alterMin == null) alterMin = await database.alterMin(title) ?? 0;
      if(alterMax == null) alterMax = await database.alterMax(title) ?? 0;
      if(alterZusatz == null) alterZusatz = await database.alterZusatz(title) ?? '';
      if(dauerMin == null) dauerMin = await database.dauerMin(title) ?? 0;
      if(dauerMax == null) dauerMax = await database.dauerMax(title) ?? 0;
      if(dauerZusatz == null) dauerZusatz = await database.dauerZusatz(title) ?? '';
      if(materialien == null) materialien = await database.materialien(title) ?? '';
      if(vorbereitung == null) vorbereitung = await database.vorbereitung(title) ?? '';
      if(ablauf == null) ablauf = await database.ablauf(title) ?? '';
      if(varianten == null) varianten = await database.varianten(title) ?? '';
      if(ausserdem == null) ausserdem = await database.ausserdem(title) ?? '';

      //setzt den zu kopierenden String zusammen
      String text = title;
      if (gruppenphase != '')
        text += '\n\nGruppenphase(n):\n$gruppenphase';
      if (spielkategorie != '')
        text += '\n\nSpielkategorie(n):\n$spielkategorie';
      if (gruppengroesseMax != 0)
        text += '\n\nGruppengröße:\n${gruppengroesseMin.toString()}${gruppengroesseMin != gruppengroesseMax
            ? ' - ' + gruppengroesseMax.toString()
            : ''
        } TeilnehmerInnen${(gruppengroesseZusatz ?? '') != '' ? '. '+gruppengroesseZusatz :''}';
      if (ort != '')
        text += '\n\nOrt:\n$ort';
      if (alterMax != 0)
        text += '\n\nAlter der TeilnehmerInnen:\n${alterMin.toString()}${alterMin != alterMax
            ? ' - ' + alterMax.toString()
            : ''
        } Jahre${(alterZusatz ?? '') != '' ? '. '+alterZusatz :''}';
      if (dauerMax != 0)
        text += '\n\nSpieldauer:\n${/*dauerMin.ceilToDouble() != dauerMin //wenn Nachkommastellen
            ?*/ dauerMin != dauerMax
              ? dauerMin.toString() + ' - ' + dauerMax.toString()
              : dauerMin.toString()
            /*: dauerMin != dauerMax
              ? dauerMin.toInt().toString() + ' - ' + dauerMax.toInt().toString()
              : dauerMin.toInt().toString()
        } Minuten${(dauerZusatz ?? '') != '' ? '. '+dauerZusatz :''*/}';
      if (materialien != '')
        text += '\n\nMaterialien:\n$materialien';
      if (vorbereitung != '')
        text += '\n\nVorbereitung:\n$vorbereitung';
      if (ablauf != '')
        text += '\n\nAblauf:\n$ablauf';
      if (varianten != '')
        text += '\n\nVarianten:\n$varianten';
      if (ausserdem != '')
        text += '\n\nAußerdem zu beachten:\n$ausserdem';

      await FlutterClipboard.copy(text);
      ScaffoldMessengerState scaffm = ScaffoldMessenger.maybeOf(context);
      if(scaffm != null){
        scaffm.hideCurrentSnackBar();
        scaffm.showSnackBar(SnackBar(content: const Text('Die Anleitung befindet sich nun in deinem Clipboard. Drücke Strg + V zum Einfügen.'), duration: Duration(seconds: 2),)); //context kann durch möglichen Seitenwechsel veraltet sein
      }
    }catch(err){
      if(err.toString() != """Looking up a deactivated widget's ancestor is unsafe.
At this point the state of the widget's element tree is no longer stable.
To safely refer to a widget's ancestor in its dispose() method, save a reference to the ancestor by calling dependOnInheritedWidgetOfExactType() in the widget's didChangeDependencies() method.""")
        database.sendError(err.toString()+'\n in copy_item > copySpiel() > zweiter Teil');
    }
  }
}