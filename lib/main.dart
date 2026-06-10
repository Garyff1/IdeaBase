import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
  ));
  runApp(const IdeaBaseApp());
}

class IdeaBaseApp extends StatefulWidget {
  const IdeaBaseApp({super.key});

  // ignore: library_private_types_in_public_api
  static _IdeaBaseAppState? of(BuildContext context) {
    return context.findAncestorStateOfType<_IdeaBaseAppState>();
  }

  @override
  State<IdeaBaseApp> createState() => _IdeaBaseAppState();
}

class _IdeaBaseAppState extends State<IdeaBaseApp> {
  bool _isDarkMode = true;

  void toggleTheme() {
    setState(() => _isDarkMode = !_isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '创意库 IdeaBase',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const SplashScreen(),
    );
  }
}
