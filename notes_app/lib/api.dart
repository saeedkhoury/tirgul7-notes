import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

// ---------- Where is the server? ----------
String get serverUrl {
  if (kIsWeb) {
    return 'http://127.0.0.1:8000'; // Chrome
  }
  if (defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8000'; // Android emulator
  }
  return 'http://127.0.0.1:8000'; // iOS simulator, Windows, macOS
}

// ---------- One note ----------
class Note {
  final int id;
  final String text;

  const Note({required this.id, required this.text});

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(id: json['id'] as int, text: json['text'] as String);
  }
}

// ---------- GET /notes ----------
Future<List<Note>> fetchNotes() async {
  final response = await http.get(Uri.parse('$serverUrl/notes'));
  if (response.statusCode != 200) {
    throw Exception('Server error ${response.statusCode}');
  }
  final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
  return data.map((item) => Note.fromJson(item)).toList();
}

// ---------- POST /notes ----------
Future<Note> addNote(String text) async {
  final response = await http.post(
    Uri.parse('$serverUrl/notes'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'text': text}),
  );
  if (response.statusCode != 201) {
    throw Exception('Server error ${response.statusCode}');
  }
  return Note.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
}

// ---------- DELETE /notes/{id} ----------
Future<void> deleteNote(int id) async {
  final response = await http.delete(Uri.parse('$serverUrl/notes/$id'));
  if (response.statusCode != 200) {
    throw Exception('Server error ${response.statusCode}');
  }
}
