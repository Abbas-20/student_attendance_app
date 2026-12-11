import 'package:flutter/material.dart';
import 'login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 35, 55, 115),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.qr_code_scanner,
                  size: 50,
                  color: Color.fromARGB(255, 35, 55, 115),
                ),
              ),

              SizedBox(height: 20),

              Text(
                'نظام حضور الطلبة',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30.0,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                'بالباركود والوجه',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 24.0,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(
                height: 30,
                width: 220,
                child: Divider(color: Colors.white),
              ),

              Text(
                'اختر نوع حسابك للمتابعة',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16.0,
                ),
              ),

              SizedBox(height: 20),

              // زر دخول الأستاذ
              Card(
                color: Colors.amber,
                margin: EdgeInsets.fromLTRB(30, 8, 30, 8),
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
                    child: Text(
                      'دخول كـ أستاذ',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),

              // زر دخول الطالب
              Card(
                color: Colors.white,
                margin: EdgeInsets.fromLTRB(30, 8, 30, 8),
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
                    child: Text(
                      'دخول كـ طالب',
                      style: TextStyle(
                        color: Color.fromARGB(255, 35, 55, 115),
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
