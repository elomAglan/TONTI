import 'package:dio/dio.dart';

import '../core/api_client.dart';

class DashboardService {
  DashboardService({Dio? client}) : _dio = client ?? _shared;

  static final Dio _shared = createApiClient();
  final Dio _dio;

  /// Statistiques du tableau de bord (GET /dashboard/stats).
  Future<Map<String, dynamic>> getStats() async {
    try {
      final response = await _dio.get('/dashboard/stats');
      final data = response.data;
      if (response.statusCode == 200 && data is Map) {
        return Map<String, dynamic>.from(data);
      }
      throw Exception(apiMessage(data, 'Impossible de charger le tableau de bord'));
    } on DioException {
      throw Exception('Erreur de connexion');
    }
  }
}
