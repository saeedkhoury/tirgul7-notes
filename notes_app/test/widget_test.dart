import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:notes_app/main.dart';

void main() {
  testWidgets('Loads, adds, deletes and refreshes server notes', (
    tester,
  ) async {
    final notes = <Map<String, dynamic>>[
      {'id': 1, 'text': 'לקנות חלב'},
      {'id': 2, 'text': 'ללמוד לבוחן'},
    ];
    final requests = <String>[];
    final client = MockClient((request) async {
      requests.add('${request.method} ${request.url.path}');
      if (request.method == 'POST') {
        final note = {'id': 3, 'text': jsonDecode(request.body)['text']};
        notes.add(note);
        return http.Response(
          jsonEncode(note),
          201,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (request.method == 'DELETE') {
        notes.removeWhere((note) => note['id'] == 1);
        return http.Response('{"deleted":1}', 200);
      }
      return http.Response(
        jsonEncode(notes),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    await http.runWithClient(() async {
      await tester.pumpWidget(const NotesApp());
      await tester.pumpAndSettle();
      expect(find.text('לקנות חלב'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '   ');
      await tester.tap(find.text('הוספה'));
      await tester.pumpAndSettle();
      expect(requests.where((r) => r.startsWith('POST')), isEmpty);
      await tester.enterText(find.byType(TextField), 'פתק חדש לבדיקה');
      await tester.tap(find.text('הוספה'));
      await tester.pumpAndSettle();
      expect(find.text('פתק חדש לבדיקה'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '',
      );
      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();
      expect(find.text('לקנות חלב'), findsNothing);
      expect(requests, contains('DELETE /notes/1'));
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pumpAndSettle();
      expect(find.text('לקנות חלב'), findsNothing);
      expect(find.text('ללמוד לבוחן'), findsOneWidget);
    }, () => client);
  });

  testWidgets('Failed deletion keeps note and shows required error', (
    tester,
  ) async {
    final client = MockClient((request) async {
      if (request.method == 'DELETE') {
        throw http.ClientException('Server offline');
      }
      return http.Response(
        jsonEncode([
          {'id': 1, 'text': 'לקנות חלב'},
        ]),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    await http.runWithClient(() async {
      await tester.pumpWidget(const NotesApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      expect(find.text('לקנות חלב'), findsOneWidget);
      expect(find.text('המחיקה נכשלה. השרת רץ?'), findsOneWidget);
    }, () => client);
  });

  testWidgets('Failed loading offers retry', (tester) async {
    var offline = true;
    final client = MockClient((request) async {
      if (offline) throw http.ClientException('Server offline');
      return http.Response('[{"id":2,"text":"Recovered"}]', 200);
    });
    await http.runWithClient(() async {
      await tester.pumpWidget(const NotesApp());
      await tester.pumpAndSettle();
      expect(find.textContaining('אין חיבור לשרת'), findsOneWidget);
      offline = false;
      await tester.tap(find.text('נסו שוב'));
      await tester.pumpAndSettle();
      expect(find.text('Recovered'), findsOneWidget);
    }, () => client);
  });
}
