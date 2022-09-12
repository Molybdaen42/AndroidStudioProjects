import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:jokispieleapp/herbert_progress_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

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

  ///Kodiert Strings, damit Firebase nicht über Schrägstriche, Punkte u.Ä. meckert
  String encodeS(String s) {
    if(s == null)
      return s;
    return s.replaceAll(".", "%PUNKT%")
        .replaceAll("\$", "%DOLLAR%")
        .replaceAll("#", "%HASHTAG%")
        .replaceAll("[", "%OPEN_BRACKET%")
        .replaceAll("]", "%CLOSED_BRACKET%")
        .replaceAll("/", "%SLASH%");
  }
  String decodeS(String s) {
    if(s == null)
      return s;
    return s.replaceAll("%PUNKT%", ".")
        .replaceAll("%DOLLAR%", "\$")
        .replaceAll("%HASHTAG%", "#")
        .replaceAll("%OPEN_BRACKET%", "[")
        .replaceAll("%CLOSED_BRACKET%", "]")
        .replaceAll("%SLASH%", "/");
  }
  List<String> encodeL(List<dynamic> l) {
    if(l == null)
      return l;
    return List<String>.generate(l.length, (index) => encodeS(l[index].toString()));
  }
  List<String> decodeL(List<dynamic> l) {
    if(l == null)
      return l;
    return List<String>.generate(l.length, (index) => decodeS(l[index].toString()));
  }
  Map<String,String> encodeM(Map<String,dynamic> m) {
    if(m == null)
      return m;
    return Map<String, String>.fromIterables(encodeL(List<String>.of(m.keys)), encodeL(List<String>.of(m.values.cast<String>())));
  }
  Map<String,String> decodeM(Map<String,dynamic> m) {
    if(m == null)
      return m;
    return Map<String, String>.fromIterables(decodeL(List<String>.of(m.keys)), decodeL(List<String>.of(m.values.cast<String>())));
  }

  ///Exportiert alle Spiele in mehrere Strings, die nach ablauf, alterMin etc. aufgeteilt sind.
  ///Z.B. für eine Sicherung der Datenbank geeignet.
  Future<Map<String,String>> export() async {
    try{
      final QuerySnapshot snap = await userSpiele.get();
      final List<QueryDocumentSnapshot> encodedData = snap.docs;
      Map<String,String> res = {};
      for (int i = 0; i < encodedData.length; i++) {
        Map<String,dynamic> data = encodedData[i].data() as Map<String,dynamic>;
        List<String> keys = List<String>.from(data.keys);
        keys.sort((a, b) {return a.toUpperCase().compareTo(b.toUpperCase());});
        String text = '';
        for (String key in keys)
          text += '$key:\n${data[key].toString()}\n\n\n';
        text = decodeS(text);
        res.addAll({encodedData[i].id: text});
      }
      return res;
    }catch(err){
      sendError(err.toString()+'\n in database > export()');
      return {'ERROR':err.toString()};
    }
  }

  ///Gibt die Gruppenphase(n) des gewählten Spiels zurück.
  Future<List<String>> gruppenphase(String key) async { //Liste => mehrere Gruppenphasen sind möglich
    try{ //List<dynamic> ohne cast<String>()
      dynamic liste = await userSpiele.doc('gruppenphase').get().then((DocumentSnapshot docSnap) => (docSnap.data() as Map<String,dynamic>)[encodeS(key)] ?? []);
      return decodeL(liste.cast<dynamic>());
    }catch(err){
      sendError(err.toString()+'\n in database > gruppenphase()');
      return [];
    }
  }
  Future<List<String>> spielkategorie(String key) async { //Liste => mehrere Gruppenphasen sind möglich
    try{
      dynamic liste = await userSpiele.doc('spielkategorie').get().then((DocumentSnapshot docSnap) => (docSnap.data() as Map<String,dynamic>)[encodeS(key)] ?? []);
      return decodeL(liste.cast<dynamic>());
    }catch(err){
      sendError(err.toString()+'\n in database > spielkategorie()');
      return [];
    }
  }
  Future<int> gruppengroesseMin(String key) async {
    try{
      dynamic data = await userSpiele.doc('gruppengroesseMin').get().then((DocumentSnapshot docSnap) => (docSnap.data() as Map<String,dynamic>)[encodeS(key)]);
      return data;
    }catch(err){
      sendError(err.toString()+'\n in database > gruppengroesseMin()');
      return 0;
    }
  }
  Future<int> gruppengroesseMax(String key) async {
    try{
      dynamic data = await userSpiele.doc('gruppengroesseMax').get().then((DocumentSnapshot docSnap) => (docSnap.data() as Map<String,dynamic>)[encodeS(key)]);
      return data;
    }catch(err){
      sendError(err.toString()+'\n in database > gruppengroesseMax()');
      return 0;
    }
  }
  Future<List<int>> gruppengroesseMinMax(String key) async {
    List<int> minmax = [0,0];
    await Future.wait([
      gruppengroesseMin(key).then((value) => minmax[0] = value),
      gruppengroesseMax(key).then((value) => minmax[1] = value),
    ]);
    return minmax;
  }
  Future<String> gruppengroesseZusatz(String key) async {
    try{
      dynamic data = await userSpiele.doc('gruppengroesseZusatz').get().then((DocumentSnapshot docSnap) => decodeS((docSnap.data() as Map<String,dynamic>)[encodeS(key)]));
      return data;
    }catch(err){
      sendError(err.toString()+'\n in database > gruppengroesseZusatz()');
      return '';
    }
  }
  Future<String> ort(String key) async {
    try{
      dynamic data = await userSpiele.doc('ort').get().then((DocumentSnapshot docSnap) => decodeS((docSnap.data() as Map<String,dynamic>)[encodeS(key)]));
      return data;
    }catch(err){
      sendError(err.toString()+'\n in database > ort()');
      return '';
    }
  }
  Future<int> alterMin(String key) async {
    try{
      dynamic data = await userSpiele.doc('alterMin').get().then((DocumentSnapshot docSnap) => (docSnap.data() as Map<String,dynamic>)[encodeS(key)]);
      return data;
    }catch(err){
      sendError(err.toString()+'\n in database > alterMin()');
      return 0;
    }
  }
  Future<int> alterMax(String key) async {
    try{
      dynamic data = await userSpiele.doc('alterMax').get().then((DocumentSnapshot docSnap) => (docSnap.data() as Map<String,dynamic>)[encodeS(key)]);
      return data;
    }catch(err){
      sendError(err.toString()+'\n in database > alterMax()');
      return 0;
    }
  }
  Future<List<int>> alterMinMax(String key) async {
    List<int> minmax = [0,0];
    await Future.wait([
      alterMin(key).then((value) => minmax[0] = value),
      alterMax(key).then((value) => minmax[1] = value),
    ]);
    return minmax;
  }
  Future<String> alterZusatz(String key) async {
    try{
      dynamic data = await userSpiele.doc('alterZusatz').get().then((DocumentSnapshot docSnap) => decodeS((docSnap.data() as Map<String,dynamic>)[encodeS(key)]));
      return data;
    }catch(err){
      sendError(err.toString()+'\n in database > alterZusatz()');
      return '';
    }
  }
  Future<int> dauerMin(String key) async { //oder lieber double?
    try{
      dynamic data = await userSpiele.doc('dauerMin').get().then((DocumentSnapshot docSnap) => (docSnap.data() as Map<String,dynamic>)[encodeS(key)]);
      return data;
    }catch(err){
      sendError(err.toString()+'\n in database > dauerMin()');
      return 0;
    }
  }
  Future<int> dauerMax(String key) async { //oder lieber double?
    try{
      dynamic data = await userSpiele.doc('dauerMax').get().then((DocumentSnapshot docSnap) => (docSnap.data() as Map<String,dynamic>)[encodeS(key)]);
      return data;
    }catch(err){
      sendError(err.toString()+'\n in database > dauerMax()');
      return 0;
    }
  }
  Future<List<int>> dauerMinMax(String key) async {
    List<int> minmax = [0,0];
    await Future.wait([
      dauerMin(key).then((value) => minmax[0] = value),
      dauerMax(key).then((value) => minmax[1] = value),
    ]);
    return minmax;
  }
  Future<String> dauerZusatz(String key) async {
    try{
      dynamic data = await userSpiele.doc('dauerZusatz').get().then((DocumentSnapshot docSnap) => decodeS((docSnap.data() as Map<String,dynamic>)[encodeS(key)]));
      return data;
    }catch(err){
      sendError(err.toString()+'\n in database > dauerZusatz()');
      return '';
    }
  }
  Future<String> materialien(String key) async {
    try{
      dynamic data = await userSpiele.doc('materialien').get().then((DocumentSnapshot docSnap) => decodeS((docSnap.data() as Map<String,dynamic>)[encodeS(key)]));
      return data;
    }catch(err){
      sendError(err.toString()+'\n in database > materialien()');
      return '';
    }
  }
  Future<String> vorbereitung(String key) async {
    try{
      dynamic data = await userSpiele.doc('vorbereitung').get().then((DocumentSnapshot docSnap) => decodeS((docSnap.data() as Map<String,dynamic>)[encodeS(key)]));
      return data;
    }catch(err){
      sendError(err.toString()+'\n in database > vorbereitung()');
      return '';
    }
  }
  Future<String> ablauf(String key) async {
    try{
      dynamic data = await userSpiele.doc('ablauf').get().then((DocumentSnapshot docSnap) => decodeS((docSnap.data() as Map<String,dynamic>)[encodeS(key)]));
      return data;
    }catch(err){
      sendError(err.toString()+'\n in database > ablauf()');
      return '';
    }
  }
  Future<String> varianten(String key) async {
    try{
      dynamic data = await userSpiele.doc('varianten').get().then((DocumentSnapshot docSnap) => decodeS((docSnap.data() as Map<String,dynamic>)[encodeS(key)]));
      return data;
    }catch(err){
      sendError(err.toString()+'\n in database > varianten()');
      return '';
    }
  }
  Future<String> ausserdem(String key) async {
    try{
      dynamic data = await userSpiele.doc('ausserdem').get().then((DocumentSnapshot docSnap) => decodeS((docSnap.data() as Map<String,dynamic>)[encodeS(key)]));
      return data;
    }catch(err){
      sendError(err.toString()+'\n in database > ausserdem()');
      return '';
    }
  }
  Future<String> skizze(String key) async {
    try {
    //  DocumentReference docRef = (await userSpiele.doc('skizze').get().then((DocumentSnapshot docSnap) => decodeS(docSnap.data()[encodeS(key)]))) as DocumentReference;
    //  if(docRef != null)
    //    return docRef.path;
    //  return '';
      dynamic data = await userSpiele.doc('skizze').get().then((DocumentSnapshot docSnap) => decodeS((docSnap.data() as Map<String,dynamic>)[encodeS(key)]));
      return data;
    }catch(err){
      sendError(err.toString()+'\n in database > skizze()');
      return '';
    }
  }

  Future<String> getEigeneNotizen(String key) async {
    try{
      return decodeS((await SharedPreferences.getInstance()).getString(encodeS(key+'_eigene_Notizen')) ?? '');
    }catch(err){
      sendError(err.toString()+'\n in database > getEigeneNotizen()');
      return '';
    }
  }
  Future<void> setEigeneNotizen(String key, String value) async {
    try{
      (await SharedPreferences.getInstance()).setString(encodeS(key+'_eigene_Notizen'), encodeS(value));
    }catch(err){
      sendError(err.toString()+'\n in database > setEigeneNotizen()');
    }
  }

  ///Gibt die Namen aller gespeicherten Spiele aus. Orientiert sich an den Einträgen bei 'ablauf'.
  Future<List<String>> getAlleNamen() async{
    try{
      if( ! await isOnline()) //falls offline
        return [];

      List<String> list = await userSpiele.doc('ablauf').get().then((DocumentSnapshot docSnap) => decodeL(List<String>.from((docSnap.data() as Map<String,dynamic>).keys.cast<String>())));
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
    /*try{
      List<String> res = [];
      List<List<dynamic>> alleListen = List<List<dynamic>>.from(await userSpiele.doc('gruppenphase').get().then((DocumentSnapshot docSnap) => docSnap.data().values));
      for(List<dynamic> einzelneListe in alleListen)
        for(String s in einzelneListe)
          if( !res.contains(s))
            res.add(s);
      res.sort((a, b) => a.toUpperCase().compareTo(b.toUpperCase()));
      return res;*/
      return ['Kennenlernphase','Macht und Kontrolle','Harmoniephase','Vertrauensphase','Abschiedsphase'];//festgesetzt, da es die einzigen sind, also keine neuen mehr hinzugefügt werden können müssen
    /*}catch(err){
      if(err.toString() != "[cloud_firestore/unavailable] The service is currently unavailable. This is a most likely a transient condition and may be corrected by retrying with a backoff.")
        sendError(err.toString()+'\n in database > getAlleGruppenphasen()');
      return [];
    }*/
  }
  ///Gibt die Namen aller Spielkategorien aus, die in den gespeicherten Spielen vorkommen.
  Future<List<String>> getAlleSpielkategorien() async {
    try{
      if( ! await isOnline()) //falls offline
        return [];

      List<String> res = [];
      List<List<dynamic>> alleListen = List<List<dynamic>>.from(await userSpiele.doc('spielkategorie').get().then((DocumentSnapshot docSnap) => (docSnap.data() as Map<String,dynamic>).values));
      for(List<dynamic> einzelneListe in alleListen)
        for(String sEncoded in einzelneListe) {
          String sDecoded = decodeS(sEncoded);
          if (!res.contains(sDecoded))
            res.add(sDecoded);
        }
      res.sort((a, b) => a.toUpperCase().compareTo(b.toUpperCase()));
      return res;
    }catch(err){
      if(err.toString() != "[cloud_firestore/unavailable] The service is currently unavailable. This is a most likely a transient condition and may be corrected by retrying with a backoff.")
        sendError(err.toString()+'\n in database > getAlleSpielkategorien()');
      return [];
    }
  }

  ///Prüft, ob der String string irgendwo im Spiel key enthalten ist
  Future<bool> contains(String key, String string) async {
    try{
      if (key.toUpperCase().contains(string))                               return true;
      if ((await ablauf(key)).toUpperCase().contains(string))               return true;
      if ((await vorbereitung(key)).toUpperCase().contains(string))         return true;
      if ((await ausserdem(key)).toUpperCase().contains(string))            return true;
      if ((await ort(key)).toUpperCase().contains(string))                  return true;
      if ((await materialien(key)).toUpperCase().contains(string))          return true;
      if ((await gruppengroesseZusatz(key)).toUpperCase().contains(string)) return true;
      if ((await alterZusatz(key)).toUpperCase().contains(string))          return true;
      if ((await dauerZusatz(key)).toUpperCase().contains(string))          return true;
      if ((await varianten(key)).toUpperCase().contains(string))            return true;
      return false;
    }catch(err){
      sendError(err.toString()+'\n in database > contains()');
      return false;
    }
  }

  ///Die Fragen aus dem Herbert-Quiz. return Future<Map<String,Map<String,bool>>>
  Future<Map<String,dynamic>> getQuizfragen() async {
    try{
      Map<String,dynamic> data = await FirebaseFirestore.instance.collection('Quiz').doc('Fragen').get(GetOptions(source: Source.serverAndCache)).then((DocumentSnapshot docSnap) => docSnap.data() as Map<String,dynamic>);
      return data;
    }catch(err){
      sendError(err.toString()+'\n in database > getQuizfragen()');
      return {};
    }
  }

  ///Gibt den Status des Like-Zustandes des gewählten Spiels zurück
  Future<bool> isPinned(String key) async {
    try{
      return (await SharedPreferences.getInstance()).getBool(encodeS(key+'_geliked')) ?? false;
    }catch(err){
      sendError(err.toString()+'\n in database > isPinned()');
      return false;
    }
  }

  Future<void> setPinned(String key, bool value) async{
    try{
      await (await SharedPreferences.getInstance()).setBool(encodeS(key+'_geliked'), value ?? false);
    }catch(err){sendError(err.toString()+'\n in database > setPinned()');}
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
      if(await isOnline()) {
        dynamic data = await FirebaseFirestore.instance.collection('passwort').doc('Bearbeitungspasswort').get().then((DocumentSnapshot docSnap) => decodeS((docSnap.data() as  Map<String,dynamic>)['question'])) ?? 'FEHLER';
        return data;
      }else
        return 'Du bist offline. Schaffe dir eine Flat an oder besuche das nächste Museum mit freiem WLAN.';
    }catch(err){
      sendError(err.toString()+'\n in database > getEditingQuestion()');
      return 'FEHLER: '+err.toString();
    }
  }
  Future<bool> isEditingAllowed() async {
    try{
      //return true;
      return (await SharedPreferences.getInstance()).getBool('Bearbeitungen erlaubt') ?? false;
    }catch(err){
      sendError(err.toString()+'\n in database > isEditingAllowed()');
      return false;
    }
  }
  Future<void> setEditingAllowed(bool value) async{
    try{
      final prefs = await SharedPreferences.getInstance();
      prefs.setBool('Bearbeitungen erlaubt', value ?? false);
      if(refreshHome != null)
        refreshHome();
    }catch(err){sendError(err.toString()+'\n in database > setEditingAllowed()');}
  }
  Future<bool> checkEditPassword(String word) async {
    try{
      if( ! await isOnline()) //falls offline
        return false;

      dynamic data = await FirebaseFirestore.instance.collection('passwort').doc('Bearbeitungspasswort').get()
          .then((DocumentSnapshot docSnap) => decodeS((docSnap.data() as  Map<String,dynamic>)['answer'].toString()).toUpperCase() == word.toUpperCase());
      return data;
    }catch(err){
      sendError(err.toString()+'\n in database > checkEditPassword()');
      return false;
    }
  }
  /// Der Timer verhindert zu viele Versuche bei der Eingabe vom Passwort direkt hintereinander
  Future<void> resetEditingTimer() async{
    try{
      (await SharedPreferences.getInstance()).setString('editing timer: you have to wait until',
          DateTime.now().toIso8601String());
    }catch(err){sendError(err.toString()+'\n in database > resetEditingTimer()');}
  }
  /// Der Timer verhindert zu viele Versuche bei der Eingabe vom Passwort direkt hintereinander
  Future<void> setEditingTimerToNextValue() async{
    try{
      final prefs = await SharedPreferences.getInstance();
      int delaySec = prefs.getInt('editing timer: delay in seconds') ?? 0;
      // Erhöht den letzten Timer auf ca. das Doppelte
      delaySec = 2 * delaySec + 1;
      prefs.setInt('editing timer: delay in seconds', delaySec);
      prefs.setString('editing timer: you have to wait until',
          DateTime.now().add(Duration(seconds: delaySec)).toIso8601String());
    }catch(err){sendError(err.toString()+'\n in database > setEditingTimerToNextValue()');}
  }
  /// Der Timer verhindert zu viele Versuche bei der Eingabe vom Passwort direkt hintereinander
  Future<int> getEditingTimer() async {
    try{
      DateTime now = DateTime.now();
      DateTime time = DateTime.tryParse((await SharedPreferences.getInstance()).getString('editing timer: you have to wait until'))
          ?? now;
      return time.isAfter(now)
          ? time.difference(now).inSeconds
          : 0;
    }catch(err){
      sendError(err.toString()+'\n in database > getEditingTimer()');
      return 0;
    }
  }
  /// Der Timer verhindert zu viele Versuche bei der Eingabe vom Passwort direkt hintereinander
  Future<bool> editingTimerSaysOK() async {
    try{
      return await getEditingTimer() == 0; // if (time <= now)
    }catch(err){
      sendError(err.toString()+'\n in database > editingTimerSaysOK()');
      return true;
    }
  }

  Future<Map<String,String>> getNotes() async {
    try{
      if( ! await isOnline()) //falls offline
        return {};

      Map<String,dynamic> data = await FirebaseFirestore.instance.collection('notes').doc('notes').get().then((DocumentSnapshot docSnap) => decodeM(docSnap.data() as Map<String,dynamic> ?? []));
      return data;
    }catch(err){
      sendError(err.toString()+'\n in database > getNotes()');
      return {'ERROR: '+err.toString(): err.toString()};
    }
  }
  Future<Map<String,String>> getDatesOfNotes() async {
    try{
      if( ! await isOnline()) //falls offline
        return {};

      Map<String,dynamic> data = await FirebaseFirestore.instance.collection('notes').doc('date').get().then((DocumentSnapshot docSnap) => decodeM(docSnap.data() as Map<String,dynamic> ?? []));
      return data;
    }catch(err){
      sendError(err.toString()+'\n in database > getDatesOfNotes()');
      return {'ERROR: '+err.toString(): err.toString()};
    }
  }
  void addOrEditNote(String title, String content, String date) async {
    try{
      FirebaseFirestore.instance.collection('notes').doc('notes').update({encodeS(title): encodeS(content)});
      FirebaseFirestore.instance.collection('notes').doc('date').update({encodeS(title): encodeS(date)});
    }catch(err){sendError(err.toString()+'\n in database > addOrEditNote()');}
  }
  void deleteNote(String title) async {
    try{
      FirebaseFirestore.instance.collection('notes').doc('notes').update({encodeS(title): FieldValue.delete()});
      FirebaseFirestore.instance.collection('notes').doc('date').update({encodeS(title): FieldValue.delete()});
    }catch(err){sendError(err.toString()+'\n in database > removeNote() while removing '+title);}
  }

  /// Gibt den zuletzt gespeicherten Entwurf aus. Wenn keiner existiert, wird eine leere Map ausgegeben.
  /// async type
  /// return: Map<String,dynamic>
  Future<Map<String,dynamic>> getEntwurfNeuesSpiel() async {
    try{
      return json.decode((await SharedPreferences.getInstance()).getString('entwurf') ?? '{}');
    }catch(err){
      sendError(err.toString()+'\n in database > getEntwurfNeuesSpiel()');
      return {};
    }
  }

  Future<void> setEntwurfNeuesSpiel(Map<String,dynamic> value) async {
    try{
      if (value != null)
        return (await SharedPreferences.getInstance()).setString('entwurf',json.encode(value));
      else
        (await SharedPreferences.getInstance()).remove('entwurf');
    }catch(err){
      sendError(err.toString()+'\n in database > setEntwurfNeuesSpiel()');
    }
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
    int dauerMinNew,
    int dauerMaxNew,
    String dauerZusatzNew,
    String materialienNew,
    String vorbereitungNew,
    String ablaufNew,
    String variantenNew,
    String ausserdemNew,
    String eigeneNotizenNew,
    bool gelikedNew,
    ) async {
      try{//vor den folgenden Zeilen steht jeweils kein "await", da sonst auf eine Verbindung zu Firestore gewartet wird, also im Flugmodus der Cache nicht aktualisiert wird (s. deleteSpiel())
        userSpiele.doc('gruppenphase').update({encodeS(namenNew): encodeL(gruppenphaseNew)});
        userSpiele.doc('spielkategorie').update({encodeS(namenNew): encodeL(spielkategorieNew)});
        userSpiele.doc('gruppengroesseMax').update({encodeS(namenNew): gruppengroesseMaxNew});
        userSpiele.doc('gruppengroesseMin').update({encodeS(namenNew): gruppengroesseMinNew});
        userSpiele.doc('gruppengroesseZusatz').update({encodeS(namenNew): encodeS(gruppengroesseZusatzNew)});
        userSpiele.doc('ort').update({encodeS(namenNew): encodeS(ortNew)});
        if(await userSpiele.doc('skizze').get().then((DocumentSnapshot docSnap) => !(docSnap.data() as Map<String,dynamic>).containsKey(namenNew))) userSpiele.doc('skizze').update({encodeS(namenNew): encodeS(skizzeNew)});
        userSpiele.doc('alterMin').update({encodeS(namenNew): alterMinNew});
        userSpiele.doc('alterMax').update({encodeS(namenNew): alterMaxNew});
        userSpiele.doc('alterZusatz').update({encodeS(namenNew): encodeS(alterZusatzNew)});
        userSpiele.doc('dauerMin').update({encodeS(namenNew): dauerMinNew});
        userSpiele.doc('dauerMax').update({encodeS(namenNew): dauerMaxNew});
        userSpiele.doc('dauerZusatz').update({encodeS(namenNew): encodeS(dauerZusatzNew)});
        userSpiele.doc('materialien').update({encodeS(namenNew): encodeS(materialienNew)});
        userSpiele.doc('vorbereitung').update({encodeS(namenNew): encodeS(vorbereitungNew)});
        userSpiele.doc('ablauf').update({encodeS(namenNew): encodeS(ablaufNew)});
        userSpiele.doc('varianten').update({encodeS(namenNew): encodeS(variantenNew)});
        userSpiele.doc('ausserdem').update({encodeS(namenNew): encodeS(ausserdemNew)});

        setEigeneNotizen(namenNew, eigeneNotizenNew);
        setPinned(namenNew, gelikedNew);

        if(refreshHome != null)
          refreshHome();
      }catch(err){sendError(err.toString()+'\n in database > addSpiel()');}
  }
  Future<void> deleteSpiel(String name) async {
      try{//vor den folgenden Zeilen steht jeweils kein "await", da sonst auf eine Verbindung zu Firestore gewartet wird, also im Offline-Modus der Cache nicht aktualisiert wird (s. addSpiel())
        userSpiele.doc('gruppenphase').update({encodeS(name): FieldValue.delete()});
        userSpiele.doc('spielkategorie').update({encodeS(name): FieldValue.delete()});
        userSpiele.doc('gruppengroesseMax').update({encodeS(name): FieldValue.delete()});
        userSpiele.doc('gruppengroesseMin').update({encodeS(name): FieldValue.delete()});
        userSpiele.doc('gruppengroesseZusatz').update({encodeS(name): FieldValue.delete()});
        userSpiele.doc('ort').update({encodeS(name): FieldValue.delete()});
        userSpiele.doc('skizze').update({encodeS(name): FieldValue.delete()});
        userSpiele.doc('alterMin').update({encodeS(name): FieldValue.delete()});
        userSpiele.doc('alterMax').update({encodeS(name): FieldValue.delete()});
        userSpiele.doc('alterZusatz').update({encodeS(name): FieldValue.delete()});
        userSpiele.doc('dauerMin').update({encodeS(name): FieldValue.delete()});
        userSpiele.doc('dauerMax').update({encodeS(name): FieldValue.delete()});
        userSpiele.doc('dauerZusatz').update({encodeS(name): FieldValue.delete()});
        userSpiele.doc('materialien').update({encodeS(name): FieldValue.delete()});
        userSpiele.doc('vorbereitung').update({encodeS(name): FieldValue.delete()});
        userSpiele.doc('ablauf').update({encodeS(name): FieldValue.delete()});
        userSpiele.doc('varianten').update({encodeS(name): FieldValue.delete()});
        userSpiele.doc('ausserdem').update({encodeS(name): FieldValue.delete()});

        (await SharedPreferences.getInstance()).remove(encodeS(name+'_geliked'));
        (await SharedPreferences.getInstance()).remove(encodeS(name+'_eigene_Notizen'));

        if(refreshHome != null)
          refreshHome();
      }catch(err){sendError(err.toString()+'\n in database > deleteSpiel()');}
  }

  Future<bool> isOnline() async {
    try {
      return ((await Connectivity().checkConnectivity()) ?? ConnectivityResult.none) != ConnectivityResult.none;
    }catch(err){
      sendError(err.toString()+'\n in database > isOnline()');
      return false;
    }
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
      //print('hasPendingWrites: '+(await userSpiele.get()).metadata.hasPendingWrites.toString());
      //if((await userSpiele.get()).metadata.hasPendingWrites)
      //  await userSpiele.firestore.waitForPendingWrites();
      //await userSpiele.firestore.clearPersistence();
      //await userSpiele.get();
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
