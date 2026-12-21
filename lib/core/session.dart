import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Utilisateur connecté.
class SessionUser {
  const SessionUser({required this.id, required this.name});

  final int id;
  final String name;
}

/// Stockage de la session (jeton Sanctum + utilisateur).
///
/// Abstrait pour pouvoir être remplacé dans les tests.
abstract class SessionStore {
  Future<String?> readToken();
  Future<SessionUser?> readUser();
  Future<void> save({required String token, required SessionUser user});
  Future<void> clear();

  Future<bool> get isLoggedIn async {
    final token = await readToken();
    return token != null && token.isNotEmpty;
  }
}

/// Implémentation chiffrée (Keychain sur iOS, Keystore sur Android).
/// Le jeton n'est jamais écrit dans SharedPreferences, qui est en clair.
class SecureSessionStore extends SessionStore {
  SecureSessionStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _tokenKey = 'jwt_token';
  static const _userIdKey = 'user_id';
  static const _userNameKey = 'user_name';

  @override
  Future<String?> readToken() => _storage.read(key: _tokenKey);

  @override
  Future<SessionUser?> readUser() async {
    final id = int.tryParse(await _storage.read(key: _userIdKey) ?? '');
    if (id == null) return null;
    return SessionUser(
      id: id,
      name: await _storage.read(key: _userNameKey) ?? '',
    );
  }

  @override
  Future<void> save({required String token, required SessionUser user}) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _userIdKey, value: user.id.toString());
    await _storage.write(key: _userNameKey, value: user.name);
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userIdKey);
    await _storage.delete(key: _userNameKey);
  }
}

/// Session utilisée par toute l'application (remplaçable dans les tests).
SessionStore session = SecureSessionStore();
