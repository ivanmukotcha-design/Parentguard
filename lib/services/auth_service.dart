// lib/services/auth_service.dart

import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database_service.dart';
import '../models/settings_model.dart';

/// Service d'authentification
/// Gère le hashage SHA-256, l'inscription, la connexion et la session
class AuthService {
  static const _keyIsLoggedIn = 'is_logged_in';
  final DatabaseService _db = DatabaseService();

  // ── Hashage ───────────────────────────────────────────────

  /// Hash une chaîne en SHA-256
  String hash(String input) {
    final bytes = utf8.encode(input);
    return sha256.convert(bytes).toString();
  }

  /// Vérifie si une valeur correspond à un hash stocké
  bool verifyHash(String input, String storedHash) =>
      hash(input) == storedHash;

  // ── Configuration initiale ────────────────────────────────

  /// Première configuration : email + mot de passe + PIN parental
  /// IMPORTANT : mot de passe et PIN doivent être différents
  Future<bool> register({
    required String email,
    required String password,
    required String parentalPin,
  }) async {
    // Validation : mot de passe ≠ PIN
    if (password == parentalPin) return false;
    if (email.isEmpty || password.isEmpty || parentalPin.isEmpty) return false;

    final settings = SettingsModel(
      email: email.trim(),
      loginPasswordHash: hash(password),
      parentalPinHash: hash(parentalPin),
    );

    await _db.saveSettings(settings);

    // Connecte automatiquement après inscription
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, true);
    return true;
  }

  /// Connexion avec email + mot de passe
  Future<bool> login(String email, String password) async {
    final settings = await _db.getSettings();
    if (settings == null) return false;
    if (settings.email != email.trim()) return false;
    if (!verifyHash(password, settings.loginPasswordHash)) return false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, true);
    return true;
  }

  /// Vérifie le PIN parental (pour déverrouiller une app)
  Future<bool> verifyParentalPin(String pin) async {
    final settings = await _db.getSettings();
    if (settings == null) return false;
    return verifyHash(pin, settings.parentalPinHash);
  }

  /// Met à jour le PIN parental
  Future<bool> updateParentalPin({
    required String currentPin,
    required String newPin,
  }) async {
    final settings = await _db.getSettings();
    if (settings == null) return false;
    if (!verifyHash(currentPin, settings.parentalPinHash)) return false;

    final updated = settings.copyWith(parentalPinHash: hash(newPin));
    await _db.saveSettings(updated);
    return true;
  }

  /// Met à jour le mot de passe de connexion
  Future<bool> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String parentalPin,
  }) async {
    final settings = await _db.getSettings();
    if (settings == null) return false;
    if (!verifyHash(currentPassword, settings.loginPasswordHash)) return false;
    // Mot de passe ≠ PIN
    if (newPassword == parentalPin) return false;

    final updated = settings.copyWith(loginPasswordHash: hash(newPassword));
    await _db.saveSettings(updated);
    return true;
  }

  /// Déconnexion
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, false);
  }

  /// Vérifie si l'utilisateur est connecté
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  /// Vérifie si l'app est configurée (premier lancement)
  Future<bool> isConfigured() => _db.isConfigured();

  /// Récupère l'email enregistré
  Future<String?> getEmail() async {
    final settings = await _db.getSettings();
    return settings?.email;
  }
}
