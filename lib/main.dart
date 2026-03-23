import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';
import 'services/database_service.dart';
import 'models/app_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: ".env");
  } catch (_) {
    // .env file may not exist on device; API keys can be set in Settings
  }

  await DatabaseService().database;
  // Clear any old cached API keys so fresh hardcoded keys are used
  final db = DatabaseService();
  await db.saveSetting('api_key', '');
  await db.saveSetting('openrouter_key', '');
  await db.saveSetting('hf_key', '');
  
  final dbTheme = await db.getSetting('app_theme');
  if (dbTheme != null && AppTheme.availableThemes.contains(dbTheme)) {
      AppState().currentTheme.value = dbTheme;
  } else {
      AppState().currentTheme.value = 'Dark';
  }
  
  if (AppState().currentTheme.value == 'Custom') {
      final customHex = await DatabaseService().getSetting('custom_theme_hex');
      if (customHex != null && customHex.isNotEmpty) {
          try {
              final val = int.parse(customHex.replaceAll('#', ''), radix: 16);
              AppTheme.customAccent = Color(0xFF000000 | val);
          } catch (_) {
              // Invalid hex value, ignore
          }
      }
  }

  runApp(const ShadowHubApp());
}

class ShadowHubApp extends StatelessWidget {
  const ShadowHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppState().currentTheme,
      builder: (context, themeName, child) {
        AppTheme.setTheme(themeName);
        return MaterialApp(
          title: 'Shadow Hub',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.themeData,
          home: const HomeScreen(),
        );
      },
    );
  }
}
