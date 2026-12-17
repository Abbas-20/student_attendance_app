import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import 'login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: AppColors.primary,
                  child: Icon(
                    Icons.qr_code_scanner,
                    size: 50,
                    color: Colors.white,
                  ),
                ),

                SizedBox(height: 20),

                Text(
                  'نظام حضور الطلبة',
                  style: TextStyle(
                    color: AppColors.textMain,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 6),

                Text(
                  'بالباركود وبصمة الوجه',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(
                  height: 30,
                  width: 220,
                  child: Divider(color: AppColors.textSub),
                ),

                Text(
                  'اختر نوع حسابك للمتابعة',
                  style: TextStyle(
                    color: AppColors.textSub,
                    fontSize: 16,
                  ),
                ),

                SizedBox(height: 20),

                // زر دخول الأستاذ
                Card(
                  color: AppColors.primary,
                  margin: EdgeInsets.fromLTRB(20, 8, 20, 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) {
                              return LoginScreen(selectedRole: 'teacher');
                            },
                          ),
                        );
                      },
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          'دخول كـ أستاذ',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // زر دخول الطالب
                Card(
                  color: AppColors.primarySoft,
                  margin: EdgeInsets.fromLTRB(20, 8, 20, 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) {
                              return LoginScreen(selectedRole: 'student');
                            },
                          ),
                        );
                      },
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          'دخول كـ طالب',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 20,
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
      ),
    );
  }
}
