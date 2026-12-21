import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../core/api_client.dart';
import '../models/member.dart';

class ContactService {
  ContactService({Dio? client}) : _dio = client ?? _shared;

  static final Dio _shared = createApiClient();
  final Dio _dio;

  /// Contacts du réseau de l'utilisateur (GET /my-contacts).
  Future<List<Member>> getMyNetworkContacts() async {
    try {
      final response = await _dio.get('/my-contacts');
      final data = response.data;
      if (response.statusCode == 200 && data is Map && data['success'] == true) {
        final list = data['data'];
        if (list is! List) return [];
        return list.whereType<Map<String, dynamic>>().map(Member.fromJson).toList();
      }
      return [];
    } on DioException catch (e) {
      debugPrint('Erreur getMyNetworkContacts: ${e.type}');
      return [];
    }
  }
}
