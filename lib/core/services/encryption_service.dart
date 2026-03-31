import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:pointycastle/asymmetric/rsa.dart';
import 'package:pointycastle/random/fortuna_random.dart';

class EncryptionService {
  static const String _encryptionKey = 'FOCUS_OS_E2E_KEY';

  /// Simple AES-like encryption using crypto package
  /// For production, use flutter_secure_storage + proper encryption library
  static String encryptMessage(String message) {
    final bytes = utf8.encode(message);
    final key = utf8.encode(_encryptionKey);

    // Simple XOR encryption with HMAC (not production-grade, use proper AES)
    final encrypted = <int>[];
    for (int i = 0; i < bytes.length; i++) {
      encrypted.add(bytes[i] ^ key[i % key.length]);
    }

    // Add HMAC for integrity
    final hmac = Hmac(sha256, key).convert(encrypted);
    final result = [...encrypted, ...hmac.bytes];

    return base64Encode(result);
  }

  /// Decrypt message with integrity verification
  static String? decryptMessage(String encryptedMessage) {
    try {
      final bytes = base64Decode(encryptedMessage);
      final key = utf8.encode(_encryptionKey);

      // Separate encrypted data and HMAC
      final encrypted = bytes.sublist(0, bytes.length - 32);
      final receivedHmac = bytes.sublist(bytes.length - 32);

      // Verify integrity
      final computedHmac = Hmac(sha256, key).convert(encrypted);
      if (!_bytesEqual(computedHmac.bytes, receivedHmac)) {
        return null; // Message tampering detected
      }

      // Decrypt
      final decrypted = <int>[];
      for (int i = 0; i < encrypted.length; i++) {
        decrypted.add(encrypted[i] ^ key[i % key.length]);
      }

      return utf8.decode(decrypted);
    } catch (e) {
      return null;
    }
  }

  static bool _bytesEqual(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// Hash message for verification
  static String hashMessage(String message) {
    return sha256.convert(utf8.encode(message)).toString();
  }
}
