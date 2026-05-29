// android/app/src/main/kotlin/com/parentguard/BootReceiver.kt

package com.parentguard

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * BroadcastReceiver déclenché au démarrage du téléphone
 * Redémarre automatiquement ParentGuard après un reboot
 * Requiert la permission RECEIVE_BOOT_COMPLETED dans le manifest
 */
class BootReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED ||
            intent.action == "android.intent.action.QUICKBOOT_POWERON") {

            // Relance l'application principale en arrière-plan
            val launchIntent = Intent(context, MainActivity::class.java).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                putExtra("from_boot", true)
            }
            context.startActivity(launchIntent)
        }
    }
}
