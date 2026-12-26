import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/quit/quit_logic.dart';

/// PBKDF2-HMAC-SHA256 PIN hashing (B-06).
///
/// The RFC 6070 vectors pin the KDF itself; the round-trip tests
/// pin the stored format + the legacy-transition behaviour. Pure
/// Dart — no database, no Flutter widgets.
void main() {
  String hex(List<int> bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  group('pbkdf2HmacSha256 (RFC 6070 vectors)', () {
    test('password/salt, 1 iteration, 32 bytes', () {
      final dk = pbkdf2HmacSha256(
        password: 'password'.codeUnits,
        salt: 'salt'.codeUnits,
        iterations: 1,
      );
      expect(
        hex(dk),
        '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b',
      );
    });

    test('password/salt, 4096 iterations, 32 bytes', () {
      final dk = pbkdf2HmacSha256(
        password: 'password'.codeUnits,
        salt: 'salt'.codeUnits,
        iterations: 4096,
      );
      expect(
        hex(dk),
        'c5e478d59288c841aa530db6845c4c8d962893a001ce4e11a4963873aa98134a',
      );
    });
  });

  group('stored v2 form', () {
    test('hashPinStored uses the v2 format with params alongside', () {
      const salt = '00112233445566778899aabbccddeeff';
      final stored = hashPinStored('1234', salt);
      expect(stored.startsWith('v2:100000:$salt:'), isTrue);
      expect(isPbkdf2StoredHash(stored), isTrue);
      expect(verifyPinStored('1234', salt, stored), isTrue);
    });

    test('wrong PIN is rejected', () {
      const salt = '00112233445566778899aabbccddeeff';
      final stored = hashPinStored('1234', salt);
      expect(verifyPinStored('4321', salt, stored), isFalse);
      expect(verifyPinStored('1234', salt, stored), isTrue);
    });

    test('different salts give different hashes', () {
      final a = hashPinStored('1234', generatePinSalt());
      final b = hashPinStored('1234', generatePinSalt());
      expect(a, isNot(equals(b)));
    });

    test('same PIN + salt is deterministic', () {
      const salt = '00112233445566778899aabbccddeeff';
      expect(hashPinStored('1234', salt), hashPinStored('1234', salt));
    });

    test('different iteration counts give different hashes', () {
      const salt = '00112233445566778899aabbccddeeff';
      expect(
        hashPinPbkdf2('1234', salt, iterations: 1),
        isNot(equals(hashPinPbkdf2('1234', salt, iterations: 2))),
      );
    });

    test('empty inputs never verify', () {
      expect(verifyPinStored('', 'salt', 'v2:1:salt:00'), isFalse);
      expect(verifyPinStored('1234', '', 'v2:1:salt:00'), isFalse);
      expect(verifyPinStored('1234', 'salt', ''), isFalse);
      expect(verifyPinStored('1234', 'salt', 'v2:bad'), isFalse);
    });
  });

  group('legacy FNV-1a transition', () {
    test('a legacy hash still verifies (one last unlock)', () {
      const salt = '00112233445566778899aabbccddeeff';
      final legacy = hashPin('1234', salt);
      expect(isPbkdf2StoredHash(legacy), isFalse);
      expect(verifyPinStored('1234', salt, legacy), isTrue);
      expect(verifyPinStored('4321', salt, legacy), isFalse);
    });
  });
}
