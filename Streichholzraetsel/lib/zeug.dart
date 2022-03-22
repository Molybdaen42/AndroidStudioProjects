
import 'package:flutter/material.dart';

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

class RoundButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onPressed;
  final Color bgColor;
  final ButtonStyle style;
  const RoundButton({required this.child, required this.onPressed, this.bgColor=Colors.transparent, this.style=const ButtonStyle()});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.elliptical(45, 30)),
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
