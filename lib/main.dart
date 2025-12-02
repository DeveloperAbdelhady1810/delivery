import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:v1/constants/app_constants.dart';
import 'package:v1/screens/auth/welcome_screen.dart';

import 'controllers/app_theme_controller.dart';
import 'controllers/auth_controller.dart';
import 'repositories/settings_repository.dart';
import 'repositories/auth_repository.dart';

import 'screens/auth/login_screen.dart';
import 'screens/home/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SahlatDriverRoot());
}

class SahlatDriverRoot extends StatelessWidget {
  const SahlatDriverRoot({super.key});

  @override
  Widget build(BuildContext context) {
    // const baseUrl = 'https://api.yourdomain.com'; // TODO: replace with real API base URL

    return MultiProvider(
      providers: [
        Provider<SettingsRepository>(
          create: (_) => SettingsRepository(),
        ),
        ChangeNotifierProvider<AppThemeController>(
          create: (ctx) {
            final repo = ctx.read<SettingsRepository>();
            final c = AppThemeController(repo);
            c.load();
            return c;
          },
        ),
        Provider<AuthRepository>(
          create: (_) => AuthRepository(baseUrl: AppConstants.baseApiUrl),
        ),
        ChangeNotifierProvider<AuthController>(
          create: (ctx) {
            final repo = ctx.read<AuthRepository>();
            final c = AuthController(repo);
            c.init();
            return c;
          },
        ),
      ],
      child: const _AppEntry(),
    );
  }
}

class _AppEntry extends StatelessWidget {
  const _AppEntry();

  @override
  Widget build(BuildContext context) {
    final themeCtrl = context.watch<AppThemeController>();
    final authCtrl = context.watch<AuthController>();

    if (!themeCtrl.initialized || authCtrl.initializing) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return MaterialApp(
      title: 'سهلات - السائق',
      debugShowCheckedModeBanner: false,
      themeMode: themeCtrl.themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFF3F51FF),
        scaffoldBackgroundColor: const Color(0xFFF7F8FC),
        fontFamily: 'Cairo',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3F51FF),
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: 'Cairo',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3F51FF),
          brightness: Brightness.dark,
        ),
      ),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: WelcomeScreen()
        // authCtrl.isLoggedIn
        //     ? const HomeScreen()
        //     : const LoginScreen(),
      ),
    );
  }
}

