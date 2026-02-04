import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart'; // Pour debugPrint
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/tontine.dart';

class TontineService {
  final _storage = const FlutterSecureStorage();
  late Dio _dio;

  TontineService() {
    _dio = Dio(BaseOptions(
      baseUrl: "http://10.0.2.2:8000/api",
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      connectTimeout: const Duration(seconds: 10),
      validateStatus: (status) => status! < 500,
    ));

    // AJOUT DE L'INTERCEPTEUR DE LOGS
    // Cela affichera TOUTES les requêtes et erreurs dans ta console Flutter
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => debugPrint(obj.toString()),
    ));
  }

  Future<Options> _getAuthOptions() async {
    final token = await _storage.read(key: 'jwt_token');
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  // --- 1. LISTER ---
  Future<List<Tontine>> getMyTontines() async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.get('/tontines', options: options);
      if (response.statusCode == 200) {
        final List list = response.data['data'];
        return list.map((item) => Tontine.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      debugPrint("Erreur getMyTontines: $e");
      return [];
    }
  }

  // --- 2. CRÉER ---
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

      if (response.statusCode == 201 || response.statusCode == 200) {
        return response.data['data'];
      }
      return null;
    } on DioException catch (e) {
      // Ce print est crucial si l'intercepteur est désactivé
      debugPrint("ERREUR BACKEND LARAVEL: ${e.response?.data}");
      return null;
    } catch (e) {
      debugPrint("ERREUR INCONNUE: $e");
      return null;
    }
  }

  // --- 3. AJOUTER UN MEMBRE ---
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
        'message': response.data['message'] ?? "Membre ajouté"
      };
    } on DioException catch (e) {
      debugPrint("Erreur addMember: ${e.response?.data}");
      return {
        'success': false,
        'message': e.response?.data['message'] ?? "Erreur lors de l'ajout"
      };
    }
  }

  // --- ENCAISSER UNE COTISATION (Route record-payment) ---
    Future<Map<String, dynamic>> recordPayment(int tontineId, int userId, int roundNumber) async {
      try {
        final options = await _getAuthOptions();
        final response = await _dio.post(
          '/tontines/$tontineId/record-payment', // Route exacte de ton api.php
          data: {
            'user_id': userId,
            'round_number': roundNumber,
          },
          options: options,
        );
        return {
          'success': response.statusCode == 200,
          'message': response.data['message'] ?? "Paiement enregistré"
        };
      } on DioException catch (e) {
        return {
          'success': false,
          'message': e.response?.data['message'] ?? "Erreur de validation"
        };
      }
    }

    // --- OBTENIR LE STATUT (Route payment-status) ---
    Future<Map<String, dynamic>?> getPaymentStatus(int tontineId) async {
      try {
        final options = await _getAuthOptions();
        final response = await _dio.get('/tontines/$tontineId/payment-status', options: options);
        return response.data['data'];
      } catch (e) {
        return null;
      }
    }

  // --- 4. MIXAGE (Shuffle) ---
  Future<bool> shuffleMembers(int tontineId) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.post('/tontines/$tontineId/shuffle', options: options);
      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Erreur shuffle: $e");
      return false;
    }
  }
}