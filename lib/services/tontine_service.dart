import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/tontine.dart';

class TontineService {
  // --- PATTERN SINGLETON ---
  static final TontineService _instance = TontineService._internal();
  factory TontineService() => _instance;

  final _storage = const FlutterSecureStorage();
  late Dio _dio;

  TontineService._internal() {
    _dio = Dio(BaseOptions(
      // 10.0.2.2 pour l'émulateur Android vers le localhost Laravel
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

  /// Récupère dynamiquement les options avec le Token JWT pour chaque appel
  Future<Options> _getAuthOptions() async {
    final token = await _storage.read(key: 'jwt_token');
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  // --- 1. LECTURE DES DONNÉES ---

  Future<List<Tontine>> getMyTontines() async {
      try {
        final options = await _getAuthOptions();
        final response = await _dio.get('/tontines', options: options);

        // LOG DE DEBUG : Clique sur l'onglet "Debug Console" dans VS Code pour voir ça
        debugPrint("RAW API DATA: ${response.data}");

        if (response.statusCode == 200 && response.data['success'] == true) {
          final List list = response.data['data'] ?? [];

          // Utilisation d'une boucle try-catch interne pour ne pas tout bloquer
          // si une seule tontine a un problème de format
          return list.map((item) {
            try {
              return Tontine.fromJson(item);
            } catch (e) {
              debugPrint("Erreur de parsing sur une tontine: $e");
              return null;
            }
          }).whereType<Tontine>().toList(); // On ignore les tontines corrompues
        }
        return [];
      } catch (e) {
        debugPrint("Erreur fatale getMyTontines: $e");
        return [];
      }
    }


  Future<Map<String, dynamic>?> getPaymentStatus(int tontineId) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.get('/tontines/$tontineId/payment-status', options: options);
      return response.statusCode == 200 ? response.data['data'] : null;
    } catch (e) {
      debugPrint("Erreur getPaymentStatus: $e");
      return null;
    }
  }

  Future<List<dynamic>> getDebtors(int tontineId) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.get('/tontines/$tontineId/debtors', options: options);
      return response.statusCode == 200 ? response.data['data'] : [];
    } catch (e) {
      debugPrint("Erreur getDebtors: $e");
      return [];
    }
  }

  // --- 2. CONFIGURATION & MEMBRES ---

  Future<Map<String, dynamic>?> createTontine({
    required String name,
    required double amount,
    required int days,
    double? lateFee,
  }) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.post(
        '/tontines',
        data: {
          'name': name,
          'amount': amount,
          'frequency_days': days,
          'late_fee': lateFee ?? 0,
        },
        options: options,
      );
      return response.statusCode == 201 ? response.data['data'] : null;
    } catch (e) {
      debugPrint("Erreur createTontine: $e");
      return null;
    }
  }

  Future<Map<String, dynamic>> addMember(int tontineId, String phone) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.post(
        '/tontines/$tontineId/add-member',
        data: {'phone': phone},
        options: options,
      );
      return {
        'success': response.statusCode == 200,
        'message': response.data['message'] ?? "Action effectuée"
      };
    } on DioException catch (e) {
      return {'success': false, 'message': e.response?.data['message'] ?? "Erreur réseau"};
    }
  }

  Future<bool> shuffleMembers(int tontineId) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.post('/tontines/$tontineId/shuffle', options: options);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // --- 3. GESTION DU CYCLE (START & CLOSE) ---

  Future<Map<String, dynamic>> startTontine(int tontineId) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.post('/tontines/$tontineId/start', options: options);
      return {
        'success': response.statusCode == 200,
        'message': response.data['message'] ?? "Tontine démarrée"
      };
    } on DioException catch (e) {
      return {'success': false, 'message': e.response?.data['message'] ?? "Erreur au démarrage"};
    }
  }

  Future<Map<String, dynamic>> closeRound(int tontineId) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.post('/tontines/$tontineId/close-round', options: options);

      return {
        'success': response.statusCode == 200,
        'message': response.data['message'] ?? 'Tour clôturé',
        'data': response.data['data']
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Erreur lors de la clôture'
      };
    }
  }

  // --- 4. FINANCES & DISCIPLINE ---

  Future<Map<String, dynamic>> recordPayment(int tontineId, int userId, int roundNumber) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.post(
        '/tontines/$tontineId/record-payment',
        data: {'user_id': userId, 'round_number': roundNumber},
        options: options,
      );
      return {
        'success': response.statusCode == 200,
        'message': response.data['message'] ?? "Paiement validé"
      };
    } on DioException catch (e) {
      return {'success': false, 'message': e.response?.data['message'] ?? "Erreur de paiement"};
    }
  }

  Future<Map<String, dynamic>> applyPenalty(int tontineId, int userId, int round, {double? amount}) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.post(
        '/tontines/$tontineId/apply-penalty',
        data: {
          'user_id': userId,
          'round_number': round,
          'amount': amount,
        },
        options: options,
      );
      return {'success': response.statusCode == 200, 'message': 'Amende appliquée'};
    } catch (e) {
      return {'success': false, 'message': 'Erreur amende'};
    }
  }

  Future<Map<String, dynamic>> payPenalty(int penaltyId) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.post('/penalties/$penaltyId/pay', options: options);
      return {
        'success': response.statusCode == 200,
        'message': response.data['message'] ?? "Amende réglée"
      };
    } catch (e) {
      return {'success': false, 'message': 'Erreur lors du paiement'};
    }
  }

  // --- 5. DESTRUCTION ---

  Future<bool> deleteTontine(int id) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.delete('/tontines/$id', options: options);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }



}