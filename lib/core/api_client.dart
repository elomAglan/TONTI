import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'config.dart';
import 'session.dart';

/// Appelé quand l'API répond 401 (jeton expiré ou révoqué).
/// Branché sur le routeur dans `app_router.dart` pour renvoyer vers /login.
VoidCallback? onUnauthorized;

/// Client HTTP partagé par tous les services.
///
/// - ajoute le jeton `Authorization: Bearer` s'il existe ;
/// - sur une 401, efface la session et prévient l'application ;
/// - en debug, journalise les requêtes sans leur corps (mots de passe, numéros).
Dio createApiClient({String? baseUrl, SessionStore? store, bool log = kDebugMode}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
      headers: const {'Accept': 'application/json', 'Content-Type': 'application/json'},
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      // Les erreurs 4xx sont renvoyées au service, qui lit le message de l'API
      validateStatus: (status) => status != null && status < 500,
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await (store ?? session).readToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onResponse: (response, handler) async {
        final isAuthRoute =
            response.requestOptions.path.endsWith('/login') || response.requestOptions.path.endsWith('/register');
        if (response.statusCode == 401 && !isAuthRoute) {
          await (store ?? session).clear();
          onUnauthorized?.call();
        }
        handler.next(response);
      },
    ),
  );

  if (log) {
    dio.interceptors.add(
      LogInterceptor(requestBody: false, responseBody: false, logPrint: (line) => debugPrint(line.toString())),
    );
  }

  return dio;
}

/// Extrait le message d'erreur renvoyé par Laravel (`{"message": "..."}`).
String apiMessage(Object? data, String fallback) {
  if (data is Map && data['message'] is String && (data['message'] as String).isNotEmpty) {
    return data['message'] as String;
  }
  return fallback;
}
