import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import 'face_scanner_screen.dart';
import 'face_service.dart';

class FaceAuthScreen extends StatefulWidget {
  final UserModel user;

  FaceAuthScreen({required this.user});

  @override
  State<FaceAuthScreen> createState() {
    return _FaceAuthScreenState();
  }
}

class _FaceAuthScreenState extends State<FaceAuthScreen> {
  FaceService faceService = FaceService();

  String statusMessage = 'اضغط على تسجيل وجهي أولاً، ثم جرّب التحقق من وجهي';
  Color statusColor = Colors.white;
  Uint8List? selectedImageBytes;

  // فتح الماسح الدائري الحي واستلام الصورة بعد نجاح التحديات العشوائية
  Future<Uint8List?> openLiveScanner() async {
    Uint8List? bytes = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return FaceScannerScreen();
        },
      ),
    );
    return bytes;
  }

  // 1. تسجيل وجه الطالب (ماسح حي ثم حفظ في Supabase)
  void registerUserFace() async {
    Uint8List? bytes = await openLiveScanner();
    if (bytes == null) {
      return;
    }

    setState(() {
      selectedImageBytes = bytes;
      statusColor = Colors.white;
      statusMessage = 'نجح فحص الحيوية! جاري حفظ الصورة في قاعدة البيانات...';
    });

    String result = await faceService.registerFace(widget.user.id, bytes);

    setState(() {
      statusMessage = result;
      if (result.contains('بنجاح')) {
        statusColor = Colors.green.shade100;
      } else {
        statusColor = Colors.red.shade100;
      }
    });
  }

  // 2. التحقق من وجه الطالب (ماسح حي ثم مطابقة عبر Face++)
  void verifyUserFace() async {
    Uint8List? bytes = await openLiveScanner();
    if (bytes == null) {
      return;
    }

    setState(() {
      selectedImageBytes = bytes;
      statusColor = Colors.white;
      statusMessage = 'نجح فحص الحيوية! جاري مطابقة الهوية عبر Face++...';
    });

    String result = await faceService.verifyFace(widget.user.id, bytes);

    setState(() {
      statusMessage = result;
      if (result.startsWith('متطابق')) {
        statusColor = Colors.green.shade100;
      } else {
        statusColor = Colors.red.shade100;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 35, 55, 115),
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: Text(
          'بصمة الوجه (حيوية + Face++)',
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

                Container(
                  width: 175,
                  height: 175,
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

                Card(
                  color: statusColor,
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

                Card(
                  color: Colors.amber,
                  margin: EdgeInsets.fromLTRB(30, 6, 30, 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () {
                        registerUserFace();
                      },
                      child: Text(
                        '1. تسجيل وجهي (ماسح حي)',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),

                Card(
                  color: Colors.green,
                  margin: EdgeInsets.fromLTRB(30, 6, 30, 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () {
                        verifyUserFace();
                      },
                      child: Text(
                        '2. التحقق من وجهي (حيوية + Face++)',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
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
