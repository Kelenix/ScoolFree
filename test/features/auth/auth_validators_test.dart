import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/features/auth/presentation/auth_validators.dart';
import 'package:scoolfree/l10n/app_localizations.dart';

void main() {
  late AuthValidators v;

  setUpAll(() async {
    final l10n = await AppLocalizations.delegate.load(const Locale('fr'));
    v = AuthValidators(l10n);
  });

  group('email', () {
    test('rejette vide et invalide, accepte valide', () {
      expect(v.email(''), isNotNull);
      expect(v.email('pas-un-email'), isNotNull);
      expect(v.email('a@b.co'), isNull);
      expect(v.email('  a@b.co  '), isNull); // trim
    });
  });

  group('password', () {
    test('exige 6 caractères minimum', () {
      expect(v.password(''), isNotNull);
      expect(v.password('123'), isNotNull);
      expect(v.password('123456'), isNull);
    });
  });

  group('name', () {
    test('exige au moins 2 caractères', () {
      expect(v.name(''), isNotNull);
      expect(v.name('a'), isNotNull);
      expect(v.name('Lio'), isNull);
    });
  });
}
