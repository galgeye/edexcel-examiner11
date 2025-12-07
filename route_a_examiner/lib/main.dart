import 'package:flutter/material.dart';
import 'camera_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RouteAExaminerApp());
}

class RouteAExaminerApp extends StatelessWidget {
  const RouteAExaminerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Edexcel RS Examiner',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
        brightness: Brightness.dark, // Dark mode for premium feel
      ),
      home: const CameraScreen(),
    );
  }
}
