import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../welcome_screen.dart';

class TeacherHome extends StatelessWidget {
  final UserModel user;

  TeacherHome({required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 35, 55, 115),
      appBar: AppBar(
        title: Text(
          'واجهة التدريسي',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Color.fromARGB(255, 20, 35, 80),
      ),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 50.0,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.school,
                  size: 50,
                  color: Color.fromARGB(255, 35, 55, 115),
                ),
              ),

              SizedBox(height: 20),

              Text(
                'مرحباً بك يا دكتور',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 18.0,
                ),
              ),

              SizedBox(height: 8),

              Text(
                user.fullName,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26.0,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(
                height: 30,
                width: 250,
                child: Divider(color: Colors.white),
              ),

              Card(
                color: Colors.redAccent,
                margin: EdgeInsets.fromLTRB(40, 0, 40, 0),
                child: SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return WelcomeScreen();
                          },
                        ),
                      );
                    },
                    child: Text(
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
