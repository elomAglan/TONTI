import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  final _storage = const FlutterSecureStorage();

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: "http://10.0.2.2:8000/api",
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      connectTimeout: const Duration(seconds: 10),
      validateStatus: (status) => status! < 500,
    ),
  );

  // --- INSCRIPTION ---
  Future<Response> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    try {
      final response = await _dio.post('/register', data: {
        'name': name,
        'phone': phone,
        'password': password,
      });

      // Si l'inscription connecte aussi l'utilisateur (dépend de ton API Laravel)
      if (response.statusCode == 201 && response.data['token'] != null) {
        await _storage.write(key: 'jwt_token', value: response.data['token']);
      }

      return response;
    } catch (e) {
      rethrow;
    }
  }

  // --- CONNEXION ---
  Future<Response> login(String phone, String password) async {
    try {
      final response = await _dio.post('/login', data: {
        'phone': phone,
        'password': password,
      });

      if (response.statusCode == 200 && response.data['token'] != null) {
        // Sauvegarde du token pour TontineService
        await _storage.write(key: 'jwt_token', value: response.data['token']);
      }

      return response;
    } catch (e) {
      rethrow;
    }
  }

  // --- PROFIL ---
  Future<Response> profile() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      return await _dio.get(
        '/profile',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } catch (e) {
      rethrow;
    }
  }

  // --- DÉCONNEXION ---
  Future<Response> logout() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      final response = await _dio.post(
        '/logout',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      await _storage.delete(key: 'jwt_token');
      return response;
    } catch (e) {
      rethrow;
    }
  }
}