import 'dart:io';

import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart';

void main() async {
  runApp(MyApp());
}


///siehe https://github.com/the4thfloor/flutter_create


class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) => MaterialApp(
    home: MyWidget(),
    theme: ThemeData(
      brightness: Brightness.dark,
      highlightColor: Colors.yellow,
      splashColor: Colors.transparent,
    ),
  );
}

bool isServer = true;

class MyWidget extends StatelessWidget {
  final Bloc bloc = Bloc(isServer);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(isServer ? 'Server' : 'Client'),
              TextButton(child: const Text('Baum'), onPressed: () => bloc.onTap(42)),
              TextButton(child: const Text('New Game'), onPressed: () => bloc.newGame(false)),
            ],
          ),
        ),
      ),
    );
  }
}

class Bloc {
  Bloc(this.isServer) {
    if (!isServer) {
      const String ip = '10.0.128.126';
      Socket.connect(ip, 4567).then(listen);
    } else {
      ServerSocket.bind(InternetAddress.anyIPv4, 4567).then((s) {
        serverSocket = s;
        serverSocket.listen(listen);
      });
    }
  }

  dynamic socket; //type Socket
  late ServerSocket serverSocket;
  final bool isServer;

  void listen(Socket s) {
    print('[${isServer ? 'Server' : 'Client'}]: listen($s) was called.');
    socket = s;
    socket.map((data) => String.fromCharCodes(data).trim()).listen((data) {
      if (data.startsWith('ng')) {
        newGame(true);
      } else if (data.startsWith('tap:')) {
        onTap_client(int.parse(data.split(':')[1]));
      }
    });
  }

  void write(String data) {
    socket?.write(data);
  }

  void onTap(int index) {
    if (isServer) onTap_server(index);
    else onTap_client(index);
  }

  void onTap_client(int index) {
    print('[Client]: onTap_client($index) was called.');
  }

  void onTap_server(int index) {
    print('[Server]: onTap_server($index) was called.');
    write('tap:$index');
  }

  void newGame(bool fromRemote) {
    if (!fromRemote) write('ng');
  }
}