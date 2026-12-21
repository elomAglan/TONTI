import 'package:dio/dio.dart';

import '../core/api_client.dart';

class HistoryService {
  HistoryService({Dio? client}) : _dio = client ?? _shared;

  static final Dio _shared = createApiClient();
  final Dio _dio;

  /// Historique d'une tontine (GET /tontines/{id}/history).
  Future<List<dynamic>> getTontineHistory(int tontineId) async {
    try {
      final response = await _dio.get('/tontines/$tontineId/history');
      final data = response.data;
      if (response.statusCode == 200 && data is Map && data['success'] == true) {
        final items = data['data'];
        return items is List ? items : [];
      }
      throw Exception(apiMessage(data, "Erreur lors de la récupération de l'historique"));
    } on DioException {
      throw Exception('Erreur réseau ou serveur');
    }
  }
}
