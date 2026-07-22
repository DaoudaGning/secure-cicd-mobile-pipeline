import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:secure_cicd_mobile_demo/screens/home_screen.dart';
import 'package:secure_cicd_mobile_demo/services/api_service.dart';

void main() {
  testWidgets('affiche la liste des tâches renvoyées par l\'API', (tester) async {
    final mockClient = MockClient((request) async {
      if (request.url.path.endsWith('/tasks') && request.method == 'GET') {
        return http.Response(
          '[{"id":"1","title":"Rédiger le mémoire","done":false}]',
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('Not found', 404);
    });

    final apiService = ApiService(
      baseUrl: 'http://test.local/api',
      client: mockClient,
      storage: const FlutterSecureStorage(),
    );

    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(apiService: apiService)),
    );

    // Le FutureBuilder démarre en "loading".
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('Rédiger le mémoire'), findsOneWidget);
  });

  testWidgets("affiche un message si aucune tâche", (tester) async {
    final mockClient = MockClient((request) async {
      return http.Response('[]', 200, headers: {'content-type': 'application/json'});
    });

    final apiService = ApiService(baseUrl: 'http://test.local/api', client: mockClient);

    await tester.pumpWidget(MaterialApp(home: HomeScreen(apiService: apiService)));
    await tester.pumpAndSettle();

    expect(find.text('Aucune tâche pour le moment.'), findsOneWidget);
  });
}
