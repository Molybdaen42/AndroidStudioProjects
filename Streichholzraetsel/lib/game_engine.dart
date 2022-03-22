
import 'dart:math';

import 'package:flutter/material.dart';

import 'displays.dart';

/// Die Game-Engine wird nur einmal erzeugt. Bei einem erneuten Aufruf wird die erste Instanz zurückgegeben
class GameEngine {
  Function winning_message = (){}, update = (){};
  final List<SevenSegmentDisplay> zahlen = List<SevenSegmentDisplay>.generate(3, (index) => SevenSegmentDisplay(index));
  final TwoSegmentDisplay operation = const TwoSegmentDisplay();
  //final ... storage = ...;

  // Initialisierungsgedöns
  GameEngine._privateConstructor() {
    reset();
  }
  static GameEngine _instance = GameEngine._privateConstructor(); //Singelton-Klasse (kann nur einmal angelegt werden)
  factory GameEngine() {
    return _instance;
  }


  /// Neustart des Spiels
  void reset() {
    final Op op = Op.values[Random().nextInt(Op.values.length)];
    int num1, num2;
    do {
      num1 = moeglicheZahlen[Random().nextInt(moeglicheZahlen.length)];
      num2 = moeglicheZahlen[Random().nextInt(moeglicheZahlen.length)];
    } while ( !isLegit(num1,op,num2) );

    zahlen[0].reset(num1);
    zahlen[1].reset(num2);
    operation.reset(op);
    zahlen[3].reset(comp(num1, op, num2));
  }

  int comp(int num1, Op op, int num2){
    if (num1.isNaN || num2.isNaN) return num1;

    switch(op){
      case Op.add:
        return num1 + num2;

      case Op.sub:
        int res = num2 - num1;
        if (res == -10) return double.nan.toInt(); // -10 kann nicht mit zwei 7-Segment-Displays dargestellt werden
        return res;

      case Op.mul:
        int res = num1 * num2;
        if (res > 99) return double.nan.toInt(); // Das Produkt ist dreistellig
        return res;

      case Op.div:
        if (num1 % num2 != 0) return double.nan.toInt(); // num2 ist kein Teiler von num1, d.h. num1 / num2 ist keine ganze Zahl
        return num1 ~/ num2;
    }
  }

  bool isLegit(int num1, Op op, int num2){
    switch(op){
      case Op.mul:
        return num1 * num2 < 100; // Das Produkt ist ein- oder zweistellig
      case Op.div:
        return num1 % num2 == 0; // num2 ist ein Teiler von num1, d.h. num1 / num2 ist eine ganze Zahl
      case Op.sub:
        return num2 - num1 != -10;
      default:
        return true; // Bei + ist jede Zahl erlaubt
    }
  }

  ///Wenn ein Feld angeklickt wurde.
  ///player == 1: -> weitergeleitet
  ///player == 2 und Mensch -> weitergeleitet
  void clicked(int index){
      if (player == 1 || (player == 2 && player2_isComputer == 0)){ // Mensch ist dran, also alles rechtens
        trymove(index);
      }
  }

  /// returns:
  ///     0 if move is illegal
  ///     1 if move is legal
  /// legal -> move is played
  bool trymove(int index) {
      if (board.getValue(index) != 0) { // das Feld ist bereits besetzt
        return false;
      }
      board.set(index,player);
      if (won()){ //Spiel zuende
        winning_message(player);
        player = 0;
      } else if (remis()) { // Spiel zuende
        winning_message(0);
        player = 0;
      } else { // Spiel noch nicht zuende
        next();
      }
      update(); // Zeigt den aktuellen Spieler auf dem Bildschirm an
      return true;
  }

  /// Checkt, ob das Rätsel gelöst ist
  bool won(){

      return false;
  }


  Widget show() {
    double spacing = 8.0;
    return SizedBox.square(
      dimension: size + 2*spacing + 40,
      child: GridView.count(
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 3, crossAxisSpacing: spacing, mainAxisSpacing: spacing, childAspectRatio: 1,
        children: ,
      ),
    );
  }

}
