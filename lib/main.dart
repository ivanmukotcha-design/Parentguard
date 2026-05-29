// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/app_lock_viewmodel.dart';

import 'screens/splash_screen.dart';
import 'screens/register_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/lock_overlay_screen.dart';

import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Requis par flutter_foreground_task
  // Note : initCommunicationPort est synchrone en v8.x, on ne doit pas utiliser 'await'
  FlutterForegroundTask.initCommunicationPort();

  runApp(const ParentGuardApp());
}

class ParentGuardApp extends StatelessWidget {
  const ParentGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => AppLockViewModel()),
      ],
      child: MaterialApp(
        title: 'ParentGuard',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        initialRoute: AppRoutes.splash,
        routes: {
          AppRoutes.splash:       (_) => const SplashScreen(),
          AppRoutes.register:     (_) => const RegisterScreen(),
          AppRoutes.login:        (_) => const LoginScreen(),
          AppRoutes.dashboard:    (_) => const DashboardScreen(),
          AppRoutes.settings:     (_) => const SettingsScreen(),
          AppRoutes.lockOverlay:  (_) => const LockOverlayScreen(),
        },
      ),
    );
  }
}
