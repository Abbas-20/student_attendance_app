import 'dart:math';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

enum ChallengeType {
  turnRight,
  turnLeft,
  blink,
  smile,
  lookStraight,
}

class LivenessChallengeHelper {
  // اختيار تحديين عشوائيين + النظر مباشرة للكاميرا في النهاية لالتقاط صورة واضحة
  static List<ChallengeType> generateRandomChallenges() {
    List<ChallengeType> pool = [
      ChallengeType.turnRight,
      ChallengeType.turnLeft,
      ChallengeType.blink,
      ChallengeType.smile,
    ];
    pool.shuffle(Random());

    return [
      pool[0],
      pool[1],
      ChallengeType.lookStraight,
    ];
  }

  // النص العربي الظاهر للطالب لكل تحدي
  static String getInstruction(ChallengeType type) {
    switch (type) {
      case ChallengeType.turnRight:
        return 'التفت بوجهك قليلاً نحو اليمين';
      case ChallengeType.turnLeft:
        return 'التفت بوجهك قليلاً نحو اليسار';
      case ChallengeType.blink:
        return 'ارمش بعينيك الآن';
      case ChallengeType.smile:
        return 'ابتسم للكاميرا';
      case ChallengeType.lookStraight:
        return 'انظر مباشرة للكاميرا (جاري الالتقاط...)';
    }
  }

  // فحص هل نجح الطالب في تنفيذ التحدي الحالي
  static bool isChallengePassed(ChallengeType type, Face face) {
    double? yaw = face.headEulerAngleY;
    double? leftEye = face.leftEyeOpenProbability;
    double? rightEye = face.rightEyeOpenProbability;
    double? smile = face.smilingProbability;

    switch (type) {
      case ChallengeType.turnRight:
        return yaw != null && yaw < -14;
      case ChallengeType.turnLeft:
        return yaw != null && yaw > 14;
      case ChallengeType.blink:
        return leftEye != null &&
            rightEye != null &&
            leftEye < 0.35 &&
            rightEye < 0.35;
      case ChallengeType.smile:
        return smile != null && smile > 0.65;
      case ChallengeType.lookStraight:
        return yaw != null && yaw > -12 && yaw < 12;
    }
  }
}
