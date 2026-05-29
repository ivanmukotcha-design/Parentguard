// lib/services/installed_apps_service.dart

import 'package:installed_apps/installed_apps.dart';
import 'package:installed_apps/app_info.dart';

/// Service de récupération des applications installées
/// Utilise le plugin installed_apps pour accéder à la liste Android
class InstalledAppsService {
  static final InstalledAppsService _instance =
      InstalledAppsService._internal();
  factory InstalledAppsService() => _instance;
  InstalledAppsService._internal();

  /// Packages système à exclure de la liste
  static const List<String> _excluded = [
    'com.parentguard',           // notre propre app
    'android',
    'com.android.systemui',
    'com.android.launcher',
    'com.android.launcher3',
    'com.android.settings',
    'com.google.android.gms',
    'com.google.android.gsf',
    'com.android.vending',       // Play Store
    'com.android.inputmethod',
    'com.android.phone',
  ];

  /// Récupère la liste des applications utilisateur installées
  /// Triées par nom alphabétique
  Future<List<AppInfo>> getInstalledApps() async {
    try {
      final List<AppInfo> apps = await InstalledApps.getInstalledApps(
        true,   // exclude system apps
        true,   // include icons
      );

      return apps
          .where((app) {
            final pkg = app.packageName ?? '';
            return pkg.isNotEmpty &&
                !_excluded.any((ex) => pkg.startsWith(ex));
          })
          .toList()
        ..sort((a, b) =>
            (a.name ?? '').toLowerCase().compareTo(
                (b.name ?? '').toLowerCase()));
    } catch (_) {
      return [];
    }
  }
}
