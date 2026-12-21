import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tontine_app/core/session.dart';
import 'package:tontine_app/services/auth_service.dart';

import '../helpers.dart';

void main() {
  late InMemorySessionStore store;

  setUp(() => store = InMemorySessionStore());

  AuthService serviceWith(FakeApi api) => AuthService(client: fakeClient(api, store), store: store);

  group('login', () {
    test('enregistre le jeton et l\'utilisateur dans la session', () async {
      final api = FakeApi(
        (_) => const FakeResponse(200, {
          'token': '1|sanctum-token',
          'user': {'id': 12, 'name': 'Ama'},
        }),
      );

      final result = await serviceWith(api).login('+22890000000', 'secret123');

      expect(result.success, isTrue);
      expect(store.token, '1|sanctum-token');
      expect(store.user?.id, 12);
      expect(store.user?.name, 'Ama');
      expect(api.requests.single.path, '/login');
      expect(api.requests.single.data, {'phone': '+22890000000', 'password': 'secret123'});
    });

    test('affiche le message de l\'API si les identifiants sont refusés', () async {
      final api = FakeApi((_) => const FakeResponse(401, {'message': 'Numéro ou mot de passe incorrect'}));

      final result = await serviceWith(api).login('+22890000000', 'faux');

      expect(result.success, isFalse);
      expect(result.message, 'Numéro ou mot de passe incorrect');
      expect(store.token, isNull);
    });

    test('refuse une réponse sans utilisateur', () async {
      final api = FakeApi((_) => const FakeResponse(200, {'token': 'abc'}));

      final result = await serviceWith(api).login('+22890000000', 'secret123');

      expect(result.success, isFalse);
      expect(store.token, isNull);
    });

    test('message clair quand le serveur est injoignable', () async {
      final dio = fakeClient(FakeApi((_) => const FakeResponse(200)), store)..httpClientAdapter = OfflineApi();

      final result = await AuthService(client: dio, store: store).login('+22890000000', 'secret123');

      expect(result.success, isFalse);
      expect(result.message, contains('réseau'));
    });
  });

  group('register', () {
    test('succès sur 201', () async {
      final api = FakeApi((_) => const FakeResponse(201, {'message': 'ok'}));

      final result = await serviceWith(api).register(name: 'Ama', phone: '+22890000000', password: 'secret123');

      expect(result.success, isTrue);
      expect(api.requests.single.data, {'name': 'Ama', 'phone': '+22890000000', 'password': 'secret123'});
    });

    test('renvoie l\'erreur de validation Laravel', () async {
      final api = FakeApi((_) => const FakeResponse(422, {'message': 'Ce numéro est déjà utilisé.'}));

      final result = await serviceWith(api).register(name: 'Ama', phone: '+22890000000', password: 'secret123');

      expect(result.success, isFalse);
      expect(result.message, 'Ce numéro est déjà utilisé.');
    });
  });

  group('logout', () {
    setUp(
      () => store.save(
        token: 'abc',
        user: const SessionUser(id: 1, name: 'Ama'),
      ),
    );

    test('efface la session après l\'appel à l\'API', () async {
      final api = FakeApi((_) => const FakeResponse(200, {}));

      await serviceWith(api).logout();

      expect(api.requests.single.path, '/logout');
      expect(store.token, isNull);
      expect(store.user, isNull);
    });

    test('efface la session même hors ligne', () async {
      final Dio dio = fakeClient(FakeApi((_) => const FakeResponse(200)), store)..httpClientAdapter = OfflineApi();

      await AuthService(client: dio, store: store).logout();

      expect(store.token, isNull);
    });
  });
}
