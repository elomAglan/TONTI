import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DashboardService {
  static final DashboardService _instance = DashboardService._internal();
  factory DashboardService() => _instance;

  final _storage = const FlutterSecureStorage();
  late Dio _dio;

  DashboardService._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: "http://10.0.2.2:8000/api",
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ));

    // Ajout des logs en mode debug pour voir passer les requêtes
    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        requestHeader: true,
        responseBody: true,
      ));
    }
  }

  Future<Options> _getAuthOptions() async {
    final token = await _storage.read(key: 'jwt_token');
    if (token == null) {
      throw Exception("Session expirée, veuillez vous reconnecter.");
    }
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  Future<Map<String, dynamic>> getStats() async {
    try {
      final options = await _getAuthOptions();

      // CORRECTION : L'URL doit correspondre à Route::get('/dashboard/stats'...)
      final response = await _dio.get('/dashboard/stats', options: options);

      if (response.data != null) {
        // On retourne l'objet JSON complet (qui contient total_to_collect, recent_groups, etc.)
        return Map<String, dynamic>.from(response.data);
      }

      throw Exception("Le serveur a renvoyé une réponse vide");

    } on DioException catch (e) {
      // Gestion spécifique des erreurs API
      String message = "Erreur de connexion";
      if (e.response != null && e.response?.data is Map) {
        message = e.response?.data['message'] ?? message;
      }
      debugPrint("Erreur Dio: $message");
      throw Exception(message);
    } catch (e) {
      debugPrint("Erreur critique DashboardService: $e");
      throw Exception("Une erreur est survenue lors de la récupération des données");
    }
  }
}