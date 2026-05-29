// android/app/src/main/kotlin/com/parentguard/AppAccessibilityService.kt

package com.parentguard

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.AccessibilityServiceInfo
import android.content.Context
import android.content.SharedPreferences
import android.view.accessibility.AccessibilityEvent
import io.flutter.plugin.common.EventChannel

/**
 * Service d'accessibilité — CORRIGÉ
 *
 * Détecte l'app en premier plan et envoie l'événement à Flutter
 * via EventChannel IMMÉDIATEMENT (pas de polling toutes les 2s).
 *
 * Vérifie directement les packages verrouillés depuis SharedPreferences
 * pour une réaction instantanée sans aller-retour Flutter.
 */
class AppAccessibilityService : AccessibilityService() {

    companion object {
        const val EVENT_CHANNEL = "com.parentguard/app_events"
        const val PREFS_NAME    = "parentguard_locked_apps"
        const val PREFS_KEY     = "locked_packages"

        // Sink partagé — MainActivity l'initialise
        var eventSink: EventChannel.EventSink? = null

        // Package actuellement en premier plan
        var currentPackage: String? = null
            private set

        // Packages à ne jamais bloquer
        private val NEVER_BLOCK = setOf(
            "com.parentguard",
            "android",
            "com.android.systemui",
            "com.android.launcher",
            "com.android.launcher2",
            "com.android.launcher3",
            "com.google.android.googlequicksearchbox",
            "com.android.settings"
        )

        /**
         * Appelé par AppLockViewModel quand le parent
         * modifie la liste des apps verrouillées
         */
        fun updateLockedPackages(context: Context, packages: Set<String>) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit()
                .putStringSet(PREFS_KEY, packages)
                .apply()
        }
    }

    private lateinit var prefs: SharedPreferences

    override fun onServiceConnected() {
        prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

        serviceInfo = AccessibilityServiceInfo().apply {
            // Écoute UNIQUEMENT les changements de fenêtre — très léger
            eventTypes    = AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED
            feedbackType  = AccessibilityServiceInfo.FEEDBACK_GENERIC
            flags         = AccessibilityServiceInfo.FLAG_REPORT_VIEW_IDS
            notificationTimeout = 50 // réaction rapide : 50ms
        }
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event?.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) return

        val pkg = event.packageName?.toString() ?: return

        // Ignore les packages système
        if (NEVER_BLOCK.any { pkg.startsWith(it) }) return
        if (pkg == currentPackage) return

        currentPackage = pkg

        // Vérifie si ce package est verrouillé (lecture SharedPreferences — rapide)
        val locked = prefs.getStringSet(PREFS_KEY, emptySet()) ?: emptySet()

        if (locked.contains(pkg)) {
            // Envoie l'événement à Flutter via EventChannel — IMMÉDIAT
            eventSink?.success(pkg)
        }
    }

    override fun onInterrupt() {
        currentPackage = null
    }
}
