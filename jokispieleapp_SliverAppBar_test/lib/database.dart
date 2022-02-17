import 'dart:async';
import 'package:flutter/material.dart';
import 'package:jokispieleapp/herbert_progress_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity/connectivity.dart';

class DatabaseSpiele {
  DatabaseSpiele._privateConstructor();
  static final DatabaseSpiele _instance = DatabaseSpiele._privateConstructor(); //Singelton-Klasse (kann nur einmal angelegt werden)
  factory DatabaseSpiele() {
    return _instance;
  }
  final CollectionReference userSpiele = FirebaseFirestore.instance.collection('userSpiele'); //Shortcut zur Collection der Dokumente, in denen die Daten gespeichert sind
  var refreshHome;

  void setRefreshHomepage(refreshHomeFunktion){
    refreshHome = refreshHomeFunktion;
  }

  ///Gibt die Gruppenphase(n) des gewählten Spiels zurück.
  Future<List<String>> gruppenphase(String key) async { //Liste => mehrere Gruppenphasen sind möglich
    try{ //nutzt nur Daten des Caches; List<dynamic> ohne cast<String>()
      return await userSpiele.doc('gruppenphase').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => (docSnap.data()[key] ?? []).cast<String>());
    }catch(err){
      sendError(err.toString()+'\n in database > gruppenphase()');
      return [];
    }
  }
  Future<List<String>> spielkategorie(String key) async { //Liste => mehrere Gruppenphasen sind möglich
    try{
      return await userSpiele.doc('spielkategorie').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => (docSnap.data()[key] ?? []).cast<String>());
    }catch(err){
      sendError(err.toString()+'\n in database > spielkategorie()');
      return [];
    }
  }
  Future<int> gruppengroesseMin(String key) async {
    try{
      return await userSpiele.doc('gruppengroesseMin').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => docSnap.data()[key]);
    }catch(err){
      sendError(err.toString()+'\n in database > gruppengroesseMin()');
      return 0;
    }
  }
  Future<int> gruppengroesseMax(String key) async {
    try{
      return await userSpiele.doc('gruppengroesseMax').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => docSnap.data()[key]);
    }catch(err){
      sendError(err.toString()+'\n in database > gruppengroesseMax()');
      return 0;
    }
  }
  Future<String> gruppengroesseZusatz(String key) async {
    try{
      return await userSpiele.doc('gruppengroesseZusatz').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => docSnap.data()[key]);
    }catch(err){
      sendError(err.toString()+'\n in database > gruppengroesseZusatz()');
      return '';
    }
  }
  Future<String> ort(String key) async {
    try{
      return await userSpiele.doc('ort').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => docSnap.data()[key]);
    }catch(err){
      sendError(err.toString()+'\n in database > ort()');
      return '';
    }
  }
  Future<int> alterMin(String key) async {
    try{
      return await userSpiele.doc('alterMin').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => docSnap.data()[key]);
    }catch(err){
      sendError(err.toString()+'\n in database > alterMin()');
      return 0;
    }
  }
  Future<int> alterMax(String key) async {
    try{
      return await userSpiele.doc('alterMax').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => docSnap.data()[key]);
    }catch(err){
      sendError(err.toString()+'\n in database > alterMax()');
      return 0;
    }
  }
  Future<String> alterZusatz(String key) async {
    try{
      return await userSpiele.doc('alterZusatz').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => docSnap.data()[key]);
    }catch(err){
      sendError(err.toString()+'\n in database > alterZusatz()');
      return '';
    }
  }
  Future<double> dauerMin(String key) async {
    try{
      return await userSpiele.doc('dauerMin').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => docSnap.data()[key]);
    }catch(err){
      sendError(err.toString()+'\n in database > dauerMin()');
      return 0;
    }
  }
  Future<double> dauerMax(String key) async {
    try{
      return await userSpiele.doc('dauerMax').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => docSnap.data()[key]);
    }catch(err){
      sendError(err.toString()+'\n in database > dauerMax()');
      return 0;
    }
  }
  Future<String> dauerZusatz(String key) async {
    try{
      return await userSpiele.doc('dauerZusatz').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => docSnap.data()[key]);
    }catch(err){
      sendError(err.toString()+'\n in database > dauerZusatz()');
      return '';
    }
  }
  Future<String> materialien(String key) async {
    try{
      return await userSpiele.doc('materialien').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => docSnap.data()[key]);
    }catch(err){
      sendError(err.toString()+'\n in database > materialien()');
      return '';
    }
  }
  Future<String> vorbereitung(String key) async {
    try{
      return await userSpiele.doc('vorbereitung').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => docSnap.data()[key]);
    }catch(err){
      sendError(err.toString()+'\n in database > vorbereitung()');
      return '';
    }
  }
  Future<String> ablauf(String key) async {
    try{
      return await userSpiele.doc('ablauf').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => docSnap.data()[key]);
    }catch(err){
      sendError(err.toString()+'\n in database > ablauf()');
      return '';
    }
  }
  Future<String> varianten(String key) async {
    try{
      return await userSpiele.doc('varianten').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => docSnap.data()[key]);
    }catch(err){
      sendError(err.toString()+'\n in database > varianten()');
      return '';
    }
  }
  Future<String> ausserdem(String key) async {
    try{
      return await userSpiele.doc('ausserdem').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => docSnap.data()[key]);
    }catch(err){
      sendError(err.toString()+'\n in database > ausserdem()');
      return '';
    }
  }
  Future<String> skizze(String key) async {
    try {
    //  DocumentReference docRef = (await userSpiele.doc('skizze').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => docSnap.data()[key])) as DocumentReference;
    //  if(docRef != null)
    //    return docRef.path;
    //  return '';
      return await userSpiele.doc('skizze').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => docSnap.data()[key]);
    }catch(err){
      sendError(err.toString()+'\n in database > skizze()');
      return '';
    }
  }

  ///Gibt die Namen aller gespeicherten Spiele aus. Orientiert sich an den Einträgen bei 'ablauf'.
  Future<List<String>> getAlleNamen() async{
    try{
      List<String> list = await userSpiele.doc('ablauf').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => List<String>.from(docSnap.data().keys.cast<String>()));
      list.sort((a, b) => a.toUpperCase().compareTo(b.toUpperCase()));
      return list;
    }catch(err){
      if(err.toString() != "[cloud_firestore/unavailable] The service is currently unavailable. This is a most likely a transient condition and may be corrected by retrying with a backoff.")
        sendError(err.toString()+'\n in database > getAlleNamen()');
      return [];
    }
  }
  ///Gibt die Namen aller Gruppenphasen aus, die in den gespeicherten Spielen vorkommen.
  Future<List<String>> getAlleGruppenphasen() async {
    try{
      /*List<String> res = [];
      List<List<dynamic>> alleListen = List<List<dynamic>>.from(await userSpiele.doc('gruppenphase').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => docSnap.data().values));
      for(List<dynamic> einzelneListe in alleListen)
        for(String s in einzelneListe)
          if( !res.contains(s))
            res.add(s);
      res.sort((a, b) => a.toUpperCase().compareTo(b.toUpperCase()));
      return res;*/
      return ['Kennenlernphase','Macht und Kontrolle','Harmoniephase','Vertrauensphase'];//festgesetzt, da es die einzigen sind, also keine neuen mehr hinzugefügt werden können müssen
    }catch(err){
      if(err.toString() != "[cloud_firestore/unavailable] The service is currently unavailable. This is a most likely a transient condition and may be corrected by retrying with a backoff.")
        sendError(err.toString()+'\n in database > getAlleGruppenphasen()');
      return [];
    }
  }
  ///Gibt die Namen aller Spielkategorien aus, die in den gespeicherten Spielen vorkommen.
  Future<List<String>> getAlleSpielkategorien() async {
    try{
      List<String> res = [];
      List<List<dynamic>> alleListen = List<List<dynamic>>.from(await userSpiele.doc('spielkategorie').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => docSnap.data().values));
      for(List<dynamic> einzelneListe in alleListen)
        for(String s in einzelneListe)
          if( !res.contains(s))
            res.add(s);
      res.sort((a, b) => a.toUpperCase().compareTo(b.toUpperCase()));
      return res;
    }catch(err){
      if(err.toString() != "[cloud_firestore/unavailable] The service is currently unavailable. This is a most likely a transient condition and may be corrected by retrying with a backoff.")
        sendError(err.toString()+'\n in database > getAlleSpielkategorien()');
      return [];
    }
  }

  ///Gibt den Status des Like-Zustandes des gewählten Spiels zurück
  Future<bool> geliked(String key) async {
    try{
      return (await SharedPreferences.getInstance()).getBool(key+'_geliked') ?? false;
    }catch(err){
      sendError(err.toString()+'\n in database > geliked()');
      return false;
    }
  }

  Future<void> setGeliked(String key, bool value) async{
    try{
      await (await SharedPreferences.getInstance()).setBool(key+'_geliked', value ?? false);
    }catch(err){sendError(err.toString()+'\n in database > setGeliked()');}
  }

  Future<double> getSchriftgroesse() async {
    try{
      return (await SharedPreferences.getInstance()).getDouble('schriftgroesse') ?? 17;
    }catch(err){
      sendError(err.toString()+'\n in database > getSchriftgroesse()');
      return 16;
    }
  }
  Future<void> setSchriftgroesse(double value) async{
    try{
      (await SharedPreferences.getInstance()).setDouble('schriftgroesse', value ?? 17);
    }catch(err){sendError(err.toString()+'\n in database > setSchriftgroesse()');}
  }
  Future<void> setNextSchriftgroesse() async{
    try{
      final prefs = await SharedPreferences.getInstance();
      double schriftgroesse = prefs.getDouble('schriftgroesse') ?? 17;
      if(schriftgroesse < 16)
        schriftgroesse += 3;
      else if(schriftgroesse < 20)
        schriftgroesse += 1.5;
      else if(schriftgroesse < 24)
        schriftgroesse += 3;
      else //wenn schriftgroesse == 24 oder 25
        schriftgroesse = 10;
      prefs.setDouble('schriftgroesse', schriftgroesse);
    }catch(err){sendError(err.toString()+'\n in database > setSchriftgroesse()');}
  }

  Future<double> getZeilenabstand() async {
    try{
      return (await SharedPreferences.getInstance()).getDouble('zeilenabstand') ?? 1.5;
    }catch(err){
      sendError(err.toString()+'\n in database > getZeilenabstand()');
      return 16;
    }
  }

  Future<void> setZeilenabstand(double value) async{
    try{
      (await SharedPreferences.getInstance()).setDouble('zeilenabstand', value ?? 1.5);
    }catch(err){sendError(err.toString()+'\n in database > setZeilenabstand()');}
  }

  Future<bool> getFehlerWerdenHochgeladen() async {
    try{
      return (await SharedPreferences.getInstance()).getBool('Fehler werden hochgeladen') ?? false;
    }catch(err){
      sendError(err.toString()+'\n in database > getFehlerWerdenHochgeladen()');
      return false;
    }
  }

  Future<void> setFehlerWerdenHochgeladen(bool value) async{
    try{
      final prefs = await SharedPreferences.getInstance();
      prefs.setBool('Fehler werden hochgeladen', value ?? false);
    }catch(err){sendError(err.toString()+'\n in database > setFehlerWerdenHochgeladen()');}
  }

  Future<String> getEditingQuestion() async {
    try{
      return await FirebaseFirestore.instance.collection('passwort').doc('Bearbeitungspasswort').get(GetOptions(source: Source.serverAndCache)).then((DocumentSnapshot docSnap) => docSnap.data()['question']) ?? 'FEHLER';
    }catch(err){
      sendError(err.toString()+'\n in database > getEditingQuestion()');
      return 'FEHLER: '+err.toString();
    }
  }
  Future<bool> isEditingAllowed() async {
    try{
      return true; //ToDo: return (await SharedPreferences.getInstance()).getBool('Bearbeitungen erlaubt') ?? false;
    }catch(err){
      sendError(err.toString()+'\n in database > isEditingAllowed()');
      return false;
    }
  }
  Future<void> setEditingAllowed(bool value) async{
    try{
      final prefs = await SharedPreferences.getInstance();
      prefs.setBool('Bearbeitungen erlaubt', value ?? false);
    }catch(err){sendError(err.toString()+'\n in database > setEditingAllowed()');}
  }
  Future<bool> checkEditPassword(String word) async {
    try{
      return await FirebaseFirestore.instance.collection('passwort').doc('Bearbeitungspasswort').get(GetOptions(source: Source.serverAndCache))
          .then((DocumentSnapshot docSnap) => docSnap.data()['answer'].toString().toUpperCase() == word.toUpperCase());
    }catch(err){
      sendError(err.toString()+'\n in database > checkEditPassword()');
      return false;
    }
  }

  Future<Map<String,String>> getNotes() async {
    try{
      return await FirebaseFirestore.instance.collection('notes').doc('notes').get(GetOptions(source: Source.serverAndCache)).then((DocumentSnapshot docSnap) => docSnap.data().cast<String,String>());
    }catch(err){
      sendError(err.toString()+'\n in database > getNotes()');
      return {'ERROR: '+err.toString(): err.toString()};
    }
  }
  Future<Map<String,String>> getDatesOfNotes() async {
    try{
      return await FirebaseFirestore.instance.collection('notes').doc('date').get(GetOptions(source: Source.serverAndCache)).then((DocumentSnapshot docSnap) => docSnap.data().cast<String,String>());
    }catch(err){
      sendError(err.toString()+'\n in database > getDatesOfNotes()');
      return {'ERROR: '+err.toString(): err.toString()};
    }
  }
  void addOrEditNote(String title, String content, String date) async {
    try{
      FirebaseFirestore.instance.collection('notes').doc('notes').update({title: content});
      FirebaseFirestore.instance.collection('notes').doc('date').update({title: date});
    }catch(err){sendError(err.toString()+'\n in database > addOrEditNote()');}
  }
  void deleteNote(String title) {
    try{
      FirebaseFirestore.instance.collection('notes').doc('notes').update({title: FieldValue.delete()});
      FirebaseFirestore.instance.collection('notes').doc('date').update({title: FieldValue.delete()});
    }catch(err){sendError(err.toString()+'\n in database > removeNote()');}
  }

  Future<void> addSpiel(
    String namenNew,
    List<String> gruppenphaseNew,
    List<String> spielkategorieNew,
    int gruppengroesseMinNew,
    int gruppengroesseMaxNew,
    String gruppengroesseZusatzNew,
    String ortNew,
    String skizzeNew,
    int alterMinNew,
    int alterMaxNew,
    String alterZusatzNew,
    double dauerMinNew,
    double dauerMaxNew,
    String dauerZusatzNew,
    String materialienNew,
    String vorbereitungNew,
    String ablaufNew,
    String variantenNew,
    String ausserdemNew,
    bool gelikedNew,
    ) async {
      try{//vor den folgenden Zeilen steht jeweils kein "await", da sonst auf eine Verbindung zu Firestore gewartet wird, also im Flugmodus der Cache nicht aktualisiert wird (s. deleteSpiel())
        userSpiele.doc('gruppenphase').update({namenNew: gruppenphaseNew});
        userSpiele.doc('spielkategorie').update({namenNew: spielkategorieNew});
        userSpiele.doc('gruppengroesseMax').update({namenNew: gruppengroesseMaxNew});
        userSpiele.doc('gruppengroesseMin').update({namenNew: gruppengroesseMinNew});
        userSpiele.doc('gruppengroesseZusatz').update({namenNew: gruppengroesseZusatzNew});
        userSpiele.doc('ort').update({namenNew: ortNew});
        if(await userSpiele.doc('skizze').get(GetOptions(source: Source.cache)).then((DocumentSnapshot docSnap) => !docSnap.data().containsKey(namenNew))) userSpiele.doc('skizze').update({namenNew: skizzeNew});
        userSpiele.doc('alterMin').update({namenNew: alterMinNew});
        userSpiele.doc('alterMax').update({namenNew: alterMaxNew});
        userSpiele.doc('alterZusatz').update({namenNew: alterZusatzNew});
        userSpiele.doc('dauerMin').update({namenNew: dauerMinNew});
        userSpiele.doc('dauerMax').update({namenNew: dauerMaxNew});
        userSpiele.doc('dauerZusatz').update({namenNew: dauerZusatzNew});
        userSpiele.doc('materialien').update({namenNew: materialienNew});
        userSpiele.doc('vorbereitung').update({namenNew: vorbereitungNew});
        userSpiele.doc('ablauf').update({namenNew: ablaufNew});
        userSpiele.doc('varianten').update({namenNew: variantenNew});
        userSpiele.doc('ausserdem').update({namenNew: ausserdemNew});

        (await SharedPreferences.getInstance()).setBool(namenNew+'_geliked', gelikedNew);

        refreshHome();
      }catch(err){sendError(err.toString()+'\n in database > addSpiel()');}
  }
  Future<void> deleteSpiel(String name) async {
      try{//vor den folgenden Zeilen steht jeweils kein "await", da sonst auf eine Verbindung zu Firestore gewartet wird, also im Offline-Modus der Cache nicht aktualisiert wird (s. addSpiel())
        userSpiele.doc('gruppenphase').update({name: FieldValue.delete()});
        userSpiele.doc('spielkategorie').update({name: FieldValue.delete()});
        userSpiele.doc('gruppengroesseMax').update({name: FieldValue.delete()});
        userSpiele.doc('gruppengroesseMin').update({name: FieldValue.delete()});
        userSpiele.doc('gruppengroesseZusatz').update({name: FieldValue.delete()});
        userSpiele.doc('ort').update({name: FieldValue.delete()});
        userSpiele.doc('skizze').update({name: FieldValue.delete()});
        userSpiele.doc('alterMin').update({name: FieldValue.delete()});
        userSpiele.doc('alterMax').update({name: FieldValue.delete()});
        userSpiele.doc('alterZusatz').update({name: FieldValue.delete()});
        userSpiele.doc('dauerMin').update({name: FieldValue.delete()});
        userSpiele.doc('dauerMax').update({name: FieldValue.delete()});
        userSpiele.doc('dauerZusatz').update({name: FieldValue.delete()});
        userSpiele.doc('materialien').update({name: FieldValue.delete()});
        userSpiele.doc('vorbereitung').update({name: FieldValue.delete()});
        userSpiele.doc('ablauf').update({name: FieldValue.delete()});
        userSpiele.doc('varianten').update({name: FieldValue.delete()});
        userSpiele.doc('ausserdem').update({name: FieldValue.delete()});

        (await SharedPreferences.getInstance()).remove(name+'_geliked');

        refreshHome();
      }catch(err){sendError(err.toString()+'\n in database > deleteSpiel()');}
  }

  ///Die Daten des Chaches werden mit denen aus der Cloud aktualisiert, aber die Änderungen im Offline-Modus berücksichtigt.
  Future<void> syncCloud([BuildContext context]) async {
    try {
      final Connectivity _connectivity = Connectivity();
      ConnectivityResult _connection = (await _connectivity
          .checkConnectivity()) ?? ConnectivityResult.none;

      if (_connection == ConnectivityResult.none) { //wenn kein Internet verfügbar ist
        if(context != null)
          showDialog<void>(
              context: context,
              builder: (BuildContext context) =>
                      AlertDialog(
                        title: const Text('Internet'),
                        content: const Text(
                            'Du hast kein Internet.\nSynchronisation abgebrochen.'),
                        actions: [
                          TextButton(
                            child: Text('ok', style: TextStyle(
                                fontSize: 15, color: Colors.red)),
                            onPressed: () {
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      ));
      } else if (_connection == ConnectivityResult.mobile) { //wenn mobile Daten
        if(context != null)
          showDialog<void>(
              context: context,
              builder: (BuildContext bcontext) =>
                      AlertDialog(
                        title: const Text('Internet'),
                        content: const Text(
                            'Du bist mit mobilen Daten unterwegs.\nTrotzdem synchronisieren?'),
                        actions: [
                          TextButton(
                            child: const Text('Ja, fortfahren.', style: TextStyle(
                                fontSize: 15, color: Colors.green)),
                            onPressed: () async {
                              if(bcontext != null)
                                await _abfrageSyncDialog(context);
                              else//wenn context==null, also beim Starten der App
                                _syncCloudInEcht();//Syncro ohne visuelles Irgendwas
                              Navigator.pop(context);
                            },
                          ),
                          TextButton(
                            child: const Text('NEIN, abbrechen!', style: TextStyle(
                                fontSize: 15, color: Colors.red)),
                            onPressed: () {
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      ));
      }else if (_connection == ConnectivityResult.wifi) { //wenn mobile Daten NICHT erlaubt wurden oder kein Internet verfügbar ist
        if(context != null) {
          await _abfrageSyncDialog(context);
        }else//wenn context==null, also beim Starten der App
          await _syncCloudInEcht();//Syncro ohne visuelles Irgendwas
      }else{
        await showDialog<void>(
            context: context,
            builder: (BuildContext context) =>
                AlertDialog(title: const Text('ERROR'),content: const Text('Es konnte nicht erkannt werden, ob und wie Du mit dem Internet verbunden bist. Versuche es einfach nochmal')));
      }
    }catch(err){sendError(err.toString()+'\n in database > syncCloud()');}
  }
  
  Future<void> _abfrageSyncDialog(BuildContext context) async {
    await showDialog<void>(
        context: context,
        builder: (BuildContext context) =>
            AlertDialog(
              title: const Text('Synchronisierung'),
              content: FutureBuilder(
                future: _syncCloudInEcht(),
                builder: (BuildContext context,
                    AsyncSnapshot snapshot) {
                  try {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return ListTile(
                        title: const Text('Bitte warten. Der Vorgang läuft.'),
                        leading: HerbertCircularProgressIndicator(),
                      );
                    }else if (snapshot.connectionState ==
                        ConnectionState.done){
                      Navigator.pop(context);
                      return const Text('Alles supi!');
                    }else
                      return const Text(
                          'Irgendwas ist falsch gelaufen. Versuche es bitte noch einmal');
                  }catch(err){
                    sendError(err.toString()+'\n in database > syncCloud() > AlertDialog > FutureBuilder');
                    return Text('ERROR: ${err.toString()}');
                  }
                },
              ),
              actions: [
                ButtonBar(
                  children: [
                    TextButton(
                      child: Text('zurück', style: TextStyle(fontSize: 15)),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ],
            ));
  }
  
  ///Der eig. Synchronisationsvorgang. Die vorherige Methode ist nur zum Checken der Internetverbindung, wird aber von außen aufgerufen (d.h. ist die Hauptmethode)
  Future<void> _syncCloudInEcht() async {
    try{
      //print('hasPendingWrites: '+(await userSpiele.get(GetOptions(source: Source.cache))).metadata.hasPendingWrites.toString());
      if((await userSpiele.get(GetOptions(source: Source.cache))).metadata.hasPendingWrites)
        await userSpiele.firestore.waitForPendingWrites();
      //await userSpiele.firestore.clearPersistence();
      await userSpiele.get(GetOptions(source: Source.serverAndCache));
      //ToDO: ggf. Likedaten von gelöschten Spielen löschen, um Speicherplatz zu schonen (von Synchro nicht beachtet)
      if(refreshHome != null)
        refreshHome();
    }catch(err){sendError(err.toString()+'\n in database > _syncCloudInEcht()');}
  }

  ///Wenn print nicht mehr geht, weil das Handy an keine Konsole angeschlossen ist, kann man die Fehlermeldungen im Firestore lesen.
  Future<void> sendError(String err) async{
    try{
      if(await getFehlerWerdenHochgeladen() ?? false)
        FirebaseFirestore.instance.collection('ERRORS').doc('ERRORS').update({DateTime.now().toString(): err});
    }catch(err){
      //Tja, was soll man jetzt tun?
    }
  }
}
