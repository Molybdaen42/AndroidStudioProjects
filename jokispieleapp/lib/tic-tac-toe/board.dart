import 'package:flutter/material.dart';
import 'package:jokispieleapp/tic-tac-toe/game_engine.dart';
import 'package:jokispieleapp/database.dart';

class Board extends StatefulWidget {
  final DatabaseSpiele database = DatabaseSpiele();
  /*//final GameEngine engine;
  Board({/*required this.engine,*/ Key? key}) : super(key: key);*/

  // Das Spielbrett
  List<Field> fields = [];
  final double size = 180;
  
  void reset() {
    try{
      if (fields.isEmpty) { // beim ersten Aufruf
        for (int i = 0; i < 9; i++) {
          fields.add(Field(index: i, size: size / 3));
        }
      } else { // bei einem späteren Aufruf
        for (Field field in fields) {
          field.set(0);
        }
      }
    }catch(err){database.sendError(err.toString()+'\n in tic-tac-toe/board > Board > reset()');}
  }

  int getValue(int index){
    try{
      return fields[index].getValue();
    }catch(err){database.sendError(err.toString()+'\n in tic-tac-toe/board > Board > getValue()');return -1;}
  }

  void set(int index, int value){
    try{
      fields[index].set(value);
    }catch(err){database.sendError(err.toString()+'\n in tic-tac-toe/board > Board > set()');}
  }

  @override
  _BoardState createState() => _BoardState();
}

class _BoardState extends State<Board> {
  @override
  Widget build(BuildContext context) {
    try{
      double spacing = 8.0;
      return SizedBox.square(
        dimension: widget.size + 2*spacing + 40,
        child: GridView.count(
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3, crossAxisSpacing: spacing, mainAxisSpacing: spacing, childAspectRatio: 1,
          children: widget.fields,
        ),
      );
    }catch(err){widget.database.sendError(err.toString()+'\n in tic-tac-toe/board > Board > build()');return Text(err.toString());}
  }
}



class Field extends StatefulWidget {
  final DatabaseSpiele database = DatabaseSpiele();
  final int index;
  int value = 0;
  VoidCallback update = (){}; //Callback
  //final GameEngine engine;
  final double size;
  Field({@required this.index, this.size=60, /*@required this.engine,*/});

  void set(int newValue){
    try{
      value = newValue;
      update();
    }catch(err){database.sendError(err.toString()+'\n in tic-tac-toe/board > Field > set()');}
  }

  int getValue(){
    return value;
  }

  @override
  _FieldState createState() => _FieldState();
}

class _FieldState extends State<Field> {
  @override
  void initState() {
    // init Callback-Funktion, um das Feld upzudaten
    widget.update = () {
      try {
        setState(() {});
      } catch (err) {}
    };
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    try{
      Icon icon;
      switch(widget.value){
        case 0: //noch nicht besetzt
          icon = Icon(IconData(0));
          break;
        case 1: //Player 1
          icon = Icon(Icons.clear_outlined,/*color: Color.fromRGBO(0xA8,0xA4,0x14,1)*/);
          break;
        case 2: //Player 2
          icon = Icon(Icons.circle_outlined,/*color: Color.fromRGBO(0xBA,0x1E,0x28,1)*/);
          break;
        default:
          icon = Icon(Icons.error);
      }
      return Container(
        color: Color.fromRGBO(0x3B,0xA4,0xDB,1),
        child: IconButton(
          alignment: Alignment.topLeft,
          splashColor: Colors.blueAccent,
          splashRadius: widget.size/2+13,
          tooltip: 'Feld ${widget.index}',
          iconSize: widget.size,
          icon: icon,
          onPressed: () => GameEngine().clicked(widget.index),
        ),
      );
    }catch(err){widget.database.sendError(err.toString()+'\n in tic-tac-toe/board > Field > build()');return Text(err.toString());}
  }
}
