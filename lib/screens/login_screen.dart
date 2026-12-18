import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import 'teacher/teacher_home.dart';
import 'student/student_home.dart';

class LoginScreen extends StatefulWidget {
  final String selectedRole;

  LoginScreen({required this.selectedRole});

  @override
  State<LoginScreen> createState() {
    return _LoginScreenState();
  }
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController usernameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  AuthService authService = AuthService();

  String errorMessage = '';
  bool isLoading = false;

  void login() async {
    if (isLoading) return;

    String username = usernameController.text.trim();
    String password = passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      setState(() {
        errorMessage = 'يرجى ملء جميع الحقول';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      UserModel? user = await authService
          .login(username, password)
          .timeout(const Duration(seconds: 15));

      if (!mounted) return;
      setState(() {
        isLoading = false;
      });

      if (user == null) {
        setState(() {
          errorMessage = 'اسم المستخدم أو كلمة المرور غير صحيحة';
        });
      } else if (user.role != widget.selectedRole) {
        setState(() {
          if (widget.selectedRole == 'teacher') {
            errorMessage = 'هذا الحساب ليس حساب تدريسي';
          } else {
            errorMessage = 'هذا الحساب ليس حساب طالب';
          }
        });
      } else {
        if (user.role == 'teacher') {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) {
                return TeacherHome(user: user);
              },
            ),
            (route) {
              return false;
            },
          );
        } else if (user.role == 'student') {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) {
                return StudentHome(user: user);
              },
            ),
            (route) {
              return false;
            },
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        errorMessage = 'تعذر الاتصال بالإنترنت أو الخادم: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    String pageTitle = 'تسجيل دخول الطالب';
    IconData pageIcon = Icons.person;
    if (widget.selectedRole == 'teacher') {
      pageTitle = 'تسجيل دخول التدريسي';
      pageIcon = Icons.school;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Text(pageTitle),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 20),

              CircleAvatar(
                radius: 48,
                backgroundColor: AppColors.primarySoft,
                child: Icon(
                  pageIcon,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),

              SizedBox(height: 15),

              Text(
                'أهلاً بعودتك',
                style: TextStyle(
                  color: AppColors.textMain,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                'نظام الحضور بالباركود',
                style: TextStyle(
                  color: AppColors.textSub,
                  fontSize: 16,
                ),
              ),

              SizedBox(
                height: 25,
                width: 220,
                child: Divider(color: AppColors.textSub),
              ),

              Card(
                color: Colors.white,
                margin: EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: ListTile(
                  leading: Icon(Icons.person, color: AppColors.primary),
                  title: TextField(
                    controller: usernameController,
                    decoration: InputDecoration(
                      hintText: 'اسم المستخدم أو الرقم الجامعي',
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),

              Card(
                color: Colors.white,
                margin: EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: ListTile(
                  leading: Icon(Icons.lock, color: AppColors.primary),
                  title: TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      hintText: 'كلمة المرور',
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),

              Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  errorMessage,
                  style: TextStyle(
                    color: AppColors.danger,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Card(
                color: AppColors.primary,
                margin: EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: isLoading ? null : login,
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: isLoading
                          ? SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : Text(
                              'تسجيل الدخول',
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
            ],
          ),
        ),
      ),
    );
  }
}
