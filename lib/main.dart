import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CareLabelApp());
}

class CareLabelApp extends StatelessWidget {
  const CareLabelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '服装洗水唛打印',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E40AF),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF3F5F8),
      ),
      home: const HomeScreen(),
    );
  }
}
