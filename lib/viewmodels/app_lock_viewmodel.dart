// lib/viewmodels/app_lock_viewmodel.dart — CORRIGÉ

import 'package:flutter/foundation.dart';
import 'package:installed_apps/app_info.dart';
import '../services/database_service.dart';
import '../services/installed_apps_service.dart';
import '../services/app_lock_service.dart';
import '../services/foreground_service.dart';
import '../services/overlay_service.dart';
import '../models/locked_app_model.dart';

class AppLockViewModel extends ChangeNotifier {
  final DatabaseService        _db            = DatabaseService();
  final InstalledAppsService   _installedApps = InstalledAppsService();
  final AppLockService         _lockService   = AppLockService();
  final ForegroundService      _fgService     = ForegroundService();
  final OverlayService         _overlayService = OverlayService();

  List<AppInfo>                _installedList = [];
  Map<String, LockedAppModel>  _lockedMap     = {};
  bool _isLoading              = false;
  bool _serviceRunning         = false;
  bool _hasOverlayPermission   = false;
  bool _accessibilityEnabled   = false;
  String _searchQuery          = '';

  List<AppInfo> get installedList        => _filteredList;
  bool get isLoading                     => _isLoading;
  bool get serviceRunning                => _serviceRunning;
  bool get hasOverlayPermission          => _hasOverlayPermission;
  bool get accessibilityEnabled          => _accessibilityEnabled;
  int  get lockedCount                   =>
      _lockedMap.values.where((a) => a.isLocked).length;

  List<AppInfo> get _filteredList {
    if (_searchQuery.isEmpty) return _installedList;
    final q = _searchQuery.toLowerCase();
    return _installedList
        .where((a) => (a.name ?? '').toLowerCase().contains(q))
        .toList();
  }

  bool isLocked(String packageName) =>
      _lockedMap[packageName]?.isLocked ?? false;

  // ── Initialisation ────────────────────────────────────────

  Future<void> init() async {
    _fgService.init();
    await _refreshPermissions();
    notifyListeners();
  }

  Future<void> _refreshPermissions() async {
    _hasOverlayPermission   = await _overlayService.hasPermission();
    _accessibilityEnabled   = await _lockService.isAccessibilityEnabled();
  }

  // ── Chargement apps ───────────────────────────────────────

  Future<void> loadApps() async {
    _isLoading = true;
    notifyListeners();

    try {
      final results = await Future.wait([
        _installedApps.getInstalledApps(),
        _db.getAllApps(),
      ]);

      _installedList = results[0] as List<AppInfo>;
      final dbApps   = results[1] as List<LockedAppModel>;
      _lockedMap     = {for (final a in dbApps) a.packageName: a};

      // Synchronise les nouvelles apps (non encore en BDD)
      for (final app in _installedList) {
        final pkg = app.packageName ?? '';
        if (pkg.isNotEmpty && !_lockedMap.containsKey(pkg)) {
          final newApp = LockedAppModel(
              appName: app.name ?? pkg,
              packageName: pkg,
              isLocked: false);
          await _db.upsertApp(newApp);
          _lockedMap[pkg] = newApp;
        }
      }
    } catch (_) {}

    _isLoading = false;
    notifyListeners();
  }

  // ── Verrouillage ──────────────────────────────────────────

  Future<void> toggleLock(String packageName, String appName) async {
    final current  = _lockedMap[packageName];
    final newState = !(current?.isLocked ?? false);

    final updated = LockedAppModel(
      id: current?.id,
      appName: appName,
      packageName: packageName,
      isLocked: newState,
    );
    await _db.upsertApp(updated);
    _lockedMap[packageName] = updated;

    // IMPORTANT : synchronise la BDD avec Kotlin immédiatement
    // AccessibilityService lira la nouvelle liste dans SharedPreferences
    await _lockService.syncLockedPackages();

    notifyListeners();
  }

  // ── Service arrière-plan ──────────────────────────────────

  Future<void> startService() async {
    _fgService.init();
    await _fgService.start();
    _lockService.start();

    // Synchronise les packages verrouillés avec Kotlin au démarrage
    await _lockService.syncLockedPackages();

    _serviceRunning = true;
    notifyListeners();
  }

  Future<void> stopService() async {
    _lockService.stop();
    await _fgService.stop();
    _serviceRunning = false;
    notifyListeners();
  }

  // ── Permissions ───────────────────────────────────────────

  Future<void> requestOverlayPermission() async {
    await _overlayService.requestPermission();
    await _refreshPermissions();
    notifyListeners();
  }

  Future<void> refreshPermissions() async {
    await _refreshPermissions();
    notifyListeners();
  }

  // ── Recherche ─────────────────────────────────────────────

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void unlock() => _lockService.unlock();
}
