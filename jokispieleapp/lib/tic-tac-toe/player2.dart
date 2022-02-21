import 'dart:math';

import 'package:jokispieleapp/database.dart';
import 'package:jokispieleapp/tic-tac-toe/game_engine.dart';
import 'package:jokispieleapp/zeug.dart';

void player2_move_intelligent() async {
  try{
    GameEngine engine = GameEngine();
    final List<int> fields = List<int>.generate(9, (int index) => engine.board.getValue(index));
    if (canWin(fields,engine,2)){
      // Zug wurde schon ausgeführt

    } else if (canWin(fields,engine,1)){
      // Zug wurde schon ausgeführt

    } else if (isEqual(fields,[0,0,0, 0,1,0, 0,0,0])){
      engine.trymove([0,2,6,8][Random().nextInt(4)]); // Ecke

    } else if (isEqual(fields,[1,0,0, 0,0,0, 0,0,0])
        || isEqual(fields,[0,0,1, 0,0,0, 0,0,0])
        || isEqual(fields,[0,0,0, 0,0,0, 1,0,0])
        || isEqual(fields,[0,0,0, 0,0,0, 0,0,1])) {
      engine.trymove(4); // Mitte

    } else if (isEqual(fields,[2,0,0, 0,1,0, 0,0,1])
            || isEqual(fields,[1,0,0, 0,1,0, 0,0,2])) {
      engine.trymove([2,6][Random().nextInt(2)]);

    } else if (isEqual(fields,[0,0,2, 0,1,0, 1,0,0])
            || isEqual(fields,[0,0,1, 0,1,0, 2,0,0])) {
      engine.trymove([0,8][Random().nextInt(2)]);

    } else if (isEqual(fields,[1,0,0, 0,2,0, 0,0,1])
            || isEqual(fields,[0,0,1, 0,2,0, 1,0,0])) {
      List<int> moves = [1,3,5,7];
      moves.shuffle();
      for (int index in moves) {
        engine.trymove(index);
        return;
      }

    } else {
      player2_move_random();
    }
  }catch(err){DatabaseSpiele().sendError(err.toString()+'\n in tic-tac-toe/player2 > player2_move_intelligent()');}
}

void player2_move_random() async {
  try{
    GameEngine engine = GameEngine();

    List<int> possiblemoves = [0,1,2,3,4,5,6,7,8];
    possiblemoves.shuffle();

    for(int move in possiblemoves){
      if (engine.trymove(move)){
        // Der Zug wurde akzeptiert => Wir müssen die verbleibenden Möglichkeiten nicht mehr ausprobieren.
        return;
      }
    }
  }catch(err){DatabaseSpiele().sendError(err.toString()+'\n in tic-tac-toe/player2 > player2_move_random()');}
}

/// Wenn player in diesem Zug gewinnen kann, wählt player2 diese und returnt true.
bool canWin(final List<int> fields,final GameEngine engine, final int player){
  try{
    for (int x = 0; x < 3; x++){
      //Checkt Spalte x
      int here = -1;
      for (int y = 0; y < 3; y++){
        if (fields[3*y+x] == 0) { // Eine unbesetzte Stelle ist gut, eine zweite nicht mehr
          if (here == -1)
            here = 3*y+x;
          else {
            here = -1;
            break;
          }
        } else if (fields[3*y+x] != player) { // Beim Gegner blockiert
          here = -1;
          break;
        }
      }
      if (here != -1) {
        engine.trymove(here);
        return true;
      }
    }

    for (int y = 0; y < 3; y++){
      //Checkt Zeile y
      int here = -1;
      for (int x = 0; x < 3; x++){
        if (fields[3*y+x] == 0) { // Eine unbesetzte Stelle ist gut, eine zweite nicht mehr
          if (here == -1)
            here = 3*y+x;
          else {
            here = -1;
            break;
          }
        } else if (fields[3*y+x] != player) { // Beim Gegner blockiert
          here = -1;
          break;
        }
      }
      if (here != -1) {
        engine.trymove(here);
        return true;
      }
    }

    //Checkt Diagonalen
    if (fields[4] == 0){
      if ((fields[0] == player && fields[8] == player)    // Hauptdiagonale
        ||(fields[6] == player && fields[2] == player)) { // Gegendiagonale
        engine.trymove(4);
        return true;
      }
    }
    else if (fields[4] == player) {
      // Hauptdiagonale
      if (fields[0] == 0 && fields[8] == player) {
        engine.trymove(0);
        return true;
      }else if (fields[0] == player && fields[8] == 0){
        engine.trymove(8);
        return true;
      // Gegendiagonale
      } else if(fields[6] == 0 && fields[2] == player){
        engine.trymove(6);
        return true;
      } else if(fields[6] == player && fields[2] == 0){
        engine.trymove(2);
        return true;
      }
    }
    return false;
  }catch(err){DatabaseSpiele().sendError(err.toString()+'\n in tic-tac-toe/player2 > canWin()');return false;}
}