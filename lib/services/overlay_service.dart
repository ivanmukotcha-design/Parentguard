// lib/services/overlay_service.dart

import 'package:flutter_overlay_window/flutter_overlay_window.dart';

/// Service de gestion de la permission overlay
class OverlayService {
  static final OverlayService _instance = OverlayService._internal();
  factory OverlayService() => _instance;
  OverlayService._internal();

  /// Vérifie si la permission "Afficher par-dessus d'autres apps" est accordée
  Future<bool> hasPermission() async =>
      await FlutterOverlayWindow.isPermissionGranted();

  /// Redirige vers les paramètres Android pour accorder la permission
  Future<void> requestPermission() async =>
      await FlutterOverlayWindow.requestPermission();

  /// Ferme l'overlay actif
  Future<void> close() async =>
      await FlutterOverlayWindow.closeOverlay();

  /// Envoie un message à l'overlay (ex: PIN validé)
  Future<void> sendMessage(String message) async =>
      await FlutterOverlayWindow.shareData(message);
}
