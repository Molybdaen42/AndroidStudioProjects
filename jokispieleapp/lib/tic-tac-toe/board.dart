import 'package:flutter/material.dart';
import 'package:jokispieleapp/tic-tac-toe/game_engine.dart';

class Board extends StatefulWidget {
  /*//final GameEngine engine;
  Board({/*required this.engine,*/ Key? key}) : super(key: key);*/

  // Das Spielbrett
  List<Field> fields = [];
  final double size = 180;
  
  void reset() {
    if (fields.isEmpty) { // beim ersten Aufruf
      for (int i = 0; i < 9; i++) {
        fields.add(Field(index: i, size: size / 3));
      }
    } else { // bei einem späteren Aufruf
      for (Field field in fields) {
        field.set(0);
      }
    }
  }

  int getValue(int index){
    return fields[index].getValue();
  }

  void set(int index, int value){
    fields[index].set(value);
  }

  @override
  _BoardState createState() => _BoardState();
}

class _BoardState extends State<Board> {
  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: widget.size,
      child: GridView.count(
        physics: const AlwaysScrollableScrollPhysics(),
        //padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        crossAxisCount: 3, crossAxisSpacing: 8.0, mainAxisSpacing: 8.0, childAspectRatio: 1,
        children: widget.fields,
      ),
    );
  }
}



class Field extends StatefulWidget {
  final int index;
  int value = 0;
  VoidCallback update = (){}; //Callback
  //final GameEngine engine;
  final double size;
  Field({@required this.index, this.size=60, /*@required this.engine,*/});

  void set(int newValue){
    value = newValue;
    update();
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
    IconData icon = Icons.error;
    switch(widget.value){
      case 0: //noch nicht besetzt
        icon = IconData(0);
        break;
      case 1: //Player 1
        icon = Icons.clear;
        break;
      case 2: //Player 2
        icon = Icons.circle;
    }
    return SizedBox.square(
      dimension: widget.size,
      child: Container(
        color: Color.fromRGBO(0x3B,0xA4,0xDB,1),
        child: IconButton(
          splashColor: Colors.blueAccent,
          tooltip: 'Feld ${widget.index}',
          iconSize: widget.size,
          icon: Icon(icon,size: widget.size),
          onPressed: () => GameEngine().clicked(widget.index),
        ),
      ),
    );
  }
}
