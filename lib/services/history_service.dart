import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class HistoryService {
  // --- PATTERN SINGLETON ---
  static final HistoryService _instance = HistoryService._internal();
  factory HistoryService() => _instance;

  final _storage = const FlutterSecureStorage();
  late Dio _dio;

  HistoryService._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: "http://10.0.2.2:8000/api",
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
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

  /// Récupère le Token JWT pour l'authentification
  Future<Options> _getAuthOptions() async {
    final token = await _storage.read(key: 'jwt_token');
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  /// Récupère l'historique d'une tontine spécifique
  Future<List<dynamic>> getTontineHistory(int tontineId) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.get('/tontines/$tontineId/history', options: options);

      if (response.statusCode == 200 && response.data['success'] == true) {
        // Retourne la liste des événements (data contient le tableau d'historique)
        return response.data['data'];
      } else {
        throw Exception(response.data['message'] ?? "Erreur lors de la récupération de l'historique");
      }
    } on DioException catch (e) {
      debugPrint("Erreur Dio History: ${e.response?.data}");
      throw Exception("Erreur réseau ou serveur");
    }
  }
}