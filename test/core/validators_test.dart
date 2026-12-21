import 'package:flutter_test/flutter_test.dart';
import 'package:tontine_app/core/validators.dart';

void main() {
  group('Validators.parseAmount', () {
    test('lit les montants saisis à la togolaise', () {
      expect(Validators.parseAmount('5000'), 5000);
      expect(Validators.parseAmount('5 000'), 5000);
      expect(Validators.parseAmount('2500,50'), 2500.5);
    });

    test('renvoie null pour une saisie invalide', () {
      expect(Validators.parseAmount('abc'), isNull);
      expect(Validators.parseAmount(null), isNull);
    });
  });

  group('Validators.positiveAmount (cotisation)', () {
    test('exige un montant strictement positif', () {
      expect(Validators.positiveAmount('5000'), isNull);
      expect(Validators.positiveAmount(''), 'Obligatoire');
      expect(Validators.positiveAmount('0'), 'Doit être supérieur à 0');
      expect(Validators.positiveAmount('-100'), 'Doit être supérieur à 0');
      expect(Validators.positiveAmount('cinq mille'), 'Montant invalide');
    });
  });

  group('Validators.optionalAmount (amende)', () {
    test('accepte vide ou zéro, refuse le négatif', () {
      expect(Validators.optionalAmount(''), isNull);
      expect(Validators.optionalAmount('0'), isNull);
      expect(Validators.optionalAmount('500'), isNull);
      expect(Validators.optionalAmount('-1'), 'Ne peut pas être négatif');
      expect(Validators.optionalAmount('x'), 'Montant invalide');
    });
  });

  group('Validators.frequencyDays', () {
    test('accepte de 1 à 365 jours', () {
      expect(Validators.frequencyDays('1'), isNull);
      expect(Validators.frequencyDays('30'), isNull);
      expect(Validators.frequencyDays('365'), isNull);
    });

    test('refuse les valeurs hors limites ou non entières', () {
      expect(Validators.frequencyDays(''), 'Obligatoire');
      expect(Validators.frequencyDays('0'), 'Entre 1 et 365 jours');
      expect(Validators.frequencyDays('400'), 'Entre 1 et 365 jours');
      expect(Validators.frequencyDays('7.5'), 'Nombre de jours invalide');
    });
  });

  test('Validators.required', () {
    expect(Validators.required('Tontine du quartier'), isNull);
    expect(Validators.required('   '), 'Obligatoire');
    expect(Validators.required(null), 'Obligatoire');
  });
}
