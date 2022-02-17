import 'package:share/share.dart';
import 'database.dart';

class ShareSpiel {
  void shareSpiel(DatabaseSpiele database,String key) async {
    String gruppenphase = '';
    String spielkategorie = '';
    try {
      List<String> gruppenphaseList = await database.gruppenphase(key) ?? [];
      if (gruppenphaseList.length != 0) {
        for (int i = 1; i < gruppenphaseList.length; i++)
          gruppenphase += gruppenphaseList[i] + ', ';
        gruppenphase += gruppenphaseList[0];
      }
      List<String> spielkategorieList = await database.spielkategorie(key) ?? [];
      if (spielkategorieList.length != 0) {
        for (int i = 1; i < spielkategorieList.length; i++)
          spielkategorie += spielkategorieList[i] + ', ';
        spielkategorie += spielkategorieList[0];
      }
    }catch(err){
      gruppenphase = '';
      spielkategorie = '';
      database.sendError(err.toString()+'\n in share_item > shareSpiel() > gruppenphase+spielkategorie');
    }
    try{
      int gruppengroesseMin = await database.gruppengroesseMin(key) ?? 0;
      int gruppengroesseMax = await database.gruppengroesseMax(key) ?? 0;
      String gruppengroesseZusatz = await database.gruppengroesseZusatz(key) ?? '';
      String ort = await database.ort(key) ?? '';
      int alterMin = await database.alterMin(key) ?? 0;
      int alterMax = await database.alterMax(key) ?? 0;
      String alterZusatz = await database.alterZusatz(key) ?? '';
      double dauerMin = await database.dauerMin(key) ?? 0;
      double dauerMax = await database.dauerMax(key) ?? 0;
      String dauerZusatz = await database.dauerZusatz(key) ?? '';
      String materialien = await database.materialien(key) ?? '';
      String vorbereitung = await database.vorbereitung(key) ?? '';
      String ablauf = await database.ablauf(key) ?? '';
      String varianten = await database.varianten(key) ?? '';
      String ausserdem = await database.ausserdem(key) ?? '';
      String skizze = await database.skizze(key);

      //setzt den zu Teilenden String zusammen
      String text = '*$key*';
      if (gruppenphase != '')
        text += '\n\n_Gruppenphase(n):_\n$gruppenphase';
      if (spielkategorie != '')
        text += '\n\n_Spielkategorie(n):_\n$spielkategorie';
      if (gruppengroesseMax != 0)
        text += '\n\n_Gruppengröße:_\n${gruppengroesseMin.toString()}${gruppengroesseMin != gruppengroesseMax
            ? ' - ' + gruppengroesseMax.toString()
            : ''
        } TeilnehmerInnen${(gruppengroesseZusatz ?? '') != '' ? '. '+gruppengroesseZusatz :''}';
      if (ort != '')
        text += '\n\n_Ort:_\n$ort';
      if (alterMax != 0)
        text += '\n\n_Alter der TeilnehmerInnen:_\n${alterMin.toString()}${alterMin != alterMax
            ? ' - ' + alterMax.toString()
            : ''
        } Jahre${(alterZusatz ?? '') != '' ? '. '+alterZusatz :''}';
      if (dauerMax != 0)
        text += '\n\n_Spieldauer:_\n${dauerMin.ceilToDouble() != dauerMin //wenn Nachkommastellen
            ? dauerMin != dauerMax
              ? dauerMin.toString() + ' - ' + dauerMax.toString()
              : dauerMin.toString()
            : dauerMin != dauerMax
              ? dauerMin.toInt().toString() + ' - ' + dauerMax.toInt().toString()
              : dauerMin.toInt().toString()
        } Minuten${(dauerZusatz ?? '') != '' ? '. '+dauerZusatz :''}';
      if (materialien != '')
        text += '\n\n_Materialien:_\n$materialien';
      if (vorbereitung != '')
        text += '\n\n_Vorbereitung:_\n$vorbereitung';
      if (ablauf != '')
        text += '\n\n_Ablauf:_\n$ablauf';
      if (varianten != '')
        text += '\n\n_Varianten:_\n$varianten';
      if (ausserdem != '')
        text += '\n\n_Außerdem zu beachten:_\n$ausserdem';

      if(skizze != '')
        try {
          await Share.share(text);
          //await Share.shareFiles([skizze], text: text + '\n_Skizze:_ anhängend');//Speicherort und Freigabeerlaubnis des Assetordners fehlen (s. Lesezeichen in Firefox)
        }catch(err){
          database.sendError(err.toString()+'\n in share_item > shareSpiel() > skizze');
          await Share.share(text);
        }
      else
        await Share.share(text);
    }catch(err){database.sendError(err.toString()+'\n in share_item > shareSpiel()');}
  }
}