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
