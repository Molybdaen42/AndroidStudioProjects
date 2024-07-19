import 'dart:math';

import 'package:flutter/material.dart';
import 'database.dart';

///NumberPicker - Button, der Zahlen von min bis max in Abständen steps durchgeht.
class NumberPicker extends StatefulWidget {
  final DatabaseSpiele database;
  double value;
  final double min, max, stepsize;
  final onChanged;
  final String text;
  final double fontSize, height;
  final bool integer;
  NumberPicker(this.database,
      {required this.min,
      required this.max,
      required this.stepsize,
      required this.value,
      required this.onChanged,
      required this.integer,
      this.text = '',
      this.fontSize = 17,
      this.height=40});
  @override
  _NumberPickerState createState() => _NumberPickerState();
}

class _NumberPickerState extends State<NumberPicker> {
  void add() {
    widget.value += widget.stepsize;
    if (widget.value > widget.max)
      widget.value = widget.max;
    widget.value = (widget.value*10).roundToDouble() / 10;
    widget.onChanged(widget.value);
    setState(() {});
  }

  void sub() {
    widget.value -= widget.stepsize;
    if (widget.value < widget.min)
      widget.value = widget.min;
    widget.value = (widget.value*10).roundToDouble() / 10;
    widget.onChanged(widget.value);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    try {
      return LayoutBuilder(
        builder: (context, constraints) {
          //double size = constraints.maxHeight;
          double size = widget.height;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Container(
              width: min(constraints.maxWidth,270),
              color: Theme.of(context).dialogBackgroundColor,
              child: Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: sub,
                    iconSize: size / 2,
                    icon: Icon(Icons.remove),
                  ),
                  Text('   ' + widget.text + ' ' + (widget.integer ? widget.value.toInt().toString() : widget.value.toString()),
                      style: TextStyle(
                        fontSize: widget.fontSize,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      )),
                  /*Column(
                    children: [
                      SizedBox(
                        height: size / 2,
                        child: IconButton(
                          onPressed: add,
                          iconSize: size / 3,
                          icon: Icon(Icons.add),
                        ),
                      ),
                      SizedBox(
                        height: size / 2,
                        child: */IconButton(
                          onPressed: add,
                          iconSize: size / 2,
                          icon: Icon(Icons.add),
                        ),/*
                      ),
                      Container(height: size/5),
                    ],
                  ),*/
                ],
              ),
            ),
          );
        },
      );
    } catch (err) {
      widget.database.sendError(
          err.toString() + '\n in number_picker.dart > NumberPicker > build()');
      return Text('ERROR: ' + err.toString());
    }
  }
}
