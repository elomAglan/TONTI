import 'package:flutter_test/flutter_test.dart';
import 'package:tontine_app/core/api_client.dart';
import 'package:tontine_app/core/session.dart';

import '../helpers.dart';

void main() {
  late InMemorySessionStore store;

  setUp(() {
    store = InMemorySessionStore();
    onUnauthorized = null;
  });

  test('ajoute le jeton Bearer quand une session existe', () async {
    await store.save(
      token: 'abc',
      user: const SessionUser(id: 1, name: 'Ama'),
    );
    final api = FakeApi((_) => const FakeResponse(200, {}));

    await fakeClient(api, store).get('/tontines');

    expect(api.requests.single.headers['Authorization'], 'Bearer abc');
  });

  test("n'ajoute pas d'en-tête Authorization sans session", () async {
    final api = FakeApi((_) => const FakeResponse(200, {}));

    await fakeClient(api, store).get('/tontines');

    expect(api.requests.single.headers.containsKey('Authorization'), isFalse);
  });

  test('une 401 efface la session et prévient l\'application', () async {
    await store.save(
      token: 'expiré',
      user: const SessionUser(id: 1, name: 'Ama'),
    );
    var notified = false;
    onUnauthorized = () => notified = true;
    final api = FakeApi((_) => const FakeResponse(401, {'message': 'Unauthenticated.'}));

    final response = await fakeClient(api, store).get('/tontines');

    expect(response.statusCode, 401);
    expect(store.token, isNull);
    expect(notified, isTrue);
  });

  test('une 401 sur /login (mauvais mot de passe) ne déconnecte pas', () async {
    var notified = false;
    onUnauthorized = () => notified = true;
    final api = FakeApi((_) => const FakeResponse(401, {'message': 'Identifiants invalides'}));

    await fakeClient(api, store).post('/login');

    expect(notified, isFalse);
  });

  test('les erreurs 4xx sont renvoyées au service au lieu de lever une exception', () async {
    final api = FakeApi((_) => const FakeResponse(422, {'message': 'Numéro déjà utilisé'}));

    final response = await fakeClient(api, store).post('/register');

    expect(response.statusCode, 422);
  });

  group('apiMessage', () {
    test('lit le message Laravel', () {
      expect(apiMessage({'message': 'Tontine introuvable'}, 'défaut'), 'Tontine introuvable');
    });

    test('utilise le message par défaut sinon', () {
      expect(apiMessage(null, 'défaut'), 'défaut');
      expect(apiMessage({'message': ''}, 'défaut'), 'défaut');
      expect(apiMessage('<html>', 'défaut'), 'défaut');
    });
  });
}
