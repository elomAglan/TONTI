import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../core/api_client.dart';
import '../core/session.dart';

/// Résultat d'une action d'authentification, prêt à afficher.
class AuthResult {
  const AuthResult.success([this.message = '']) : success = true;
  const AuthResult.failure(this.message) : success = false;

  final bool success;
  final String message;
}

class AuthService {
  AuthService({Dio? client, SessionStore? store})
    : _dio = client ?? createApiClient(store: store),
      _store = store ?? session;

  final Dio _dio;
  final SessionStore _store;

  /// Inscription. Le compte est créé, l'utilisateur se connecte ensuite.
  Future<AuthResult> register({required String name, required String phone, required String password}) async {
    try {
      final response = await _dio.post('/register', data: {'name': name, 'phone': phone, 'password': password});

      if (response.statusCode == 200 || response.statusCode == 201) {
        return const AuthResult.success('Compte créé ! Connectez-vous.');
      }
      return AuthResult.failure(apiMessage(response.data, "Erreur lors de l'inscription"));
    } on DioException catch (e) {
      debugPrint('Erreur inscription: ${e.type}');
      return const AuthResult.failure('Impossible de contacter le serveur');
    }
  }

  /// Connexion : enregistre le jeton et l'utilisateur dans le stockage chiffré.
  Future<AuthResult> login(String phone, String password) async {
    try {
      final response = await _dio.post('/login', data: {'phone': phone, 'password': password});

      final data = response.data;
      if (response.statusCode == 200 && data is Map && data['token'] is String) {
        final user = data['user'];
        final id = user is Map ? int.tryParse(user['id']?.toString() ?? '') : null;
        if (id == null) {
          return const AuthResult.failure('Réponse du serveur invalide');
        }
        await _store.save(
          token: data['token'] as String,
          user: SessionUser(id: id, name: user['name']?.toString() ?? ''),
        );
        return const AuthResult.success();
      }
      return AuthResult.failure(apiMessage(data, 'Identifiants incorrects'));
    } on DioException catch (e) {
      debugPrint('Erreur connexion: ${e.type}');
      return const AuthResult.failure('Erreur de connexion : vérifiez votre accès réseau');
    }
  }

  /// Déconnexion : la session locale est effacée même si l'API ne répond pas.
  Future<void> logout() async {
    try {
      await _dio.post('/logout');
    } on DioException catch (e) {
      debugPrint('Déconnexion côté serveur impossible: ${e.type}');
    } finally {
      await _store.clear();
    }
  }
}
