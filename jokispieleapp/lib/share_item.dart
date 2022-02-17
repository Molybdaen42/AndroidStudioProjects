import 'package:share_plus/share_plus.dart';
import 'database.dart';

class ShareSpiel {
  void shareSpiel(DatabaseSpiele database,String title,
        int gruppengroesseMin, int gruppengroesseMax, String gruppengroesseZusatz, String ort, int alterMin, int alterMax, String alterZusatz, int dauerMin,
        int dauerMax, String dauerZusatz, String materialien, String vorbereitung, String ablauf, String varianten, String ausserdem, String skizze) async {
    String gruppenphase = '';
    String spielkategorie = '';
    try {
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
      database.sendError(err.toString()+'\n in share_item > shareSpiel() > gruppenphase+spielkategorie');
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
      if(skizze == null) skizze = await database.skizze(title);

      //setzt den zu teilenden String zusammen
      String text = '*$title*';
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
        text += '\n\n_Spieldauer:_\n${/*dauerMin.ceilToDouble() != dauerMin //wenn Nachkommastellen
            ?*/ dauerMin != dauerMax
              ? dauerMin.toString() + ' - ' + dauerMax.toString()
              : dauerMin.toString()
            /*: dauerMin != dauerMax
              ? dauerMin.toInt().toString() + ' - ' + dauerMax.toInt().toString()
              : dauerMin.toInt().toString()
        } Minuten${(dauerZusatz ?? '') != '' ? '. '+dauerZusatz :''*/}';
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