// lib/screens/lock_overlay_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../services/app_lock_service.dart';
import '../utils/app_theme.dart';

/// Écran affiché par-dessus une application verrouillée
/// Entrée via flutter_overlay_window
@pragma('vm:entry-point')
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthViewModel(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const LockOverlayScreen(),
      ),
    ),
  );
}

class LockOverlayScreen extends StatefulWidget {
  const LockOverlayScreen({super.key});
  @override
  State<LockOverlayScreen> createState() => _LockOverlayScreenState();
}

class _LockOverlayScreenState extends State<LockOverlayScreen> {
  final _pinCtrl = TextEditingController();
  String _packageName = '';
  String _errorMsg = '';
  bool _loading = false;
  int _attempts = 0;

  @override
  void initState() {
    super.initState();
    // Écoute les données envoyées par AppLockService (packageName)
    FlutterOverlayWindow.overlayListener.listen((data) {
      if (data is String && !data.startsWith('CMD:')) {
        setState(() => _packageName = data);
      }
    });
  }

  @override
  void dispose() { _pinCtrl.dispose(); super.dispose(); }

  Future<void> _verifyPin() async {
    if (_pinCtrl.text.isEmpty) return;

    setState(() { _loading = true; _errorMsg = ''; });

    final vm = context.read<AuthViewModel>();
    final correct = await vm.verifyParentalPin(_pinCtrl.text);

    if (correct) {
      // PIN correct → ferme l'overlay
      AppLockService().unlock();
    } else {
      _attempts++;
      setState(() {
        _loading = false;
        _errorMsg = _attempts >= 3
            ? 'PIN incorrect ($_attempts tentatives)'
            : 'PIN incorrect. Réessayez.';
        _pinCtrl.clear();
      });
      HapticFeedback.vibrate();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryDark,
              AppTheme.primary,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icône cadenas
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.lock_outline,
                      size: 64, color: Colors.white),
                ),
                const SizedBox(height: 28),

                // Titre
                const Text('Application protégée',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),

                // Message
                Text(
                  'Cette application est verrouillée\npar le contrôle parental.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 15,
                      height: 1.5),
                ),

                // Package name si disponible
                if (_packageName.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(_packageName,
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 12)),
                ],

                const SizedBox(height: 40),

                // Champ PIN
                TextField(
                  controller: _pinCtrl,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  maxLength: 6,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      letterSpacing: 8),
                  decoration: InputDecoration(
                    hintText: '• • • •',
                    hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 22,
                        letterSpacing: 8),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.12),
                    counterText: '',
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                          color: Colors.white.withOpacity(0.3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                          color: Colors.white, width: 2),
                    ),
                    labelText: 'Code PIN parental',
                    labelStyle: TextStyle(
                        color: Colors.white.withOpacity(0.7)),
                  ),
                  onSubmitted: (_) => _verifyPin(),
                ),

                // Erreur
                if (_errorMsg.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(_errorMsg,
                      style: const TextStyle(
                          color: Color(0xFFFF8A80), fontSize: 13)),
                ],

                const SizedBox(height: 24),

                // Bouton déverrouiller
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _loading ? null : _verifyPin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      minimumSize: Size.zero,
                    ),
                    icon: _loading
                        ? const SizedBox(height: 18, width: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2))
                        : const Icon(Icons.lock_open),
                    label: const Text('Déverrouiller',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
