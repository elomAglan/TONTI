import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/tontine.dart';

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
      // On autorise les codes d'erreur pour pouvoir lire le message d'erreur JSON du serveur
      validateStatus: (status) => status! < 500,
    ));

    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => debugPrint(obj.toString()),
      ));
    }
  }

  Future<Options> _getAuthOptions() async {
    final token = await _storage.read(key: 'jwt_token');
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  /// Récupère les statistiques du Dashboard
  Future<Map<String, dynamic>> getStats() async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.get('/dashboard/stats', options: options);

      // 1. Vérifier si la requête a réussi selon Laravel
      if (response.statusCode == 200 && response.data['success'] == true) {
        // ON EXTRAIT LA CLÉ 'data' (C'est ici que sont tes stats)
        return response.data['data'];
      }

      // 2. Gestion des erreurs renvoyées par l'API (ex: 401 non autorisé)
      String errorMessage = response.data['message'] ?? "Erreur inconnue";
      throw Exception(errorMessage);

    } on DioException catch (e) {
      // 3. Gestion des erreurs réseau (Serveur éteint, timeout, etc.)
      debugPrint("Erreur réseau DashboardService: ${e.message}");
      throw Exception("Impossible de contacter le serveur. Vérifiez votre connexion.");
    } catch (e) {
      debugPrint("Erreur inattendue DashboardService: $e");
      rethrow;
    }
  }
}