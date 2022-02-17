import 'package:flutter/material.dart';
import 'database.dart';

class SwipeButton extends StatelessWidget {
  final Widget child;
  final TextButton buttonLeft;
  final TextButton buttonRight;
  final double buttonWidth;
  final double maxHeight, maxWidth;
  final DatabaseSpiele database;

  const SwipeButton({@required this.child, @required this.database, this.buttonLeft, this.buttonRight, this.buttonWidth = 50, this.maxHeight, this.maxWidth});

  @override
  Widget build(BuildContext context) {
    try {
      return SizedBox(
        height: maxHeight,
        width: maxWidth,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (buttonLeft != null)
              Container(
                child: SizedBox.expand(child: buttonLeft),
                width: buttonWidth,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme
                        .of(context)
                        .dividerColor,
                    width: 2,
                  ),
                ),
              ),
            SizedBox(
              child: child,
              width: maxWidth == null
                  ? null
                  : maxWidth - buttonWidth * (buttonLeft != null ? 1 : 0) -
                  buttonWidth * (buttonRight != null ? 1 : 0),
            ),
            if (buttonRight != null)
              Container(
                child: SizedBox.expand(child: buttonRight),
                width: buttonWidth,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme
                        .of(context)
                        .dividerColor,
                    width: 2,
                  ),
                ),
              ),
          ],
        ),
      );
    }catch(err){
      database.sendError(err.toString()+'\n in querkant_swipebuttons > build()');
      return child;
    }
  }
}
