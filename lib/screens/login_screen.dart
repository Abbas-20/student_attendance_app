import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'teacher/teacher_home.dart';
import 'student/student_home.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // للتحكم وقراءة النصوص من الحقول
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // كلاس الاتصال بالداتابيز اللي جهزناه سابقاً
  final AuthService _authService = AuthService();

  // متغيرات لمعرفة حالة التحميل ورسالة الخطأ
  bool _isLoading = false;
  String? _errorMessage;

  // دالة تسجيل الدخول
  void _login() async {
    String username = _usernameController.text.trim();
    String password = _passwordController.text.trim();

    // التأكد من أن الحقول غير فارغة
    if (username.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'يرجى ملء جميع الحقول';
      });
      return;
    }

    // تفعيل التحميل وتصفير أي خطأ سابق
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // إرسال البيانات إلى Supabase
    final user = await _authService.login(username, password);

    // إيقاف التحميل
    setState(() {
      _isLoading = false;
    });

    if (user == null) {
      // الحالة 3 للمشرفة: إظهار خطأ عند إدخال كلمة مرور أو يوزر غلط
      setState(() {
        _errorMessage = 'اسم المستخدم أو كلمة المرور غير صحيحة';
      });
    } else {
      // التحقق من نوع الحساب والتوجيه تلقائياً حسب طلب المشرفة
      if (!mounted) return;

      if (user.role == 'teacher') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => TeacherHome(user: user),
          ),
        );
      } else if (user.role == 'student') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => StudentHome(user: user),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 35, 55, 115),
      appBar: AppBar(
        title: const Text(
          'تسجيل الدخول',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 20, 35, 80),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 30),

              // الأيقونة الدائرية فوك (نفس كودك)
              const CircleAvatar(
                radius: 50.0,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person,
                  size: 50,
                  color: Color.fromARGB(255, 35, 55, 115),
                ),
              ),

              const SizedBox(height: 15),

              const Text(
                'Welcome Back',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28.0,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Text(
                'نظام الحضور بالباركود',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16.0,
                ),
              ),

              const SizedBox(
                height: 25,
                width: 250,
                child: Divider(color: Colors.white),
              ),

              // حقل اسم المستخدم (نفس أسلوبك: Card + ListTile)
              Card(
                margin: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: ListTile(
                  leading: const Icon(
                    Icons.person,
                    color: Color.fromARGB(255, 35, 55, 115),
                  ),
                  title: TextField(
                    controller: _usernameController,
                    decoration: const InputDecoration(
                      hintText: 'Username',
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),

              // حقل كلمة المرور (نفس أسلوبك)
              Card(
                margin: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: ListTile(
                  leading: const Icon(
                    Icons.lock,
                    color: Color.fromARGB(255, 35, 55, 115),
                  ),
                  title: TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      hintText: 'Password',
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),

              // رسالة الخطأ (تظهر بالأحمر في حال كتابة يوزر أو باسورد خطأ)
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

              // زر تسجيل الدخول (نفس الـ Card الأصفر مالتك)
              Card(
                color: Colors.amber,
                margin: const EdgeInsets.fromLTRB(20, 15, 20, 10),
                child: SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: _isLoading ? null : _login,
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.black)
                        : const Text(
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