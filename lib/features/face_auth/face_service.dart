import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/supabase_config.dart';

class FaceService {
  static String apiKey = 'hY2m9WCzCIB2A-ATZ-5zyUzKfGTpVLC7';
  static String apiSecret = 'hk_y4OpXXlPspF63kdV78z9f1fgD2mnt';
  static String compareUrl = 'https://api-us.faceplusplus.com/facepp/v3/compare';

  Future<String> registerFace(int studentId, Uint8List imageBytes) async {
    try {
      String fileName = 'student_$studentId.jpg';

      await SupabaseConfig.getClient().storage.from('faces').uploadBinary(
            fileName,
            imageBytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );

      String imageUrl =
          SupabaseConfig.getClient().storage.from('faces').getPublicUrl(fileName);

      await SupabaseConfig.getClient().from('face_data').upsert(
        {
          'student_id': studentId,
          'face_image_url': imageUrl,
        },
        onConflict: 'student_id',
      );

      return 'تم تسجيل بصمة وجهك الحقيقي بنجاح!';
    } catch (e) {
      return 'حدث خطأ أثناء التسجيل: $e';
    }
  }

  Future<String> verifyFace(int studentId, Uint8List selfieBytes) async {
    try {
      var data = await SupabaseConfig.getClient()
          .from('face_data')
          .select()
          .eq('student_id', studentId)
          .maybeSingle();

      if (data == null) {
        return 'لم تقم بتسجيل وجهك بعد! اضغط على (تسجيل وجهي) أولاً.';
      }

      String savedImageUrl = data['face_image_url'];

      var request = http.MultipartRequest('POST', Uri.parse(compareUrl));
      request.fields['api_key'] = apiKey;
      request.fields['api_secret'] = apiSecret;
      request.fields['image_url1'] = savedImageUrl;

      request.files.add(
        http.MultipartFile.fromBytes(
          'image_file2',
          selfieBytes,
          filename: 'selfie.jpg',
        ),
      );

      var streamedResponse = await request.send();
      var responseBody = await streamedResponse.stream.bytesToString();
      var result = jsonDecode(responseBody);

      if (result['error_message'] != null) {
        return 'خطأ من Face++: ${result['error_message']}';
      }

      if (result['confidence'] == null) {
        return 'لم يتم اكتشاف وجه واضح بالصورة، حاول مرة أخرى بإضاءة جيدة.';
      }

      double confidence = result['confidence'].toDouble();
      String percent = confidence.toStringAsFixed(1);

      if (confidence >= 80.0) {
        return 'متطابق! وجه حقيقي ومطابق لصاحب الحساب ($percent%)';
      } else {
        return 'غير متطابق! هذا ليس وجه صاحب الحساب ($percent%)';
      }
    } catch (e) {
      return 'حدث خطأ أثناء التحقق: $e';
    }
  }
}
