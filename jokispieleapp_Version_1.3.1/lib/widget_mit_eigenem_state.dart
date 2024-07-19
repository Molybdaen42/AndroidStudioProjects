import 'package:flutter/material.dart';
import 'herbert_progress_indicator.dart';

class WidgetMitEigenemState extends StatefulWidget {
  /// Das Widget, welches hier gebaut werden soll.
  /// Es muss in eine Funktion () => async {...} gepackt werden,
  /// damit es bei jedem neuen Build neu erstellt wird.
  final Function child;
  /// Callback-Funktion, die dieses Widget setState((){}) ausführen lässt.
  List<dynamic> callback_setState;
  WidgetMitEigenemState({required this.child,required this.callback_setState});

  @override
  _WidgetMitEigenemStateState createState() => _WidgetMitEigenemStateState();
}

class _WidgetMitEigenemStateState extends State<WidgetMitEigenemState> {
  late Widget chld;
  void cb(){
    try {
      setState(() {});
    } catch (err) {}
  }
  @override
  void initState() {
    widget.callback_setState.add(cb);
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: (() async => chld = await widget.child())(), // Lädt child und speichert es in chld
        builder: (BuildContext context, AsyncSnapshot snapshot){
          if(snapshot.connectionState == ConnectionState.waiting)
            return Center(child: HerbertCircularProgressIndicator());
          else
            return chld;
        },
    );
  }
}
