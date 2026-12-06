import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app/theme.dart';
import 'features/welcome/welcome_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const RtbChessApp());
}

class RtbChessApp extends StatelessWidget {
  const RtbChessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RTB Chess',
      debugShowCheckedModeBanner: false,
      theme: RtbTheme.darkTheme,
      home: const WelcomeScreen(),
    );
  }
}
