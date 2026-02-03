import 'package:dio/dio.dart';

class AuthService {
  // 10.0.2.2 est l'adresse pour accéder au localhost de ton PC depuis l'émulateur Android
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: "http://10.0.2.2:8000/api/auth",
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      validateStatus: (status) => status! < 500, // Permet de gérer les erreurs 401 ou 422 manuellement
    ),
  );

  // --- INSCRIPTION ---
  Future<Response> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    try {
      return await _dio.post('/register', data: {
        'name': name,
        'phone': phone,
        'password': password,
      });
    } catch (e) {
      rethrow;
    }
  }

  // --- CONNEXION ---
  Future<Response> login(String phone, String password) async {
    try {
      return await _dio.post('/login', data: {
        'phone': phone,
        'password': password,
      });
    } catch (e) {
      rethrow;
    }
  }

  // --- DÉCONNEXION ---
  // Note: Il faudra envoyer le token reçu lors du login dans les headers
  Future<Response> logout(String token) async {
    try {
      return await _dio.post(
        '/logout',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } catch (e) {
      rethrow;
    }
  }
}