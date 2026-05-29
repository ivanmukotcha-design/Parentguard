// lib/viewmodels/auth_viewmodel.dart

import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';

enum AuthState { idle, loading, success, error }

class AuthViewModel extends ChangeNotifier {
  final AuthService _auth = AuthService();

  AuthState _state = AuthState.idle;
  String _errorMessage = '';
  bool _isConfigured = false;
  bool _isLoggedIn = false;

  AuthState get state => _state;
  String get errorMessage => _errorMessage;
  bool get isConfigured => _isConfigured;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _state == AuthState.loading;

  /// Vérifie l'état au démarrage (splash screen)
  Future<void> checkInitialState() async {
    _isConfigured = await _auth.isConfigured();
    _isLoggedIn = await _auth.isLoggedIn();
    notifyListeners();
  }

  /// Inscription — premier lancement
  Future<bool> register({
    required String email,
    required String password,
    required String parentalPin,
  }) async {
    _setState(AuthState.loading);

    // Validation : mot de passe ≠ PIN
    if (password == parentalPin) {
      _setError('Le mot de passe et le PIN doivent être différents.');
      return false;
    }
    if (password.length < 6) {
      _setError('Le mot de passe doit contenir au moins 6 caractères.');
      return false;
    }
    if (parentalPin.length < 4) {
      _setError('Le PIN parental doit contenir au moins 4 chiffres.');
      return false;
    }

    final success = await _auth.register(
      email: email,
      password: password,
      parentalPin: parentalPin,
    );

    if (success) {
      _isConfigured = true;
      _isLoggedIn = true;
      _setState(AuthState.success);
    } else {
      _setError('Erreur lors de la configuration.');
    }
    return success;
  }

  /// Connexion
  Future<bool> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      _setError('Veuillez remplir tous les champs.');
      return false;
    }
    _setState(AuthState.loading);

    final success = await _auth.login(email, password);
    if (success) {
      _isLoggedIn = true;
      _setState(AuthState.success);
    } else {
      _setError('Email ou mot de passe incorrect.');
    }
    return success;
  }

  /// Déconnexion
  Future<void> logout() async {
    await _auth.logout();
    _isLoggedIn = false;
    _setState(AuthState.idle);
  }

  /// Vérifie le PIN parental
  Future<bool> verifyParentalPin(String pin) =>
      _auth.verifyParentalPin(pin);

  /// Récupère l'email enregistré
  Future<String?> getEmail() => _auth.getEmail();

  // ── Helpers ───────────────────────────────────────────────

  void _setState(AuthState s) {
    _state = s;
    notifyListeners();
  }

  void _setError(String msg) {
    _errorMessage = msg;
    _state = AuthState.error;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = '';
    _state = AuthState.idle;
    notifyListeners();
  }
}
