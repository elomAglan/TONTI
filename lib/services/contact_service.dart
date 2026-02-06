import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/member.dart';

class ContactService {
  // --- PATTERN SINGLETON ---
  static final ContactService _instance = ContactService._internal();
  factory ContactService() => _instance;

  final _storage = const FlutterSecureStorage();
  late Dio _dio;

  ContactService._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: "http://10.0.2.2:8000/api",
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ));

    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => debugPrint(obj.toString()),
      ));
    }
  }

  /// Récupère le Token JWT
  Future<Options> _getAuthOptions() async {
    final token = await _storage.read(key: 'jwt_token');
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  // --- RÉCUPÉRATION DES CONTACTS DU RÉSEAU ---
  // Appelle la route : GET /api/my-contacts
  Future<List<Member>> getMyNetworkContacts() async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.get('/my-contacts', options: options);

      if (response.statusCode == 200 && response.data['success'] == true) {
        final List list = response.data['data'] ?? [];
        // On transforme le JSON en liste d'objets Member
        return list.map<Member>((item) => Member.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      debugPrint("Erreur getMyNetworkContacts: $e");
      return [];
    }
  }
}