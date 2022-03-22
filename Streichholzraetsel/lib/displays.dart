import 'dart:math';

import 'package:flutter/material.dart';
import 'game_engine.dart';

class Streichholz extends StatefulWidget {
  final double rotation;
  final int index;
  final bool fixed;
  bool belegt;
  final double size;
  Streichholz({required this.rotation, required this.index, this.fixed=false, this.belegt=false, required this.size, Key? key}) : super(key: key);

  @override
  State<Streichholz> createState() => _StreichholzState();
}

class _StreichholzState extends State<Streichholz> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.size/6,
      height: widget.size,
      transform: Matrix4.rotationZ(widget.rotation),
      padding: const EdgeInsets.all(3),
      color: widget.belegt ? Colors.brown : Colors.transparent,
    );
  }
}



enum Op {add,sub,mul,div}

class TwoSegmentDisplay extends StatelessWidget {
  Op operation;
  final double size;
  List<Streichholz> streichhoelzer = [];
  TwoSegmentDisplay({required this.operation, required this.size, Key? key}) : super(key: key){
    switch(operation){
      case Op.add:
      case Op.sub:
        streichhoelzer = [Streichholz(rotation: 0,index: 0,size: size), Streichholz(rotation: pi/2,index: 1,size: size,fixed: true,belegt: true)];
        break;
      case Op.mul:
      case Op.div:
        streichhoelzer = [Streichholz(rotation: pi/4,index: 0,size: size,fixed: true,belegt: true), Streichholz(rotation: pi*3/2,index: 1,size: size)];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: ,
    );
  }
}


final List<int> moeglicheZahlen = [0,1,2,3,4,5,6,7,8,9,11];
//  _    0
// |_|  123
// |_|  456
List<bool> toSevSeg(int num) {
  switch (num) {
    //              [0,    1,    2,    3,    4,    5,    6    ]
    case -1: return [false,false,true ,false,false,false,false];
    case 0:  return [true, true, false,true, true, true, true ];
    case 1:  return [false,false,false,true, false,false,true ];
    case 2:  return [true ,false,true ,true ,true ,true ,false];
    case 3:  return [true ,false,true ,true ,false,true ,true ];
    case 4:  return [false,true ,true ,true ,false,false,true ];
    case 5:  return [true ,true ,true ,false,false,true ,true ];
    case 6:  return [true ,true ,true ,false,true ,true ,true ];
    case 7:  return [true ,false,false,true ,false,false,true ];
    case 8:  return [true ,true ,true ,true ,true ,true ,true ];
    case 9:  return [true ,true ,true ,true ,false,true ,true ];
    case 11: return [false,true ,false,true ,true ,false,true ];
  }
  return [false,false,false,false,false,false,false];
}

class SevenSegmentDisplay extends StatefulWidget {
  final int index;
  int value = 0;
  VoidCallback update = (){}; //Callback
  //final GameEngine engine;
  final double size;
  SevenSegmentDisplay({required this.index,this.size=50, /*@required this.engine,*/});

  List<Streichholz> streichhoelzer = [];



  void reset(int newValue){
      value = newValue;
      update();
  }

  int getValue(){
    return value;
  }

  @override
  _SevenSegmentDisplayState createState() => _SevenSegmentDisplayState();
}

class _SevenSegmentDisplayState extends State<SevenSegmentDisplay> {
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
      Widget icon;
      switch(widget.value){
        case 0: //noch nicht besetzt
          icon = Container();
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
  }
}
