// android/app/src/main/kotlin/com/parentguard/MainActivity.kt

package com.parentguard

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * MainActivity — CORRIGÉ
 *
 * Configure deux canaux de communication Flutter ↔ Kotlin :
 *
 * 1. EventChannel (app_events) :
 *    Kotlin → Flutter : envoie le packageName d'une app verrouillée
 *    dès qu'elle est détectée par AccessibilityService (instantané)
 *
 * 2. MethodChannel (app_lock_methods) :
 *    Flutter → Kotlin : met à jour la liste des packages verrouillés
 *    dans SharedPreferences (pour que AccessibilityService y accède)
 */
class MainActivity : FlutterActivity() {

    private val EVENT_CHANNEL  = "com.parentguard/app_events"
    private val METHOD_CHANNEL = "com.parentguard/app_lock_methods"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // ── EventChannel : Kotlin → Flutter ──────────────────────────
        // Flutter s'abonne à ce stream pour recevoir les apps verrouillées
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    // Stocke le sink dans AccessibilityService pour qu'il puisse envoyer
                    AppAccessibilityService.eventSink = events
                }
                override fun onCancel(arguments: Any?) {
                    AppAccessibilityService.eventSink = null
                }
            })

        // ── MethodChannel : Flutter → Kotlin ─────────────────────────
        // Flutter envoie la liste à jour des packages verrouillés
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {

                    // Met à jour les packages verrouillés dans SharedPreferences
                    "updateLockedPackages" -> {
                        val packages = call.argument<List<String>>("packages") ?: emptyList()
                        AppAccessibilityService.updateLockedPackages(
                            applicationContext,
                            packages.toSet()
                        )
                        result.success(true)
                    }

                    // Retourne le package actuellement en premier plan
                    "getForegroundApp" -> {
                        result.success(AppAccessibilityService.currentPackage)
                    }

                    // Vérifie si l'AccessibilityService est actif
                    "isAccessibilityEnabled" -> {
                        val enabled = isAccessibilityServiceEnabled()
                        result.success(enabled)
                    }

                    else -> result.notImplemented()
                }
            }
    }

    /**
     * Vérifie si le service d'accessibilité est activé dans les paramètres Android
     */
    private fun isAccessibilityServiceEnabled(): Boolean {
        val serviceName = "${packageName}/${AppAccessibilityService::class.java.canonicalName}"
        val enabledServices = android.provider.Settings.Secure.getString(
            contentResolver,
            android.provider.Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        ) ?: return false
        return enabledServices.contains(serviceName)
    }
}
