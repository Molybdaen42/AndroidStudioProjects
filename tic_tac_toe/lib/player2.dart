import 'package:tic_tac_toe/game_engine.dart';

void player2_move_intelligent() async {
  GameEngine engine = GameEngine();
  List<int> felder = List<int>.generate(9, (int index) => engine.board.getValue(index));
  if (isEqual(felder,[0,0,0,
                      0,1,0,
                      0,0,0])){
    engine.trymove(0); // Ecke
  } else if (isEqual(felder,[1,0,0, 0,0,0, 0,0,0]) || isEqual(felder,[0,0,1, 0,0,0, 0,0,0]) || isEqual(felder,[0,0,0, 0,0,0, 1,0,0]) || isEqual(felder,[0,0,0, 0,0,0, 0,0,1])) {
    engine.trymove(4); // Mitte
  } else {
    player2_move_random(); // ToDo: ausbessern
  }
}

bool isEqual(List<dynamic> a, List<dynamic> b){
  int len = a.length;
  if (b.length != len)
    return false;
  for (int i = 0; i < len; i++){
    if (a[i] != b[i])
      return false;
  }
  return true;
}

void player2_move_random() async {
  GameEngine engine = GameEngine();

  List<int> possiblemoves = [0,1,2,3,4,5,6,7,8];
  possiblemoves.shuffle();

  for(int move in possiblemoves){
    if (engine.trymove(move)){
      // Der Zug wurde akzeptiert => Wir müssen die verbleibenden Möglichkeiten nicht mehr ausprobieren.
      return;
    }
  }
}