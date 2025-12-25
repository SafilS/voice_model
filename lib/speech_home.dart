import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;


class SpeechHome extends StatefulWidget {
  @override
  _SpeechHomeState createState() => _SpeechHomeState();
}

class _SpeechHomeState extends State<SpeechHome> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _text = "Press the button and start speaking";
  String _currentLocale = "en-IN"; // Default English
  String _languageLabel = "Tamil"; // Toggle label

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  Future<void> _startListening() async {
    var status = await Permission.microphone.request();
    if (status.isGranted) {
      bool available = await _speech.initialize(
        onStatus: (status) {
          print("Status: $status");
          if (status == "done" && _isListening) {
            print("Restarting listening session...");
            _speech.listen(
              onResult: (result) {
                setState(() {
                  _text = result.recognizedWords;
                });
                if (result.finalResult && _text.isNotEmpty) {
                  _sendToServer(_text);
                }
              },
              listenMode: stt.ListenMode.dictation,
              localeId: _currentLocale,
              partialResults: true,
            );
          }
        },
        onError: (error) => print("Error: $error"),
      );

      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (result) {
            setState(() {
              _text = result.recognizedWords;
            });
          },
          listenMode: stt.ListenMode.dictation,
          localeId: _currentLocale,
          partialResults: true,
        );
      } else {
        print("Speech recognition not available");
        setState(() => _isListening = false);
      }
    } else {
      print("Microphone permission denied");
    }
  }

  void _stopListening() {
    _speech.stop();
    setState(() => _isListening = false);
  }

  void _toggleLanguage() {
    setState(() {
      if (_currentLocale == "en-IN") {
        _currentLocale = "ta-IN";
        _languageLabel = "English";
      } else {
        _currentLocale = "en-IN";
        _languageLabel = "Tamil";
      }
    });

    if (_isListening) {
      _stopListening();
      Future.delayed(Duration(milliseconds: 100), () => _startListening());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Speech to Text (English/Tamil)")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text(
                _text,
                style: TextStyle(fontSize: 20),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isListening ? _stopListening : _startListening,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    _isListening ? Colors.red : Colors.green,
              ),
              child: Text(
                _isListening ? "Stop Listening" : "Start Listening",
                style: TextStyle(color: Colors.white),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _toggleLanguage,
              child: Text("Switch to $_languageLabel"),
            ),
            SizedBox(height: 20),
            Text(
              "Listening Language: ${_currentLocale == 'en-IN' ? 'English (India)' : 'Tamil (India)'}",
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }


  Future<void> _sendToServer(String text) async {
    final url = Uri.parse("http://192.168.1.4:5000/command");
    // if you test on a real phone, replace 127.0.0.1 with your computer’s LAN IP,
    // e.g. http://192.168.1.5:5000/command

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"text": text}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _text = "🗣 $text\n💡 Server says: ${data['message']}";
        });
        print("Server response: $data");
      } else {
        print("Server error: ${response.statusCode}");
      }
    } catch (e) {
      print("Error: $e");
    }
  }

}
