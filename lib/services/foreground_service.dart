// lib/services/foreground_service.dart

import 'dart:isolate';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

/// Service de premier plan Android
class ForegroundService {
  static final ForegroundService _instance = ForegroundService._internal();
  factory ForegroundService() => _instance;
  ForegroundService._internal();

  /// Initialise la configuration du foreground service
  void init() {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'parentguard_lock_channel',
        channelName: 'ParentGuard',
        channelDescription: 'Contrôle parental actif',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
        // Correction : On retire le bloc notificationIcon s'il cause des erreurs 
        // ou on utilise la syntaxe correcte de la v8.x
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        // Correction : Retrait du 'const' car repeat() n'est pas constant
        eventAction: ForegroundTaskEventAction.repeat(5000),
        autoRunOnBoot: true,
        allowWakeLock: true,
        allowWifiLock: false,
      ),
    );
  }

  /// Démarre le service foreground
  Future<bool> start() async {
    if (await FlutterForegroundTask.isRunningService) return true;

    await FlutterForegroundTask.startService(
      notificationTitle: '🔒 Contrôle parental actif',
      notificationText: 'ParentGuard surveille les applications',
      callback: _startCallback,
    );
    
    return await FlutterForegroundTask.isRunningService;
  }

  /// Arrête le service
  Future<bool> stop() async {
    await FlutterForegroundTask.stopService();
    return !(await FlutterForegroundTask.isRunningService);
  }

  Future<bool> get isRunning async =>
      FlutterForegroundTask.isRunningService;
}

/// Callback du foreground task — isolate séparé
@pragma('vm:entry-point')
void _startCallback() {
  FlutterForegroundTask.setTaskHandler(_TaskHandler());
}

class _TaskHandler extends TaskHandler {
  // Correction : Signature onStart mise à jour pour la v8.x
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter taskStarter) async {
    // Initialisation
  }

  // Correction : Signature onRepeatEvent mise à jour
  @override
  Future<void> onRepeatEvent(DateTime timestamp) async {
    FlutterForegroundTask.sendDataToMain('alive');
  }

  // Correction : Signature onDestroy mise à jour
  @override
  Future<void> onDestroy(DateTime timestamp) async {
    // Nettoyage
  }

  @override
  void onNotificationPressed() {
    FlutterForegroundTask.launchApp('/dashboard');
  }
}
