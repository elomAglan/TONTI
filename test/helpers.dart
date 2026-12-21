import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:tontine_app/core/api_client.dart';
import 'package:tontine_app/core/session.dart';

/// Session en mémoire (remplace le stockage chiffré dans les tests).
class InMemorySessionStore extends SessionStore {
  String? token;
  SessionUser? user;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<SessionUser?> readUser() async => user;

  @override
  Future<void> save({required String token, required SessionUser user}) async {
    this.token = token;
    this.user = user;
  }

  @override
  Future<void> clear() async {
    token = null;
    user = null;
  }
}

/// Réponse simulée de l'API.
class FakeResponse {
  const FakeResponse(this.status, [this.body]);

  final int status;
  final Object? body;
}

/// Adaptateur HTTP qui renvoie des réponses simulées et garde les requêtes reçues.
class FakeApi implements HttpClientAdapter {
  FakeApi(this.handler);

  final FakeResponse Function(RequestOptions request) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final response = handler(options);
    return ResponseBody.fromString(
      jsonEncode(response.body),
      response.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Client HTTP de l'application branché sur une API simulée.
Dio fakeClient(FakeApi api, SessionStore store) {
  final dio = createApiClient(baseUrl: 'https://api.test/api', store: store, log: false);
  dio.httpClientAdapter = api;
  return dio;
}

/// Adaptateur qui simule une panne réseau.
class OfflineApi implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancelFuture) {
    throw DioException.connectionError(requestOptions: options, reason: 'hors ligne');
  }

  @override
  void close({bool force = false}) {}
}
