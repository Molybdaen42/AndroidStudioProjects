import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:jokispieleapp/database.dart';
import 'package:url_launcher/url_launcher.dart' as Launcher;
import 'package:clipboard/clipboard.dart';
import 'package:linkify/linkify.dart';

/// Wraps a linkable element around child, opening the provided URL as a String
class Link extends StatelessWidget {

  final String url;
  final String? text;
  final DatabaseSpiele database;

  /// In case the URL is not openable (i.e., scheme is not supported in your device), it won't launch the URL and call the onError callback if provided.
  /// Otherwise, the URL will be launched within the app
  const Link({required this.url, required this.database, this.text});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openLink(url as Uri,context,database),
      onLongPress: () async {
        try {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: const Text(
                'Das Kopieren wurde gestartet. Doof, dass das Internet so schlecht ist, was?'),));
          await FlutterClipboard.copy(url);
          ScaffoldMessengerState? scaffm = ScaffoldMessenger.maybeOf(context);
          if(scaffm != null){
            scaffm.hideCurrentSnackBar();
            scaffm.showSnackBar(SnackBar(content: const Text('Die Anleitung befindet sich nun in deinem Clipboard.'), duration: Duration(seconds: 2),)); //context kann durch möglichen Seitenwechsel veraltet sein
          }
        }catch(err){
          if(err.toString() != """Looking up a deactivated widget's ancestor is unsafe.
At this point the state of the widget's element tree is no longer stable.
To safely refer to a widget's ancestor in its dispose() method, save a reference to the ancestor by calling dependOnInheritedWidgetOfExactType() in the widget's didChangeDependencies() method.""")
            database.sendError(err.toString()+'\n in link > Link() > onLongPress()');
        }
      },
      child: Text(text ?? url,style: TextStyle(color: Colors.blue[700],decoration: TextDecoration.underline),textAlign: TextAlign.center,),
    );
  }
}

SelectableText SelectableTextWithLink(String text, {required DatabaseSpiele database, required BuildContext context, TextAlign textAlign = TextAlign.start, TextStyle style = const TextStyle(fontSize: 17)}){
  List<LinkifyElement> textElements = linkify(text);
  return SelectableText.rich(
    TextSpan(children: List<InlineSpan>.generate(textElements.length, (index) {
      if(textElements[index].runtimeType == UrlElement) {
        UrlElement urlElement = textElements[index] as UrlElement;
        TapGestureRecognizer tapGestureRecognizer = TapGestureRecognizer();
        tapGestureRecognizer.onTap = () => openLink(urlElement.url as Uri, context, database);
        return TextSpan(
            text: urlElement.url,
            style: TextStyle(color: Colors.blue[700], decoration: TextDecoration.underline), recognizer: tapGestureRecognizer); //WidgetSpan(child: Link(textElements[index].text,database));
      } else
        return TextSpan(text: textElements[index].text);
    })),
    style: style,
    textAlign: textAlign,
  );
}

Future<void> openLink(Uri url, BuildContext context, DatabaseSpiele database) async {
  if (await Launcher.canLaunchUrl(url)) {
    await Launcher.launchUrl(url);//,forceWebView: true,enableJavaScript: true);
  } else {
    try{
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text('Ups... die URL konnte nicht geöffnet werden!'),),);
      database.sendError('Ups... die URL '+url.toString()+' konnte nicht geöffnet werden!'+'\n in link.dart > openLink()');
    }catch(err){
      database.sendError(err.toString()+'\n in link.dart > openLink() > 2');
    }
  }
}
