import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../login_screen.dart';

class TeacherHome extends StatelessWidget {
  final UserModel user;

  const TeacherHome({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 35, 55, 115),
      appBar: AppBar(
        title: const Text(
          'واجهة التدريسي',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 20, 35, 80),
      ),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // أيقونة التدريسي
              const CircleAvatar(
                radius: 50.0,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.school,
                  size: 50,
                  color: Color.fromARGB(255, 35, 55, 115),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'مرحباً بك يا دكتور',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 18.0,
                ),
              ),

              const SizedBox(height: 8),

              // اسم التدريسي القادم من الداتابيز
              Text(
                user.fullName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26.0,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 30,
                width: 250,
                child: Divider(color: Colors.white),
              ),

              // زر تسجيل الخروج (يرجع لشاشة الدخول)
              Card(
                color: Colors.redAccent,
                margin: const EdgeInsets.symmetric(horizontal: 40),
                child: SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.logout, color: Colors.white),
                    label: const Text(
                      'تسجيل خروج',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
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
