// import 'dart:convert';
// import 'package:http/http.dart' as http;

// Future<void> _sendToServer(String text) async {
//   final url = Uri.parse("http://192.168.1.4:5000/command"); // Localhost for emulator
//   // ⚠️ If testing on a real Android device, use your PC's local IP instead of 127.0.0.1.
//   // Example: http://192.168.1.10:5000/command

//   try {
//     final response = await http.post(
//       url,
//       headers: {'Content-Type': 'application/json'},
//       body: jsonEncode({'text': text}),
//     );

//     if (response.statusCode == 200) {
//       final data = jsonDecode(response.body);
//       print("Server Response: $data");

//       setState(() {
//         _text = "🗣 $text\n\n💡 Server says: ${data['message']}";
//       });
//     } else {
//       print("Server error: ${response.statusCode}");
//     }
//   } catch (e) {
//     print("Error connecting to server: $e");
//   }
// }
