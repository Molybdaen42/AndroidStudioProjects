import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'database.dart';

bool isEqual(List<dynamic> a, List<dynamic> b){
  try{
    int len = a.length;
    if (b.length != len)
      return false;
    for (int i = 0; i < len; i++){
      if (a[i] != b[i])
        return false;
    }
    return true;
  }catch(err){DatabaseSpiele().sendError(err.toString()+'\n in zeug > isEqual()');return false;}
}

bool isHandy(){
  try {
    return defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.android; //oder alternativ MediaQuery.of(context).size.shortestSide < 600, um zu checken, ob es sich um ein handyähnliches Format handelt
  } catch(err) {
    DatabaseSpiele().sendError(err.toString()+'\n in zeug > isEqual()');
    return false;
  }
}

class RoundButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onPressed;
  final Color bgColor;
  final ButtonStyle style;
  const RoundButton({@required this.child, @required this.onPressed, this.bgColor, this.style});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.elliptical(45, 30)),
          color: bgColor,
      ),
      child: TextButton(
        onPressed: onPressed,
        child: child,
        style: style,
      ),
    );
  }
}

class DoubleDivider extends StatelessWidget {
  const DoubleDivider({
    key,
    this.height=16.0,
    this.thickness=1.0,
    this.indent,
    this.endIndent,
    this.color,
  }) : assert(height == null || height >= 0.0),
        assert(thickness == null || thickness >= 0.0),
        assert(indent == null || indent >= 0.0),
        assert(endIndent == null || endIndent >= 0.0),
        super(key: key);

  final double height, thickness, indent, endIndent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    double h = height/2.0 - 3.0*thickness;
    return Container(
      height: height,
      child: Column(
        children: [
          Container(height: h, key: key,),
          Divider(height: thickness,thickness: thickness,indent: indent, endIndent: endIndent, color: color,key: key),
          Container(height: thickness, key: key,),
          Divider(height: thickness,thickness: thickness,indent: indent, endIndent: endIndent, color: color,key: key,),
          Container(height: h, key: key,),
        ],
      ),
    );
  }
}
