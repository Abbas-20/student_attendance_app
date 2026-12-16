import 'dart:convert';
import 'package:crypto/crypto.dart';

class PasswordHelper {
  static String hashPassword(String password) {
    List<int> bytes = utf8.encode(password);
    Digest digest = sha256.convert(bytes);
    return digest.toString();
  }

  static bool verifyPassword(String plainPassword, String hashedPassword) {
    String hashedInput = hashPassword(plainPassword);
    return hashedInput == hashedPassword;
  }
}
