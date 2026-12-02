import 'package:flutter/material.dart';
import 'page1_courses.dart';

void main() {
  runApp(const FinalTargetApp());
}

class FinalTargetApp extends StatelessWidget {
  const FinalTargetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Final Target',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        useMaterial3: true,
      ),
      home: const CoursesInputPage(),
    );
  }
}