import "package:flutter/material.dart";
import "screens/home_screen.dart";
import "utils/app_theme.dart";

void main() {
  runApp(const AnimationMasterclassApp());
}

class AnimationMasterclassApp extends StatelessWidget {
  const AnimationMasterclassApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Flutter Animation Masterclass",
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
