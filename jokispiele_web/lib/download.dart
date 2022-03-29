import 'dart:convert';
import 'dart:html' as html;
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:jokispieleapp/zeug.dart';
import 'package:path_provider/path_provider.dart';
import 'database.dart';

void download() async {
  final Map<String,String> texte = await DatabaseSpiele().export();

  for (String id in texte.keys) {

    final String text = texte[id];

    // prepare
    final bytes = utf8.encode(text);
    final blob = html.Blob([bytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.document.createElement('a') as html.AnchorElement
      ..href = url
      ..style.display = 'none'
      ..download = 'Joki-Spielekartei/$id.txt'; // filename
    html.document.body.children.add(anchor);

    // download
    anchor.click();

    // cleanup
    html.document.body.children.remove(anchor);
    html.Url.revokeObjectUrl(url);
  }
}

class DownloadButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(//Button für Dark Mode
      color: Theme.of(context).buttonColor,
      width: 220,
      child: RoundButton(
        child: Text('Downloade die gesamte Datenbank',
            style: TextStyle(
              fontSize: 17,
              color: Theme.of(context).textTheme.bodyText2.color,
            )),
        onPressed: download,
      ),
    );
  }
}
