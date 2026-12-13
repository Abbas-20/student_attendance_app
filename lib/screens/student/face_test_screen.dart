import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/user_model.dart';
import '../../services/face_service.dart';

class FaceTestScreen extends StatefulWidget {
  final UserModel user;

  FaceTestScreen({required this.user});

  @override
  State<FaceTestScreen> createState() {
    return _FaceTestScreenState();
  }
}

class _FaceTestScreenState extends State<FaceTestScreen> {
  ImagePicker picker = ImagePicker();
  FaceService faceService = FaceService();

  String statusMessage = 'اضغط على تسجيل وجهي أولاً، ثم جرّب التحقق من وجهي';
  Uint8List? selectedImageBytes;

  Future<XFile?> pickPhoto(ImageSource source) async {
    try {
      return await picker.pickImage(
        source: source,
        preferredCameraDevice: CameraDevice.front,
        maxWidth: 800,
        imageQuality: 80,
      );
    } catch (e) {
      // على Windows الكاميرا غير مدعومة بـ image_picker، فنفتح المعرض تلقائياً
      return await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        imageQuality: 80,
      );
    }
  }

  void registerUserFace(ImageSource source) async {
    XFile? photo = await pickPhoto(source);

    if (photo == null) {
      return;
    }

    Uint8List bytes = await photo.readAsBytes();

    setState(() {
      selectedImageBytes = bytes;
      statusMessage = 'جاري رفع الصورة وتسجيل بصمة الوجه...';
    });

    String result = await faceService.registerFace(widget.user.id, bytes);

    setState(() {
      statusMessage = result;
    });
  }

  void verifyUserFace(ImageSource source) async {
    XFile? photo = await pickPhoto(source);

    if (photo == null) {
      return;
    }

    Uint8List bytes = await photo.readAsBytes();

    setState(() {
      selectedImageBytes = bytes;
      statusMessage = 'جاري التحقق من الوجه عبر Face++...';
    });

    String result = await faceService.verifyFace(widget.user.id, bytes);

    setState(() {
      statusMessage = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 35, 55, 115),
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: Text(
          'اختبار بصمة الوجه',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Color.fromARGB(255, 20, 35, 80),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Column(
              children: [
                SizedBox(height: 20),

                Text(
                  'الطالب: ${widget.user.fullName}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 15),

                // عرض آخر صورة تم التقاطها
                Container(
                  width: 170,
                  height: 170,
                  color: Colors.white24,
                  child: selectedImageBytes != null
                      ? Image.memory(selectedImageBytes!, fit: BoxFit.cover)
                      : Icon(
                          Icons.face,
                          size: 90,
                          color: Colors.white,
                        ),
                ),

                SizedBox(height: 15),

                // مربع عرض النتيجة
                Card(
                  margin: EdgeInsets.fromLTRB(20, 5, 20, 15),
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      statusMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),

                // زر 1: تسجيل الوجه بالكاميرا
                Card(
                  color: Colors.amber,
                  margin: EdgeInsets.fromLTRB(30, 6, 30, 6),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () {
                        registerUserFace(ImageSource.camera);
                      },
                      child: Text(
                        '1. تسجيل وجهي (كاميرا)',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),

                // زر 1 بديل: تسجيل الوجه من المعرض (للتجربة على الحاسوب)
                TextButton(
                  onPressed: () {
                    registerUserFace(ImageSource.gallery);
                  },
                  child: Text(
                    'أو اختر صورة للتسجيل من المعرض / الحاسوب',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ),

                SizedBox(height: 10),

                // زر 2: التحقق من الوجه بالكاميرا
                Card(
                  color: Colors.green,
                  margin: EdgeInsets.fromLTRB(30, 6, 30, 6),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () {
                        verifyUserFace(ImageSource.camera);
                      },
                      child: Text(
                        '2. التحقق من وجهي (كاميرا)',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),

                // زر 2 بديل: التحقق من المعرض (للتجربة على الحاسوب)
                TextButton(
                  onPressed: () {
                    verifyUserFace(ImageSource.gallery);
                  },
                  child: Text(
                    'أو اختر صورة للتحقق من المعرض / الحاسوب',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ),

                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
