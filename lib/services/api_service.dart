import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/task.dart';

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class ApiService {
  ApiService({http.Client? client, this.timeout = const Duration(seconds: 15)})
    : _client = client ?? http.Client();
  final http.Client _client;
  final Duration timeout;

  Future<List<Task>> fetchTasks() async {
    try {
      final response = await _client
          .get(Uri.parse('https://jsonplaceholder.typicode.com/todos'))
          .timeout(timeout);
      if (response.statusCode != 200) {
        throw ApiException(
          'El servicio respondió ${response.statusCode}. Inténtalo de nuevo.',
        );
      }
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! List) throw const FormatException();
      final tasks = data
          .map((e) => Task.fromApi(Map<String, dynamic>.from(e as Map)))
          .toList();
      if (kDebugMode) {
        debugPrint(
          'TaskFlow API: GET https://jsonplaceholder.typicode.com/todos '
          '-> HTTP ${response.statusCode}; ${tasks.length} tareas recibidas.',
        );
      }
      return tasks;
    } on TimeoutException {
      throw const ApiException(
        'La consulta tardó demasiado. Comprueba tu conexión y reintenta.',
      );
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException(
        'La respuesta del servicio no tiene el formato esperado.',
      );
    } on TypeError {
      throw const ApiException(
        'La respuesta del servicio no tiene el formato esperado.',
      );
    } catch (_) {
      throw const ApiException(
        'No se pudo conectar. Tus tareas locales siguen disponibles sin internet.',
      );
    }
  }

  void close() => _client.close();
}
