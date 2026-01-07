import 'package:flutter/material.dart';
import 'features/auth/ui/login_screen.dart';
import 'shared/theme/app_theme.dart';

void main() {
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // 🌟 GIAO DIỆN ĐẸP Ở ĐÂY
      theme: AppTheme.lightTheme,

      home: const LoginScreen(),
    );
  }
}
