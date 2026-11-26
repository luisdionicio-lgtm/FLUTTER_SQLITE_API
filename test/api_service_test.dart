import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:app_13/services/api_service.dart';

void main() {
  test('GET /todos convierte la respuesta y asigna valores locales', () async {
    final service = ApiService(
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(
          request.url.toString(),
          'https://jsonplaceholder.typicode.com/todos',
        );
        return http.Response(
          '[{"id":1,"title":"Tarea API","completed":true}]',
          200,
        );
      }),
    );
    final task = (await service.fetchTasks()).single;
    expect(task.apiId, 1);
    expect(task.completed, true);
    expect(task.category, 'Otros');
    expect(task.priority, 'Media');
    expect(task.dueDate, null);
    service.close();
  });
  test('HTTP no disponible permite reintentar', () async {
    var calls = 0;
    final service = ApiService(
      client: MockClient(
        (_) async => ++calls == 1
            ? http.Response('error', 503)
            : http.Response('[]', 200),
      ),
    );
    await expectLater(service.fetchTasks(), throwsA(isA<ApiException>()));
    expect(await service.fetchTasks(), isEmpty);
    service.close();
  });
  test('Timeout produce error comprensible', () async {
    final service = ApiService(
      timeout: const Duration(milliseconds: 5),
      client: MockClient((_) => Completer<http.Response>().future),
    );
    await expectLater(service.fetchTasks(), throwsA(isA<ApiException>()));
    service.close();
  });
  test('Errores de conexión y respuestas incorrectas se gestionan', () async {
    for (final body in ['no-json', '{}', '[{"id":"bad"}]']) {
      final service = ApiService(
        client: MockClient((_) async => http.Response(body, 200)),
      );
      await expectLater(service.fetchTasks(), throwsA(isA<ApiException>()));
      service.close();
    }
    final offline = ApiService(
      client: MockClient((_) async => throw http.ClientException('offline')),
    );
    await expectLater(offline.fetchTasks(), throwsA(isA<ApiException>()));
    offline.close();
  });
}
