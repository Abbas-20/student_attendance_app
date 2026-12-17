import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../screens/welcome_screen.dart';

AppBar buildHomeAppBar(BuildContext context, String title) {
  return AppBar(
    backgroundColor: AppColors.primary,
    foregroundColor: Colors.white,
    centerTitle: true,
    title: Text(title),
    actions: [
      PopupMenuButton<String>(
        icon: Icon(Icons.more_vert, color: Colors.white),
        onSelected: (value) {
          if (value == 'settings') {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('الإعدادات — قريباً')),
            );
          } else if (value == 'logout') {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return WelcomeScreen();
                },
              ),
              (route) {
                return false;
              },
            );
          }
        },
        itemBuilder: (context) {
          return [
            PopupMenuItem(
              value: 'settings',
              child: Text('الإعدادات'),
            ),
            PopupMenuItem(
              value: 'logout',
              child: Text(
                'تسجيل خروج',
                style: TextStyle(color: AppColors.danger),
              ),
            ),
          ];
        },
      ),
    ],
  );
}
