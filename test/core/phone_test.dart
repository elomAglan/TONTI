import 'package:flutter_test/flutter_test.dart';
import 'package:tontine_app/core/phone.dart';

void main() {
  group('TogoPhone', () {
    test('accepte 8 chiffres, avec ou sans séparateurs', () {
      expect(TogoPhone.isValidLocal('90000000'), isTrue);
      expect(TogoPhone.isValidLocal('90 00 00 00'), isTrue);
      expect(TogoPhone.isValidLocal('90-00.00 00'), isTrue);
    });

    test('refuse les numéros trop courts, trop longs ou non numériques', () {
      expect(TogoPhone.isValidLocal(''), isFalse);
      expect(TogoPhone.isValidLocal('9000000'), isFalse);
      expect(TogoPhone.isValidLocal('900000000'), isFalse);
      expect(TogoPhone.isValidLocal('9000000a'), isFalse);
      expect(TogoPhone.isValidLocal('+22890000000'), isFalse);
    });

    test('ajoute l\'indicatif +228', () {
      expect(TogoPhone.toInternational('90 00 00 00'), '+22890000000');
    });
  });
}
