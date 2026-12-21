import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../core/api_client.dart';
import '../models/tontine.dart';

/// Résultat d'une action sur une tontine, prêt à afficher.
class ActionResult {
  const ActionResult({required this.success, required this.message, this.data});

  final bool success;
  final String message;
  final dynamic data;
}

class TontineService {
  TontineService({Dio? client}) : _dio = client ?? _shared;

  static final Dio _shared = createApiClient();
  final Dio _dio;

  // --- 1. LECTURE ---

  /// Tontines de l'utilisateur. Une tontine mal formée est ignorée
  /// au lieu de faire échouer toute la liste.
  Future<List<Tontine>> getMyTontines() async {
    try {
      final response = await _dio.get('/tontines');
      final data = response.data;
      if (response.statusCode != 200 || data is! Map || data['success'] != true) return [];

      final list = data['data'];
      if (list is! List) return [];
      return list
          .whereType<Map<String, dynamic>>()
          .map((item) {
            try {
              return Tontine.fromJson(item);
            } catch (e) {
              debugPrint('Tontine ignorée (format invalide): $e');
              return null;
            }
          })
          .whereType<Tontine>()
          .toList();
    } on DioException catch (e) {
      debugPrint('Erreur getMyTontines: ${e.type}');
      return [];
    }
  }

  Future<Map<String, dynamic>?> getPaymentStatus(int tontineId) async {
    try {
      final response = await _dio.get('/tontines/$tontineId/payment-status');
      final data = response.data;
      if (response.statusCode == 200 && data is Map && data['data'] is Map) {
        return Map<String, dynamic>.from(data['data'] as Map);
      }
      return null;
    } on DioException catch (e) {
      debugPrint('Erreur getPaymentStatus: ${e.type}');
      return null;
    }
  }

  // --- 2. CONFIGURATION & MEMBRES ---

  Future<Map<String, dynamic>?> createTontine({
    required String name,
    required double amount,
    required int days,
    double lateFee = 0,
  }) async {
    try {
      final response = await _dio.post(
        '/tontines',
        data: {'name': name, 'amount': amount, 'frequency_days': days, 'late_fee': lateFee},
      );
      final data = response.data;
      if (response.statusCode == 201 && data is Map && data['data'] is Map) {
        return Map<String, dynamic>.from(data['data'] as Map);
      }
      return null;
    } on DioException catch (e) {
      debugPrint('Erreur createTontine: ${e.type}');
      return null;
    }
  }

  Future<ActionResult> addMember(int tontineId, String phone) => _action(
    '/tontines/$tontineId/add-member',
    data: {'phone': phone},
    success: 'Membre ajouté',
    failure: 'Erreur réseau',
  );

  // --- 3. CYCLE ---

  /// Démarre la tontine (le backend tire l'ordre de passage si besoin).
  Future<ActionResult> startTontine(int tontineId) =>
      _action('/tontines/$tontineId/start', success: 'Tontine démarrée', failure: 'Erreur au démarrage');

  /// Remet le pot au bénéficiaire et passe au tour suivant.
  Future<ActionResult> closeRound(int tontineId) =>
      _action('/tontines/$tontineId/close-round', success: 'Tour clôturé', failure: 'Erreur lors de la clôture');

  // --- 4. FINANCES ---

  Future<ActionResult> recordPayment(int tontineId, int userId, int roundNumber) => _action(
    '/tontines/$tontineId/record-payment',
    data: {'user_id': userId, 'round_number': roundNumber},
    success: 'Paiement validé',
    failure: 'Erreur de paiement',
  );

  /// POST commun : succès si 200, message de l'API sinon.
  Future<ActionResult> _action(
    String path, {
    Map<String, dynamic>? data,
    required String success,
    required String failure,
  }) async {
    try {
      final response = await _dio.post(path, data: data);
      final ok = response.statusCode == 200;
      final body = response.data;
      return ActionResult(
        success: ok,
        message: apiMessage(body, ok ? success : failure),
        data: body is Map ? body['data'] : null,
      );
    } on DioException {
      return ActionResult(success: false, message: failure);
    }
  }
}
