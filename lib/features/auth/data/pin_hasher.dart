import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Cifra los PIN y los códigos de recuperación.
///
/// No es criptografía de grado bancario, pero evita guardar el PIN en texto
/// plano y encarece un ataque por fuerza bruta si alguien copia la base.
class PinHasher {
  PinHasher._();

  static const int _rounds = 12000;
  static final Random _random = Random.secure();

  static const String _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  static String generateSalt() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return base64Encode(bytes);
  }

  static String hash(String value, String salt) {
    List<int> bytes = utf8.encode('$salt|$value');
    for (var i = 0; i < _rounds; i++) {
      bytes = sha256.convert(bytes).bytes;
    }
    return base64Encode(bytes);
  }

  static bool verify(String value, String salt, String expected) {
    final actual = hash(value, salt);
    if (actual.length != expected.length) return false;
    var diff = 0;
    for (var i = 0; i < actual.length; i++) {
      diff |= actual.codeUnitAt(i) ^ expected.codeUnitAt(i);
    }
    return diff == 0;
  }

  /// Código de recuperación tipo `ABCD-2345`.
  static String generateRecoveryCode() {
    final chars = List<String>.generate(
      8,
      (_) => _codeAlphabet[_random.nextInt(_codeAlphabet.length)],
    );
    return '${chars.sublist(0, 4).join()}-${chars.sublist(4).join()}';
  }

  static String normalizeRecoveryCode(String raw) {
    return raw.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  }

  static String hashRecoveryCode(String code, String salt) {
    return hash(normalizeRecoveryCode(code), salt);
  }
}
