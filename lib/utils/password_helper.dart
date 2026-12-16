import 'dart:convert';
import 'package:crypto/crypto.dart';

class PasswordHelper {
  // تشفير كلمة المرور باستخدام خوارزمية SHA-256
  static String hashPassword(String password) {
    var bytes = utf8.encode(password);
    var hash = sha256.convert(bytes);
    return hash.toString();
  }
}
