import 'package:flutter/material.dart';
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

  void login() async {
    String username = usernameController.text.trim();
    String password = passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      setState(() {
        errorMessage = 'يرجى ملء جميع الحقول';
      });
      return;
    }

    setState(() {
      errorMessage = '';
    });

    UserModel? user = await authService.login(username, password);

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
      backgroundColor: Color.fromARGB(255, 35, 55, 115),
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: Text(
          pageTitle,
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Color.fromARGB(255, 20, 35, 80),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 30),

              CircleAvatar(
                radius: 50.0,
                backgroundColor: Colors.white,
                child: Icon(
                  pageIcon,
                  size: 50,
                  color: Color.fromARGB(255, 35, 55, 115),
                ),
              ),

              SizedBox(height: 15),

              Text(
                'Welcome Back',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28.0,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                'نظام الحضور بالباركود',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16.0,
                ),
              ),

              SizedBox(
                height: 25,
                width: 250,
                child: Divider(color: Colors.white),
              ),

              Card(
                margin: EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: ListTile(
                  leading: Icon(
                    Icons.person,
                    color: Color.fromARGB(255, 35, 55, 115),
                  ),
                  title: TextField(
                    controller: usernameController,
                    decoration: InputDecoration(
                      hintText: 'Username',
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),

              Card(
                margin: EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: ListTile(
                  leading: Icon(
                    Icons.lock,
                    color: Color.fromARGB(255, 35, 55, 115),
                  ),
                  title: TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      hintText: 'Password',
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),

              Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  errorMessage,
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Card(
                color: Colors.amber,
                margin: EdgeInsets.fromLTRB(20, 10, 20, 10),
                child: SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      login();
                    },
                    child: Text(
                      'Login',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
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
