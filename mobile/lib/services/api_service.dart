import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/task.dart';

/// Exception levée pour toute erreur retournée par l'API.
class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Client HTTP vers le backend.
///
/// L'URL de base n'est jamais codée en dur : elle est injectée au build via
/// `--dart-define=API_BASE_URL=...` par le pipeline CI/CD (étape 7.3/7.4),
/// ce qui permet de pointer vers différents environnements (local, staging,
/// prod) sans recompiler le code source.
class ApiService {
  final String baseUrl;
  final http.Client _client;
  final FlutterSecureStorage _storage;

  ApiService({
    String? baseUrl,
    http.Client? client,
    FlutterSecureStorage? storage,
  })  : baseUrl = baseUrl ??
            const String.fromEnvironment(
              'API_BASE_URL',
              defaultValue: 'http://10.0.2.2:3000/api',
            ),
        _client = client ?? http.Client(),
        _storage = storage ?? const FlutterSecureStorage();

  Future<void> saveToken(String token) => _storage.write(key: 'auth_token', value: token);
  Future<String?> _readToken() => _storage.read(key: 'auth_token');

  Future<Map<String, String>> _authHeaders() async {
    final token = await _readToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<List<Task>> fetchTasks() async {
    final response = await _client.get(Uri.parse('$baseUrl/tasks'));
    if (response.statusCode != 200) {
      throw ApiException(response.statusCode, 'Impossible de charger les tâches');
    }
    final List<dynamic> body = jsonDecode(response.body) as List<dynamic>;
    return body.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Task> createTask(String title) async {
    final headers = await _authHeaders();
    final response = await _client.post(
      Uri.parse('$baseUrl/tasks'),
      headers: headers,
      body: jsonEncode({'title': title}),
    );
    if (response.statusCode != 201) {
      throw ApiException(response.statusCode, 'Création de la tâche refusée');
    }
    return Task.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<Task> setTaskDone(String id, bool done) async {
    final headers = await _authHeaders();
    final response = await _client.patch(
      Uri.parse('$baseUrl/tasks/$id'),
      headers: headers,
      body: jsonEncode({'done': done}),
    );
    if (response.statusCode != 200) {
      throw ApiException(response.statusCode, 'Mise à jour refusée');
    }
    return Task.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  void dispose() => _client.close();
}
