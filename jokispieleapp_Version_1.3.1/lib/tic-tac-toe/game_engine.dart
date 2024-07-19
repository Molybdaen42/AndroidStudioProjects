
import 'package:flutter/material.dart';
import 'package:jokispieleapp/database.dart';

import 'board.dart';
import 'player2.dart';

/// Die Game-Engine wird nur einmal erzeugt. Bei einem erneuten Aufruf wird die erste Instanz zurückgegeben
class GameEngine {
  int player = 1; // Der Spieler, der gerade an der Reihe ist.
  int player2_isComputer = 1; // Standard: Noob-Computer
  Function winning_message = (){}, update = (){};
  final DatabaseSpiele database = DatabaseSpiele();
  final Board board = Board();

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
    try{
      player = 1;
      board.reset();
    }catch(err){database.sendError(err.toString()+'\n in tic-tac-toe/game_engine > GameEngine > reset()');}
  }

  ///Wenn ein Feld angeklickt wurde.
  ///player == 1: -> weitergeleitet
  ///player == 2 und Mensch -> weitergeleitet
  void clicked(int index){
    try{
      if (player == 1 || (player == 2 && player2_isComputer == 0)){ // Mensch ist dran, also alles rechtens
        trymove(index);
      }
    }catch(err){database.sendError(err.toString()+'\n in tic-tac-toe/game_engine > GameEngine > clicked()');}
  }

  /// returns:
  ///     0 if move is illegal
  ///     1 if move is legal
  /// legal -> move is played
  bool trymove(int index) {
    try{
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
    }catch(err){database.sendError(err.toString()+'\n in tic-tac-toe/game_engine > GameEngine > trymove()');return false;}
  }

  ///Checkt, ob der gerade aktive Spieler 3 in einer Reihe, Zeile oder Diagonalen hat.
  bool won(){
    try {
      for (int x = 0; x < 3; x++) {
        //Checkt Spalte x
        bool fertig = true;
        for (int y = 0; y < 3; y++) {
          if (board.getValue(3 * y + x) !=
              player) { // muss logischerweise nur nach dem Spieler checken, der gerade am Zug war
            fertig = false;
            break;
          }
        }
        if (fertig) {
          return true;
        }
      }
      for (int y = 0; y < 3; y++) {
        //Checkt Spalte y
        bool fertig = true;
        for (int x = 0; x < 3; x++) {
          if (board.getValue(3 * y + x) !=
              player) { // muss logischerweise nur nach dem Spieler checken, der gerade am Zug war
            fertig = false;
            break;
          }
        }
        if (fertig) {
          return true;
        }
      }
      //Checkt Diagonalen
      if (board.getValue(4) != player) {
        return false;
      } else if (board.getValue(0) == player &&
          board.getValue(8) == player) { // Hauptdiagonale
        return true;
      } else if (board.getValue(6) == player &&
          board.getValue(2) == player) { // Gegendiagonale
        return true;
      }
      return false;
    }catch(err){database.sendError(err.toString()+'\n in tic-tac-toe/game_engine > GameEngine > won()');return false;}
  }

  /// Sind alle Felder bereits angeklickt, d.h. das Spiel ist unentschieden ausgegangen?
  bool remis(){
    try{
      for (int i = 0; i < 9; i++) {
        if (board.getValue(i) == 0){
          return false;
        }
      }
      return true;
    }catch(err){database.sendError(err.toString()+'\n in tic-tac-toe/game_engine > GameEngine > remis()');return false;}
  }

  void next(){
    try{
      if (player == 2){
        player = 1;
      } else {
        player = 2;
        // falls player2 ein Computer ist:
        if (player2_isComputer == 1){
          player2_move_random();
        } else if (player2_isComputer == 2){
          player2_move_intelligent();
        }
      }
    }catch(err){database.sendError(err.toString()+'\n in tic-tac-toe/game_engine > GameEngine > next()');}
  }

  ///Wechselt zwischen Computer und Menschen als zweitem Spieler
  void changeP2(){
    player2_isComputer = (player2_isComputer + 1) % 3;
    if (player == 2 && player2_isComputer == 1) { // Wenn Herbert (also nun der Computer) dran ist, muss er einen Zug machen.
      player2_move_random();
    }
  }


  Widget show() {
    return board;
  }

}
