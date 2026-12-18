import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/security/qr_token_helper.dart';
import '../../core/theme/app_colors.dart';
import '../../models/lecture_model.dart';
import '../../models/user_model.dart';
import '../../services/lecture_service.dart';
import '../../widgets/home_app_bar.dart';

class ActiveLectureScreen extends StatefulWidget {
  final LectureModel lecture;
  final String subjectName;
  final String sectionName;
  final String? groupName;

  ActiveLectureScreen({
    required this.lecture,
    required this.subjectName,
    required this.sectionName,
    this.groupName,
  });

  @override
  State<ActiveLectureScreen> createState() {
    return _ActiveLectureScreenState();
  }
}

class _ActiveLectureScreenState extends State<ActiveLectureScreen> {
  LectureService lectureService = LectureService();

  String currentToken = '...';
  int secondsLeft = 15;
  Timer? countdownTimer;

  List<UserModel> students = [];
  bool isLoadingStudents = true;
  bool isClosing = false;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadStudents();
    generateAndSaveToken();
    startCountdown();
  }

  @override
  void dispose() {
    countdownTimer?.cancel();
    super.dispose();
  }

  // جلب طلاب الشعبة المختارة (أو الكروب المختار في العملي) من Supabase
  Future<void> loadStudents() async {
    try {
      List<UserModel> list = await lectureService.getSectionStudents(
        widget.lecture.sectionId,
        groupId: widget.lecture.groupId,
      );
      if (!mounted) return;
      setState(() {
        students = list;
        isLoadingStudents = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoadingStudents = false;
        errorMessage = 'تعذر جلب الطلاب: $e';
      });
    }
  }

  // توليد رمز جديد وحفظه بجدول lecture_qr_tokens (صالح 30 ثانية)
  Future<void> generateAndSaveToken() async {
    if (!mounted) return;
    String newToken = QrTokenHelper.generateToken(widget.lecture.id);

    setState(() {
      currentToken = newToken;
      secondsLeft = 15;
    });

    try {
      await lectureService.saveQrToken(
        lectureId: widget.lecture.id,
        token: newToken,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = 'تعذر حفظ الرمز: $e';
      });
    }
  }

  // عدّاد تنازلي يولّد رمزاً جديداً كل 15 ثانية
  void startCountdown() {
    countdownTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (secondsLeft > 1) {
        setState(() {
          secondsLeft = secondsLeft - 1;
        });
      } else {
        generateAndSaveToken();
      }
    });
  }

  // إغلاق المحاضرة وإيقاف المؤقت
  Future<void> closeLecture() async {
    if (isClosing) return;

    setState(() {
      isClosing = true;
    });

    countdownTimer?.cancel();

    try {
      await lectureService.closeLecture(widget.lecture.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم إغلاق المحاضرة بنجاح')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isClosing = false;
        errorMessage = 'تعذر إغلاق المحاضرة: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: buildHomeAppBar(context, 'المحاضرة المفتوحة'),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              // معلومات المحاضرة
              Card(
                color: Colors.white,
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Text(
                        widget.lecture.title,
                        style: TextStyle(
                          color: AppColors.textMain,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        widget.groupName != null
                            ? '${widget.subjectName} - ${widget.sectionName} - ${widget.groupName}'
                            : '${widget.subjectName} - ${widget.sectionName}',
                        style: TextStyle(
                          color: AppColors.textSub,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 14),

              // بطاقة الرمز السري والعدّاد التنازلي
              Card(
                color: AppColors.primary,
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'رمز تسجيل الحضور',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        currentToken,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 3,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'يتغيّر تلقائياً بعد: $secondsLeft ثانية',
                        style: TextStyle(
                          color: Colors.amberAccent,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (errorMessage.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    errorMessage,
                    style: TextStyle(
                      color: AppColors.danger,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

              SizedBox(height: 14),

              // عنوان قائمة الطلاب
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'طلاب الشعبة (${students.length})',
                  style: TextStyle(
                    color: AppColors.textMain,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              SizedBox(height: 8),

              // قائمة طلاب الشعبة
              Expanded(
                child: isLoadingStudents
                    ? Center(
                        child:
                            CircularProgressIndicator(color: AppColors.primary),
                      )
                    : students.isEmpty
                        ? Center(
                            child: Text(
                              'لا يوجد طلاب مسجلون في هذه الشعبة',
                              style: TextStyle(color: AppColors.textSub),
                            ),
                          )
                        : ListView.builder(
                            itemCount: students.length,
                            itemBuilder: (context, index) {
                              UserModel student = students[index];
                              return Card(
                                color: Colors.white,
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: AppColors.primarySoft,
                                    child: Icon(
                                      Icons.person,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  title: Text(
                                    student.fullName,
                                    style: TextStyle(
                                      color: AppColors.textMain,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(student.username),
                                  trailing: Text(
                                    'لم يسجل بعد',
                                    style: TextStyle(
                                      color: AppColors.danger,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
              ),

              SizedBox(height: 10),

              // زر إغلاق المحاضرة
              Card(
                color: AppColors.danger,
                child: SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: isClosing ? null : closeLecture,
                    child: Padding(
                      padding: EdgeInsets.all(10),
                      child: isClosing
                          ? SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : Text(
                              'إغلاق المحاضرة',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
