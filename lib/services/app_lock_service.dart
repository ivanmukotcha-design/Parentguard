// lib/services/app_lock_service.dart
// CORRIGÉ : Utilisation de -1 au lieu de WindowSize pour éviter les erreurs de compilation

import 'package:flutter/services.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'database_service.dart';

/// Service de verrouillage
class AppLockService {
  static final AppLockService _instance = AppLockService._internal();
  factory AppLockService() => _instance;
  AppLockService._internal();

  // Canaux de communication avec Kotlin
  static const _eventChannel  = EventChannel('com.parentguard/app_events');
  static const _methodChannel = MethodChannel('com.parentguard/app_lock_methods');

  final DatabaseService _db = DatabaseService();

  bool _overlayShowing = false;
  bool _listening = false;

  bool get isRunning => _listening;

  // ── Démarrage ─────────────────────────────────────────────

  /// Démarre l'écoute des événements Kotlin
  void start() {
    if (_listening) return;
    _listening = true;

    // S'abonne au stream EventChannel
    _eventChannel.receiveBroadcastStream().listen(
      (dynamic packageName) async {
        if (packageName is String) {
          await _onLockedAppDetected(packageName);
        }
      },
      onError: (_) {},
      cancelOnError: false,
    );
  }

  /// Arrête l'écoute
  void stop() {
    _listening = false;
    _overlayShowing = false;
  }

  // ── Synchronisation BDD → Kotlin ──────────────────────────

  /// Envoie la liste des packages verrouillés à Kotlin via MethodChannel
  Future<void> syncLockedPackages() async {
    try {
      final packages = await _db.getLockedPackages();
      await _methodChannel.invokeMethod('updateLockedPackages', {
        'packages': packages.toList(),
      });
    } catch (_) {}
  }

  /// Vérifie si l'AccessibilityService est activé
  Future<bool> isAccessibilityEnabled() async {
    try {
      return await _methodChannel.invokeMethod('isAccessibilityEnabled') ?? false;
    } catch (_) {
      return false;
    }
  }

  // ── Réaction au verrouillage ──────────────────────────────

  /// Appelé instantanément par Kotlin quand une app verrouillée s'ouvre
  Future<void> _onLockedAppDetected(String packageName) async {
    if (_overlayShowing) return; // Un seul overlay à la fois

    final hasPermission = await FlutterOverlayWindow.isPermissionGranted();
    if (!hasPermission) return;

    _overlayShowing = true;

    // Affiche l'overlay plein écran (-1 = MATCH_PARENT)
    await FlutterOverlayWindow.showOverlay(
      height: -1, 
      width: -1,
      alignment: OverlayAlignment.center,
      flag: OverlayFlag.defaultFlag,
      overlayTitle: 'ParentGuard',
      overlayContent: packageName,
      enableDrag: false,
      positionGravity: PositionGravity.auto,
    );

    // Envoie le packageName à l'overlay pour affichage
    await Future.delayed(const Duration(milliseconds: 200));
    await FlutterOverlayWindow.shareData(packageName);
  }

  /// PIN correct → ferme l'overlay
  Future<void> unlock() async {
    _overlayShowing = false;
    await FlutterOverlayWindow.closeOverlay();
  }

  /// Ferme sans déverrouiller
  Future<void> dismiss() async {
    _overlayShowing = false;
    await FlutterOverlayWindow.closeOverlay();
  }

  /// Stream de messages depuis l'overlay
  Stream<dynamic> get overlayStream =>
      FlutterOverlayWindow.overlayListener;
}
