import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'router/app_router.dart';
import 'core/config/app_config.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  static _MyAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>();

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late AppRouter appRouter;

  @override
  void initState() {
    super.initState();
    appRouter = AppRouter(token: null);
    _loadToken();
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    
    // Only use token if it exists and isn't expired
    // For now, we'll be conservative and not use stored tokens
    // to avoid expired token issues
    setState(() {
      appRouter.updateToken(null);
    });
  }

  Future<void> updateToken(String newToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', newToken);
    setState(() {
      appRouter.updateToken(newToken);
    });
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    setState(() {
      appRouter.updateToken(null);
    });
  }

  @override
  Widget build(BuildContext context) {
    // App-Konfiguration beim ersten Build initialisieren
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!AppConfig.isInitialized) {
        AppConfig.initialize(context);
      }
    });

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter.router,
    );
  }
}
