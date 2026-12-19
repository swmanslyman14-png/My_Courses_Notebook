import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const MyCoursesNotebook());
}

class MyCoursesNotebook extends StatelessWidget {
  const MyCoursesNotebook({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Courses Notebook',

      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF536DFE),
        ),
      ),

      home: const LoginScreen(),
    );
  }
}