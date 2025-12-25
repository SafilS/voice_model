import 'package:flutter/material.dart';
import 'speech_home.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Speech to Text Demo",
      theme: ThemeData(primarySwatch: Colors.blue),
      home: SpeechHome(), // from speech_home.dart
    );
  }
}

