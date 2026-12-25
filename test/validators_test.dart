import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/utils/validators.dart';

void main() {
  group('fullName', () {
    test('boş değer reddedilir', () {
      expect(Validators.fullName(null), 'Ad soyad gerekli.');
      expect(Validators.fullName('   '), 'Ad soyad gerekli.');
    });
    test('2-80 karakter dışı reddedilir', () {
      expect(
        Validators.fullName('A'),
        'Ad soyad 2 ile 80 karakter arasında olmalı.',
      );
      expect(
        Validators.fullName('A' * 81),
        'Ad soyad 2 ile 80 karakter arasında olmalı.',
      );
    });
    test('geçerli değer kabul edilir', () {
      expect(Validators.fullName(' Ay '), isNull);
      expect(Validators.fullName('Ayşe Yılmaz'), isNull);
      expect(Validators.fullName('A' * 80), isNull);
    });
  });

  group('email', () {
    test('boş değer reddedilir', () {
      expect(Validators.email(''), 'E-posta gerekli.');
    });
    test('geçersiz biçim reddedilir', () {
      expect(Validators.email('abc'), 'Geçerli bir e-posta adresi gir.');
      expect(Validators.email('a@b'), 'Geçerli bir e-posta adresi gir.');
    });
    test('geçerli değer kabul edilir', () {
      expect(Validators.email(' ayse@ornek.com '), isNull);
    });
  });

  group('password', () {
    test('boş değer reddedilir', () {
      expect(Validators.password(null), 'Şifre gerekli.');
    });
    test('kısa şifre reddedilir', () {
      expect(Validators.password('abc123'), 'Şifre en az 8 karakter olmalı.');
    });
    test('rakamsız veya harfsiz şifre reddedilir', () {
      const message = 'Şifre en az bir harf ve bir rakam içermeli.';
      expect(Validators.password('abcdefgh'), message);
      expect(Validators.password('12345678'), message);
    });
    test('geçerli şifre kabul edilir', () {
      expect(Validators.password('abcd1234'), isNull);
    });
  });

  group('loginPassword', () {
    test('yalnızca boşluğa bakar', () {
      expect(Validators.loginPassword(''), 'Şifre gerekli.');
      expect(Validators.loginPassword('a'), isNull);
    });
  });

  group('passwordConfirm', () {
    test('eşleşmeyen reddedilir, eşleşen kabul edilir', () {
      expect(
        Validators.passwordConfirm('abcd1234', 'abcd12345'),
        'Şifreler eşleşmiyor.',
      );
      expect(Validators.passwordConfirm('abcd1234', 'abcd1234'), isNull);
    });
  });

  group('requiredSelection', () {
    test('null reddedilir, değer kabul edilir', () {
      expect(Validators.requiredSelection(null), 'Lütfen bir seçim yap.');
      expect(Validators.requiredSelection(34), isNull);
    });
  });

  group('resetCode', () {
    test('6 haneli rakam dışı reddedilir', () {
      expect(Validators.resetCode(''), 'Kod 6 haneli olmalı.');
      expect(Validators.resetCode('12345'), 'Kod 6 haneli olmalı.');
      expect(Validators.resetCode('12345a'), 'Kod 6 haneli olmalı.');
      expect(Validators.resetCode('1234567'), 'Kod 6 haneli olmalı.');
    });
    test('geçerli kod kabul edilir', () {
      expect(Validators.resetCode('123456'), isNull);
    });
  });

  group('appealReason', () {
    test('boş, kısa ve uzun reddedilir', () {
      expect(Validators.appealReason(null), 'İtiraz nedeni boş olamaz.');
      expect(Validators.appealReason('   '), 'İtiraz nedeni boş olamaz.');
      expect(
        Validators.appealReason('abcd'),
        'İtiraz nedeni en az 5 karakter olmalı.',
      );
      expect(
        Validators.appealReason('a' * 501),
        'İtiraz nedeni en fazla 500 karakter olabilir.',
      );
    });
    test('geçerli neden kabul edilir', () {
      expect(Validators.appealReason('  abcde  '), isNull);
      expect(Validators.appealReason('a' * 500), isNull);
    });
  });

  group('domain', () {
    test('boş reddedilir', () {
      expect(Validators.domain(' '), 'Alan adı boş olamaz.');
    });
    test('geçersiz alan adları reddedilir', () {
      for (final value in ['ornek', '-ornek.com', 'ornek..com', 'ornek.c']) {
        expect(
          Validators.domain(value),
          'Geçerli bir alan adı gir (ör. ornek.com.tr).',
          reason: value,
        );
      }
    });
    test('geçerli alan adları kabul edilir', () {
      expect(Validators.domain('obs.inonu.edu.tr'), isNull);
      expect(Validators.domain('OBS.Inonu.EDU.tr'), isNull);
    });
  });

  group('admin doğrulayıcıları', () {
    test('brandName 2-60', () {
      const error = 'Marka adı 2–60 karakter olmalı.';
      expect(Validators.brandName(' a '), error);
      expect(Validators.brandName('a' * 61), error);
      expect(Validators.brandName('ab'), isNull);
      expect(Validators.brandName('a' * 60), isNull);
    });
    test('categoryName 2-40', () {
      const error = 'Kategori adı 2–40 karakter olmalı.';
      expect(Validators.categoryName(null), error);
      expect(Validators.categoryName('a' * 41), error);
      expect(Validators.categoryName('ab'), isNull);
      expect(Validators.categoryName('a' * 40), isNull);
    });
    test('categoryDescription en fazla 200', () {
      expect(Validators.categoryDescription(''), isNull);
      expect(Validators.categoryDescription('a' * 200), isNull);
      expect(
        Validators.categoryDescription('a' * 201),
        'Açıklama en fazla 200 karakter olabilir.',
      );
    });
    test('ruleName 2-60', () {
      const error = 'Kural adı 2–60 karakter olmalı.';
      expect(Validators.ruleName('a'), error);
      expect(Validators.ruleName('a' * 61), error);
      expect(Validators.ruleName('ab'), isNull);
      expect(Validators.ruleName('a' * 60), isNull);
    });
    test('ruleDescription 10-300', () {
      const error = 'Açıklama 10–300 karakter olmalı.';
      expect(Validators.ruleDescription('a' * 9), error);
      expect(Validators.ruleDescription('a' * 301), error);
      expect(Validators.ruleDescription('a' * 10), isNull);
      expect(Validators.ruleDescription('a' * 300), isNull);
    });
    test('ruleWeight -100 ile 100 arası', () {
      const error = 'Puan −100 ile 100 arasında bir tam sayı olmalı.';
      expect(Validators.ruleWeight('-100'), isNull);
      expect(Validators.ruleWeight('100'), isNull);
      for (final value in ['101', '-101', 'abc', '', '1.5']) {
        expect(Validators.ruleWeight(value), error, reason: value);
      }
    });
  });

  group('aile', () {
    test('inviteCode', () {
      const invalid = 'Davet kodu 8 harf ve rakamdan oluşur.';
      expect(Validators.inviteCode(''), 'Davet kodunu gir.');
      expect(Validators.inviteCode('ABCD234'), invalid);
      expect(Validators.inviteCode('ABCD23456'), invalid);
      expect(Validators.inviteCode('ABCD2345'), isNull);
    });
    test('familyNote en fazla 300', () {
      expect(Validators.familyNote(null), isNull);
      expect(Validators.familyNote(''), isNull);
      expect(Validators.familyNote('a' * 300), isNull);
      expect(
        Validators.familyNote('a' * 301),
        'Not en fazla 300 karakter olabilir.',
      );
    });
  });
}
