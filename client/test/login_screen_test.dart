import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vokabelhain/api.dart';
import 'package:vokabelhain/screens/login_screen.dart';

void main() {
  testWidgets('sends the remember-me choice when signing in', (tester) async {
    tester.view.physicalSize = const Size(1000, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    Map<String, dynamic>? sentBody;
    final api = ApiClient(
      client: MockClient((request) async {
        sentBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(jsonEncode({'id': 'user-1', 'username': 'learner'}), 200);
      }),
    );

    await tester.pumpWidget(MaterialApp(
      home: LoginScreen(api: api, onSignedIn: (_) {}),
    ));
    await tester.enterText(find.byType(TextFormField).at(0), 'learner');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret');
    await tester.tap(find.text('Angemeldet bleiben'));
    await tester.tap(find.text('Anmelden'));
    await tester.pumpAndSettle();

    expect(sentBody?['rememberMe'], isTrue);
  });
}
