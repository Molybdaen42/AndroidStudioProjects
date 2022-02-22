import 'package:flutter/material.dart';
import 'package:jokispieleapp/database.dart';

///Info-Button, der einen Dialog mit dem infoText öffnet
class InfotextButton extends StatelessWidget {
  final String labelname, infoText, tooltip;
  InfotextButton(this.labelname,this.infoText, {this.tooltip='Was muss ich hier machen?'});
  @override
  Widget build(BuildContext context) {
    try {
      return IconButton(
        tooltip: tooltip,
        iconSize: 20,
        icon: Icon(Icons.info_outline, color: Theme
            .of(context)
            .brightness == Brightness.dark ? Colors.indigo[300] : Colors
            .indigo[900],),
        onPressed: () {
          showDialog(context: context,
              builder: (BuildContext context) =>
                  AlertDialog(title: Text('Infos zu "$labelname":'),
                      content: Scrollbar(child: SingleChildScrollView(
                          child: Text(infoText ?? ''))),
                      actions: [
                        TextButton(child: Text('OK'),
                            onPressed: () => Navigator.pop(context))
                      ]));
        },
      );
    }catch(err){
      DatabaseSpiele().sendError(err.toString()+'\n in database > _syncCloudInEcht()');
      return Container();
    }
  }
}