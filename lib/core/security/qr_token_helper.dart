import 'dart:math';

class QrTokenHelper {
  static String chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  // توليد رمز عشوائي يحتوي رقم المحاضرة + كود سري متغير فقط
  // مثال: 10:K9X4M2
  static String generateToken(int lectureId) {
    Random random = Random();
    String code = '';

    for (int i = 0; i < 6; i++) {
      int index = random.nextInt(chars.length);
      code = code + chars[index];
    }

    return '$lectureId:$code';
  }
}
