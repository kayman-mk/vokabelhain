import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vokabelhain/api.dart';

void main() {
  test('sends rememberMe when logging in', () async {
    Map<String, dynamic>? sentBody;
    final api = ApiClient(
      client: MockClient((request) async {
        sentBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(jsonEncode({'id': 'user-1', 'username': 'learner'}), 200);
      }),
    );

    await api.login('learner', 'secret', rememberMe: true);

    expect(sentBody, {
      'username': 'learner',
      'password': 'secret',
      'rememberMe': true,
    });
  });

  test('does not remember the login by default', () async {
    Map<String, dynamic>? sentBody;
    final api = ApiClient(
      client: MockClient((request) async {
        sentBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(jsonEncode({'id': 'user-1', 'username': 'learner'}), 200);
      }),
    );

    await api.login('learner', 'secret');

    expect(sentBody?['rememberMe'], isFalse);
  });
}
