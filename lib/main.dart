import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import 'repositories/app_settings_repository.dart';
import 'repositories/idea_repository.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
  ));

  final documentsDir = await getApplicationDocumentsDirectory();
  final ideaRepository = IdeaRepository(
    storageFile: File('${documentsDir.path}/idea_base_ideas_v1.json'),
  );
  await ideaRepository.load();
  final settingsRepository = AppSettingsRepository(
    storageFile: File('${documentsDir.path}/idea_base_settings_v1.json'),
  );
  await settingsRepository.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<IdeaRepository>.value(value: ideaRepository),
        ChangeNotifierProvider<AppSettingsRepository>.value(
          value: settingsRepository,
        ),
      ],
      child: const IdeaBaseApp(),
    ),
  );
}

class IdeaBaseApp extends StatelessWidget {
  const IdeaBaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<AppSettingsRepository>().themeMode;
    return MaterialApp(
      title: 'IdeaBase',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: const SplashScreen(),
    );
  }
}
