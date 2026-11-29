import 'package:flutter_test/flutter_test.dart';
import 'package:novus/features/auth/data/pin_hasher.dart';

void main() {
  group('PinHasher', () {
    test('verifica el PIN correcto y rechaza el incorrecto', () {
      final salt = PinHasher.generateSalt();
      final hash = PinHasher.hash('1234', salt);

      expect(PinHasher.verify('1234', salt, hash), isTrue);
      expect(PinHasher.verify('1235', salt, hash), isFalse);
      expect(PinHasher.verify('1234', PinHasher.generateSalt(), hash), isFalse);
    });

    test('el mismo PIN con distinta sal produce otro hash', () {
      final first = PinHasher.hash('4321', PinHasher.generateSalt());
      final second = PinHasher.hash('4321', PinHasher.generateSalt());
      expect(first, isNot(second));
    });

    test('genera y normaliza códigos de recuperación', () {
      final code = PinHasher.generateRecoveryCode();
      expect(RegExp(r'^[A-Z2-9]{4}-[A-Z2-9]{4}$').hasMatch(code), isTrue);
      expect(
        PinHasher.normalizeRecoveryCode(' abcd-2345 '),
        'ABCD2345',
      );

      final salt = PinHasher.generateSalt();
      final hash = PinHasher.hashRecoveryCode(code, salt);
      expect(
        PinHasher.verify(
          PinHasher.normalizeRecoveryCode(code.toLowerCase()),
          salt,
          hash,
        ),
        isTrue,
      );
    });
  });
}
