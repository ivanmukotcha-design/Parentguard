// lib/screens/splash_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../utils/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _fade = Tween<double>(begin: 0, end: 1).animate(_ctrl);
    _ctrl.forward();
    _redirect();
  }

  Future<void> _redirect() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    await context.read<AuthViewModel>().checkInitialState();
    if (!mounted) return;

    final vm = context.read<AuthViewModel>();

    if (!vm.isConfigured) {
      // Premier lancement → inscription
      Navigator.pushReplacementNamed(context, AppRoutes.register);
    } else if (vm.isLoggedIn) {
      // Session active → dashboard
      Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
    } else {
      // Configuré mais pas connecté → login
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppTheme.primary,
        body: FadeTransition(
          opacity: _fade,
          child: Center(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    shape: BoxShape.circle),
                child: const Icon(Icons.lock_outline,
                    size: 72, color: Colors.white),
              ),
              const SizedBox(height: 28),
              const Text('ParentGuard',
                  style: TextStyle(
                      color: Colors.white, fontSize: 34,
                      fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              const SizedBox(height: 8),
              Text('Contrôle parental Android',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.75), fontSize: 15)),
              const SizedBox(height: 52),
              const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
            ]),
          ),
        ),
      );
}
