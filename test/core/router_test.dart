import 'package:flutter_test/flutter_test.dart';
import 'package:tontine_app/core/app_router.dart';
import 'package:tontine_app/core/session.dart';

import '../helpers.dart';

void main() {
  late InMemorySessionStore store;

  setUp(() => store = InMemorySessionStore());

  group('authRedirect sans session', () {
    for (final location in ['/home', '/groups', '/members', '/history_global', '/home/create_group']) {
      test('$location renvoie vers /login', () async {
        expect(await authRedirect(location, store), '/login');
      });
    }

    for (final location in ['/', '/login', '/register', '/splash']) {
      test('$location reste accessible', () async {
        expect(await authRedirect(location, store), isNull);
      });
    }
  });

  group('authRedirect avec session', () {
    setUp(
      () => store.save(
        token: 'token',
        user: const SessionUser(id: 1, name: 'Ama'),
      ),
    );

    test('les pages privées sont accessibles', () async {
      expect(await authRedirect('/home', store), isNull);
      expect(await authRedirect('/groups/detail', store), isNull);
    });

    test('accueil, connexion et inscription mènent au tableau de bord', () async {
      expect(await authRedirect('/', store), '/home');
      expect(await authRedirect('/login', store), '/home');
      expect(await authRedirect('/register', store), '/home');
    });

    test('le splash screen n\'est jamais redirigé', () async {
      expect(await authRedirect('/splash', store), isNull);
    });
  });

  test('un jeton vide ne compte pas comme une session', () async {
    store.token = '';
    expect(await authRedirect('/home', store), '/login');
  });
}
