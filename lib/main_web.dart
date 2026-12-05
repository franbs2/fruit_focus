import 'package:material_ui/material_ui.dart';

import 'landing/landing_page.dart';

/// Dedicated Flutter Web entrypoint for the official Fruit Focus landing page.
/// Does not import window_manager or desktop-only plugins.
void main() {
  runApp(const FruitFocusWebApp());
}

class FruitFocusWebApp extends StatelessWidget {
  const FruitFocusWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fruit Focus — Timer Pomodoro para Linux',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFFFAF8F5),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD93829),
          surface: Colors.white,
        ),
      ),
      home: const LandingPage(),
    );
  }
}
