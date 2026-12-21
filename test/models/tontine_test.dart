import 'package:flutter_test/flutter_test.dart';
import 'package:tontine_app/models/member.dart';
import 'package:tontine_app/models/tontine.dart';

void main() {
  group('Tontine.fromJson', () {
    test('lit une tontine complète renvoyée par Laravel', () {
      final tontine = Tontine.fromJson({
        'id': 3,
        'name': 'Tontine du marché',
        'amount': '5000.00',
        'frequency_days': 7,
        'status': 'active',
        'creator_id': '12',
        'current_round': 2,
        'users_count': 6,
        'paid_count': '4',
        'beneficiary_name': 'Ama',
      });

      expect(tontine.id, 3);
      expect(tontine.name, 'Tontine du marché');
      expect(tontine.amount, 5000);
      expect(tontine.frequencyDays, 7);
      expect(tontine.status, 'active');
      expect(tontine.creatorId, 12);
      expect(tontine.currentTurn, 2);
      expect(tontine.membersCount, 6);
      expect(tontine.paidCount, 4);
      expect(tontine.beneficiaryName, 'Ama');
    });

    test('applique des valeurs par défaut si des champs manquent', () {
      final tontine = Tontine.fromJson({'id': 1});

      expect(tontine.name, 'Sans nom');
      expect(tontine.amount, 0);
      expect(tontine.status, 'pending');
      expect(tontine.currentTurn, isNull);
      expect(tontine.membersCount, 1);
      expect(tontine.beneficiaryName, 'À déterminer');
    });

    test('compte les membres depuis la liste si le total est absent', () {
      final tontine = Tontine.fromJson({
        'id': 1,
        'members': [
          {'id': 1},
          {'id': 2},
          {'id': 3},
        ],
      });

      expect(tontine.membersCount, 3);
    });

    test('toJson puis fromJson conserve les données', () {
      final original = Tontine.fromJson({
        'id': 9,
        'name': 'Épargne',
        'amount': 10000,
        'frequency_days': 30,
        'status': 'pending',
        'creator_id': 1,
        'members_count': 4,
      });

      final copy = Tontine.fromJson(original.toJson());

      expect(copy.toJson(), original.toJson());
    });
  });

  group('Member.fromJson', () {
    test('lit un membre avec un id texte et un numéro', () {
      final member = Member.fromJson({'id': '7', 'name': 'Kofi', 'phone': '+22890000000'});

      expect(member.id, 7);
      expect(member.name, 'Kofi');
      expect(member.phoneNumber, '+22890000000');
    });

    test('nom par défaut et numéro absent', () {
      final member = Member.fromJson({'id': 1});

      expect(member.name, 'Inconnu');
      expect(member.phoneNumber, isNull);
    });
  });
}
