import 'package:flutter_test/flutter_test.dart';
import 'package:tontine_app/services/tontine_service.dart';

import '../helpers.dart';

void main() {
  late InMemorySessionStore store;

  setUp(() => store = InMemorySessionStore());

  TontineService serviceWith(FakeApi api) => TontineService(client: fakeClient(api, store));

  group('getMyTontines', () {
    test('lit la liste et ignore les éléments mal formés', () async {
      final api = FakeApi(
        (_) => const FakeResponse(200, {
          'success': true,
          'data': [
            {'id': 1, 'name': 'Marché', 'amount': 5000},
            'pas une tontine',
            {'id': 2, 'name': 'Bureau', 'amount': '2000'},
          ],
        }),
      );

      final tontines = await serviceWith(api).getMyTontines();

      expect(tontines.map((t) => t.name), ['Marché', 'Bureau']);
    });

    test('liste vide si l\'API répond une erreur', () async {
      final api = FakeApi((_) => const FakeResponse(403, {'message': 'Interdit'}));

      expect(await serviceWith(api).getMyTontines(), isEmpty);
    });

    test('liste vide hors ligne', () async {
      final dio = fakeClient(FakeApi((_) => const FakeResponse(200)), store)..httpClientAdapter = OfflineApi();

      expect(await TontineService(client: dio).getMyTontines(), isEmpty);
    });
  });

  test('createTontine envoie les paramètres et renvoie la tontine créée', () async {
    final api = FakeApi(
      (_) => const FakeResponse(201, {
        'data': {'id': 42, 'name': 'Épargne'},
      }),
    );

    final created = await serviceWith(api).createTontine(name: 'Épargne', amount: 5000, days: 7, lateFee: 500);

    expect(created?['id'], 42);
    expect(api.requests.single.data, {'name': 'Épargne', 'amount': 5000.0, 'frequency_days': 7, 'late_fee': 500.0});
  });

  test('createTontine renvoie null si la création échoue', () async {
    final api = FakeApi((_) => const FakeResponse(422, {'message': 'Nom obligatoire'}));

    expect(await serviceWith(api).createTontine(name: '', amount: 5000, days: 7), isNull);
  });

  group('actions', () {
    test('addMember : message de l\'API en cas de refus', () async {
      final api = FakeApi((_) => const FakeResponse(404, {'message': 'Aucun compte avec ce numéro'}));

      final result = await serviceWith(api).addMember(1, '+22890000000');

      expect(result.success, isFalse);
      expect(result.message, 'Aucun compte avec ce numéro');
      expect(api.requests.single.path, '/tontines/1/add-member');
    });

    test('recordPayment : envoie le membre et le tour', () async {
      final api = FakeApi((_) => const FakeResponse(200, {'message': 'Paiement enregistré'}));

      final result = await serviceWith(api).recordPayment(3, 12, 2);

      expect(result.success, isTrue);
      expect(result.message, 'Paiement enregistré');
      expect(api.requests.single.data, {'user_id': 12, 'round_number': 2});
    });

    test('closeRound : message par défaut si l\'API n\'en donne pas', () async {
      final api = FakeApi(
        (_) => const FakeResponse(200, {
          'data': {'next_round': 3},
        }),
      );

      final result = await serviceWith(api).closeRound(3);

      expect(result.success, isTrue);
      expect(result.message, 'Tour clôturé');
      expect(result.data, {'next_round': 3});
    });

    test('startTontine : échec propre hors ligne', () async {
      final dio = fakeClient(FakeApi((_) => const FakeResponse(200)), store)..httpClientAdapter = OfflineApi();

      final result = await TontineService(client: dio).startTontine(3);

      expect(result.success, isFalse);
      expect(result.message, 'Erreur au démarrage');
    });
  });

  test('getPaymentStatus renvoie le contenu de data', () async {
    final api = FakeApi(
      (_) => const FakeResponse(200, {
        'data': {'status': 'active', 'current_round': 2, 'members': []},
      }),
    );

    final status = await serviceWith(api).getPaymentStatus(3);

    expect(status?['current_round'], 2);
  });
}
